import 'package:flutter/material.dart';
import 'package:mynotes/core/common_widgets/custom_note_card.dart';
import 'package:mynotes/core/theme/app_dimensions.dart';
import 'package:mynotes/features/home/model/note_model.dart';

class NoteGridView extends StatelessWidget {
  final List<NoteModel> notes;
  final VoidCallback? onAddNote;
  final Function(NoteModel)? onEditNote;
  final Function(NoteModel)? onDeleteNote;
  final Function(NoteModel)? onPinNote;

  const NoteGridView({
    super.key,
    required this.notes,
    this.onAddNote,
    this.onEditNote,
    this.onDeleteNote,
    this.onPinNote,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: AppDimensions.spacingSM,
        mainAxisSpacing: AppDimensions.spacingSM,
      ),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return CustomNoteCard(
          content: note.content,
          onEdit: onEditNote != null
              ? () => onEditNote!(note)
              : null,
          onDelete: onDeleteNote != null
              ? () => onDeleteNote!(note)
              : null,
          onPin: onPinNote != null
              ? () => onPinNote!(note)
              : null,
          isPinned: note.isPinned,
          noteColor: note.noteColor,
        );
      },
    );
  }
}
