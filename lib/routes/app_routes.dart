import 'package:get/get.dart';

import '../bindings/note_binding.dart';
import '../views/note_form_view.dart';
import '../views/notes_view.dart';

abstract class Routes {
  static const notes = '/notes';
  static const noteForm = '/notes/form';
}

class AppPages {
  static const initial = Routes.notes;

  static final pages = <GetPage>[
    GetPage(
      name: Routes.notes,
      page: () => const NotesView(),
      binding: NoteBinding(),
    ),
    // The form reuses the NoteController already registered by the list route.
    GetPage(name: Routes.noteForm, page: () => const NoteFormView()),
  ];
}
