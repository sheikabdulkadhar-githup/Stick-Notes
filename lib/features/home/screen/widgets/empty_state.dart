import 'package:flutter/material.dart';
import 'package:mynotes/core/common_widgets/custom_button.dart';
import 'package:mynotes/core/theme/app_colors.dart';
import 'package:mynotes/core/theme/app_dimensions.dart';

class EmptyState extends StatelessWidget {
  final VoidCallback? onAddNote;

  const EmptyState({
    super.key,
    this.onAddNote,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.note_add_outlined,
            size: 80,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppDimensions.spacingMD),
          Text(
            'No notes yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppDimensions.spacingSM),
          Text(
            'Add your first note to get started',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spacingLG),
          CustomButton(
            text: 'Add Note',
            onPressed: onAddNote,
            width: 200,
          ),
        ],
      ),
    );
  }
}
