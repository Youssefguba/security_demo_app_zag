import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/notes_service.dart';

class AddNoteScreen extends StatefulWidget {
  final int? noteId;
  final String? initialTitle;
  final String? initialContent;

  const AddNoteScreen({super.key, this.noteId, this.initialTitle, this.initialContent});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _contentController = TextEditingController(text: widget.initialContent ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.noteId != null;
    final notesService = context.read<NotesService>();

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Note' : 'New Note')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // TODO (SECURITY - M4): No input sanitization on title or content.
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: 'Content',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: null,
                expands: true,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (isEdit) {
                    await notesService.updateNote(
                      widget.noteId!,
                      _titleController.text,
                      _contentController.text,
                    );
                  } else {
                    await notesService.createNote(
                      _titleController.text,
                      _contentController.text,
                    );
                  }
                  if (!context.mounted) return;
                  Navigator.pop(context);
                },
                child: Text(isEdit ? 'Update' : 'Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
