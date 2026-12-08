import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';

import '../../controllers/note_controller.dart';
import '../../models/note.dart';
import '../../routes/app_routes.dart';

class NoteTile extends GetView<NoteController> {
   NoteTile({required this.note});

  final Note note;

  Future<bool> _confirmDelete() async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete note?'),
        content: Text('"${note.title}" will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      // Only dismiss if the user confirms AND the delete succeeds.
      confirmDismiss: (_) async =>
      await _confirmDelete() && await controller.deleteNote(note),
      child: ListTile(
        title: Text(note.title),
        subtitle: Text(
          note.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: () => Get.toNamed(Routes.noteForm, arguments: note),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete',
          onPressed: () async {
            if (await _confirmDelete()) await controller.deleteNote(note);
          },
        ),
      ),
    );
  }
}
