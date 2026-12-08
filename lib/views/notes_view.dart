import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_firebase_crud/views/widgets/note_tile.dart';

import '../controllers/note_controller.dart';
import '../models/note.dart';
import '../routes/app_routes.dart';

class NotesView extends GetView<NoteController> {
  const NotesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(Routes.noteForm),
        tooltip: 'Add note',
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final error = controller.errorMessage.value;
        if (error != null) {
          return errorWidget(error);
        }
        if (controller.notes.isEmpty) {
          return emptyState();
        }
        return ListView.separated(
          itemCount: controller.notes.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) => NoteTile(note: controller.notes[i]),
        );
      }),
    );
  }

  Center emptyState() =>
      const Center(child: Text('No notes yet. Tap + to add one.'));

  Center errorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: controller.retry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

