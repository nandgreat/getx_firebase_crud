import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/note_controller.dart';
import '../models/note.dart';

/// Add/edit screen. Pass an existing [Note] as `Get.arguments` to edit it.
class NoteFormView extends StatefulWidget {
  const NoteFormView({super.key});

  @override
  State<NoteFormView> createState() => _NoteFormViewState();
}

class _NoteFormViewState extends State<NoteFormView> {
  final _controller = Get.find<NoteController>();

  @override
  void initState() {
    super.initState();

    _controller.existing.value = Get.arguments as Note?;

     _controller.isEditing.value = _controller.existing.value != null;

  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_controller.isEditing.value ? 'Edit note' : 'New note')),
      body: Form(
        key: _controller.formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _controller.titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controller.descriptionCtrl,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              minLines: 4,
              maxLines: 8,
            ),
            const SizedBox(height: 24),
            Obx(() => FilledButton(
                  onPressed: _controller.isSaving.value ? null : _controller.save,
                  child: _controller.isSaving.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_controller.isEditing.value ? 'Save changes' : 'Add note'),
                )),
          ],
        ),
      ),
    );
  }
}
