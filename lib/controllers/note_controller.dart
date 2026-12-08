import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/note.dart';
import '../services/note_service.dart';

/// Holds the notes state and exposes CRUD actions to the UI.
class NoteController extends GetxController {
  NoteController(this._service);

  final NoteService _service;

  final formKey = GlobalKey<FormState>();
  final Rxn<Note> existing = Rxn<Note>();

  late final titleCtrl = TextEditingController(text: existing.value?.title);
  late final descriptionCtrl = TextEditingController(
    text: existing.value?.description,
  );

  RxBool isEditing = false.obs;

  /// Observable state. Widgets wrapped in `Obx` rebuild when these change.
  final notes = <Note>[].obs;
  final isLoading = true.obs;
  final isSaving = false.obs;
  final errorMessage = RxnString();

  StreamSubscription<List<Note>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _listenToNotes();
  }

  void _listenToNotes() {
    isLoading.value = true;
    errorMessage.value = null;
    _subscription?.cancel();
    _subscription = _service.watchNotes().listen(
      (data) {
        notes.assignAll(data);
        isLoading.value = false;
      },
      onError: (Object e) {
        errorMessage.value = e.toString();
        isLoading.value = false;
      },
    );
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final ok = isEditing.value
        ? await updateNote(
            existing.value!,
            titleCtrl.text,
            descriptionCtrl.text,
          )
        : await createNote(titleCtrl.text, descriptionCtrl.text);

    if (ok){
      Future.delayed(Duration(milliseconds: 2500), () {
        Get.back();
        Get.back();
      });
    }
  }

  /// Re-subscribe, e.g. after an error.
  void retry() => _listenToNotes();

  Future<bool> createNote(String title, String description) {
    final now = DateTime.now();
    return _run(
      () => _service.addNote(
        Note(
          title: title.trim(),
          description: description.trim(),
          createdAt: now,
          updatedAt: now,
        ),
      ),
      success: 'Note added',
    );
  }

  Future<bool> updateNote(Note note, String title, String description) {
    return _run(
      () => _service.updateNote(
        note.copyWith(
          title: title.trim(),
          description: description.trim(),
          updatedAt: DateTime.now(),
        ),
      ),
      success: 'Note updated',
    );
  }

  Future<bool> deleteNote(Note note) {
    return _run(() => _service.deleteNote(note.id!), success: 'Note deleted');
  }

  /// Runs a write, toggles [isSaving] and shows a snackbar.
  /// The list itself updates through the Firestore stream, not here.
  Future<bool> _run(
    Future<void> Function() action, {
    required String success,
  }) async {
    isSaving.value = true;
    try {
      await action();
      Get.snackbar('Success', success, snackPosition: SnackPosition.TOP, backgroundColor: Colors.green,duration: Duration(seconds: 1));
      return true;
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    titleCtrl.dispose();
    descriptionCtrl.dispose();
    super.onClose();
  }
}
