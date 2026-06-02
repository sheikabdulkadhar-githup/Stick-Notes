import 'package:flutter/material.dart';
import 'package:mynotes/core/common_widgets/custom_note_card.dart';
import 'package:mynotes/core/theme/app_colors.dart';
import 'package:mynotes/core/theme/app_dimensions.dart';
import 'package:mynotes/features/home/model/note_model.dart';

class PinnedSection extends StatelessWidget {
  final List<NoteModel> pinnedNotes;
  final Function(NoteModel)? onEditNote;
  final Function(NoteModel)? onDeleteNote;
  final Function(NoteModel)? onPinNote;

  const PinnedSection({
    super.key,
    required this.pinnedNotes,
    this.onEditNote,
    this.onDeleteNote,
    this.onPinNote,
  });

  @override
  Widget build(BuildContext context) {
    if (pinnedNotes.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingMD,
            vertical: AppDimensions.spacingSM,
          ),
          child: Row(
            children: [
              Icon(
                Icons.push_pin,
                color: AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(width: AppDimensions.spacingXS),
              Text(
                'Pinned Notes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        SizedBox(
          height: 210,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMD,
            ),
            itemCount: pinnedNotes.length,
            itemBuilder: (context, index) {
              final note = pinnedNotes[index];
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
          ),
        ),
      ],
    );
  }
}
