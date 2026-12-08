# GetX + Firebase CRUD (Notes)

A small starter Flutter app that shows how to use **GetX** for state management,
routing and dependency injection, with full **create / read / update / delete**
against **Cloud Firestore**. The list updates in real time from a Firestore stream.

## Packages

| Package           | Purpose                              |
| ----------------- | ------------------------------------ |
| `get`             | State (`.obs` / `Obx`), routes, DI   |
| `firebase_core`   | Initialises Firebase                 |
| `cloud_firestore` | Database                             |

## Project structure

```
lib/
├── main.dart                         # Firebase.initializeApp + GetMaterialApp
├── firebase_options.dart             # PLACEHOLDER – regenerate with flutterfire configure
├── models/note.dart                  # Note model: toMap / fromMap / fromDocument / copyWith
├── services/note_service.dart        # All Firestore calls (watch, add, update, delete)
├── controllers/note_controller.dart  # GetxController: observable state + CRUD actions
├── bindings/note_binding.dart        # Registers NoteService + NoteController
├── routes/app_routes.dart            # Route names and GetPage list
└── views/
    ├── notes_view.dart               # List screen (Obx), swipe/button delete with confirm
    └── note_form_view.dart           # Add / edit form
test/note_test.dart                   # Unit tests for the model
```

## How the GetX pieces fit together

```
GetMaterialApp ──getPages──▶ GetPage('/notes', binding: NoteBinding)
                                   │
                    NoteBinding.dependencies()
                      Get.lazyPut(NoteService)
                      Get.lazyPut(NoteController(Get.find<NoteService>()))
                                   │
NotesView extends GetView<NoteController>  ──▶ `controller` getter = Get.find()
   Obx(() => ...notes / isLoading / errorMessage...)
                                   │
NoteController
   onInit(): subscribes to NoteService.watchNotes()  (Firestore snapshots)
   notes.assignAll(...) ──▶ every Obx that reads `notes` rebuilds
   createNote / updateNote / deleteNote ──▶ NoteService ──▶ Firestore
                                             └─ stream emits ─▶ list updates
```

- **Dependency injection**: `NoteBinding` is attached to the `/notes` route, so the
  service and controller are created lazily when that screen opens, and the controller
  is disposed (`onClose` cancels the stream subscription) when the route is removed.
  The form route (`/notes/form`) is pushed on top and reuses the same controller via
  `Get.find<NoteController>()`.
- **State**: `notes`, `isLoading`, `isSaving` and `errorMessage` are Rx values.
  Widgets wrapped in `Obx` rebuild automatically when the values they read change.
- **Routing**: `Get.toNamed(Routes.noteForm)` opens the form for a new note;
  `Get.toNamed(Routes.noteForm, arguments: note)` opens it in edit mode;
  `Get.back()` closes it. Dialogs (`Get.dialog`) and snackbars (`Get.snackbar`)
  need no `BuildContext`.
- **Writes don't touch the list directly**: after add/update/delete, Firestore's
  snapshot stream pushes the new data, so the stream is the single source of truth.

## Setup

### 1. Prerequisites

- Flutter (stable) and a Firebase project (https://console.firebase.google.com)
- Cloud Firestore enabled in that project (Build → Firestore Database → Create database)
- The Firebase and FlutterFire CLIs:

```bash
npm install -g firebase-tools
```

```bash
dart pub global activate flutterfire_cli
```

### 2. Generate the real `firebase_options.dart`

`lib/firebase_options.dart` in this project is a **placeholder** with `REPLACE_ME`
values: the app will fail at `Firebase.initializeApp` until you replace it.

```bash
firebase login
```

```bash
flutterfire configure
```

Pick your Firebase project and the platforms you want (Android / iOS / web).
This overwrites `lib/firebase_options.dart` and adds the platform config files
(e.g. `android/app/google-services.json`). If it asks to add the Google Services
Gradle plugin, accept.

### 3. Firestore security rules (development only)

In the Firebase console → Firestore → Rules you can use these while learning.
They let anyone read and write the `notes` collection, **so never ship them**:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /notes/{noteId} {
      allow read, write: if true;
    }
  }
}
```

A slightly stricter development variant that also validates a note's shape:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /notes/{noteId} {
      allow read, delete: if true;
      allow create, update: if request.resource.data.title is string
                            && request.resource.data.title.size() > 0
                            && request.resource.data.createdAt is timestamp
                            && request.resource.data.updatedAt is timestamp;
    }
  }
}
```

For production, add Firebase Authentication and restrict access by `request.auth.uid`.

### 4. Run

```bash
flutter pub get
```

```bash
flutter run
```

## Checks

```bash
flutter analyze
```

```bash
flutter test
```

## Android build notes

The Android project is pinned to **AGP 8.11.1**, **Kotlin 2.2.20** and **Gradle 8.14**
(`android/settings.gradle.kts`, `android/gradle/wrapper/gradle-wrapper.properties`)
because AGP 9 doesn't work with the FlutterFire plugins yet. If Flutter complains
about the Gradle/AGP versions, build with:

```bash
flutter build apk --debug --android-skip-build-dependency-validation
```

## iOS notes

Cloud Firestore needs a recent iOS deployment target. If `pod install` complains,
set `platform :ios, '15.0'` (or higher) in `ios/Podfile` and the same minimum for
the Runner target in Xcode.
