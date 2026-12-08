import 'package:get/get.dart';

import '../controllers/note_controller.dart';
import '../helpers/firebase_helper.dart';
import '../services/note_service.dart';

/// Registers dependencies when a route that uses this binding is opened.
class NoteBinding extends Bindings {
  @override
  void dependencies() {
    // fenix: true recreates the service if it was disposed and is needed again.
    Get.lazyPut<FirebaseHelper>(() => FirebaseHelper(), fenix: true);
    Get.lazyPut<NoteService>(
      () => NoteService(Get.find<FirebaseHelper>()),
      fenix: true,
    );
    Get.lazyPut<NoteController>(() => NoteController(Get.find<NoteService>()));
  }
}
