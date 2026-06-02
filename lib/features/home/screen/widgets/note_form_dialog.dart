import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mynotes/core/common_widgets/custom_button.dart';
import 'package:mynotes/core/theme/app_colors.dart';
import 'package:mynotes/core/theme/app_dimensions.dart';
import 'package:mynotes/core/utils/app_validators.dart';
import 'package:mynotes/core/services/local_notifications_service.dart';
import 'package:mynotes/features/home/model/note_model.dart';

typedef OnNoteAdded = void Function(NoteModel);
typedef OnNoteUpdated = void Function(NoteModel);

class NoteFormDialog extends StatefulWidget {
  final NoteModel? note;
  final OnNoteAdded? onNoteAdded;
  final OnNoteUpdated? onNoteUpdated;

  const NoteFormDialog({
    super.key,
    this.note,
    this.onNoteAdded,
    this.onNoteUpdated,
  });

  @override
  State<NoteFormDialog> createState() => _NoteFormDialogState();
}

class _NoteFormDialogState extends State<NoteFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _controller;
  late Color _selectedColor;
  bool _isPinned = false;
  DateTime? _reminderDateTime;
  final LocalNotificationsService _localNotifications = LocalNotificationsService();

  Color _getDarkAccentColor(Color noteColor) {
    if (noteColor == AppColors.noteYellow) {
      return const Color(0xFFD84315);
    } else if (noteColor == AppColors.noteBlue) {
      return const Color(0xFF0D47A1);
    } else if (noteColor == AppColors.noteGreen) {
      return const Color(0xFF1B5E20);
    } else if (noteColor == AppColors.noteRed) {
      return const Color(0xFFB71C1C);
    } else if (noteColor == AppColors.notePurple) {
      return const Color(0xFF4A148C);
    }
    return AppColors.primary;
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.note?.content ?? '');
    _selectedColor = widget.note?.noteColor ?? AppColors.noteYellow;
    _isPinned = widget.note?.isPinned ?? false;
    _reminderDateTime = widget.note?.reminderDateTime; // Use existing reminder or null
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _reminderDateTime ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_reminderDateTime ?? DateTime.now()),
      );

      if (pickedTime != null) {
        setState(() {
          _reminderDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _saveNote(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      final note = NoteModel(
        id: widget.note?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        content: _controller.text.trim(),
        createdAt: widget.note?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        isPinned: _isPinned,
        noteColor: _selectedColor,
        reminderDateTime: _reminderDateTime,
      );

      // Schedule notification if reminder is set and in the future
      if (_reminderDateTime != null && _reminderDateTime!.isAfter(DateTime.now())) {
        await _scheduleNotification(note, _reminderDateTime!);
      }

      if (widget.note != null) {
        widget.onNoteUpdated?.call(note);
      } else {
        widget.onNoteAdded?.call(note);
      }

      Navigator.pop(context, note);
    }
  }

  Future<void> _scheduleNotification(NoteModel note, DateTime reminderTime) async {
    // Check if the reminder time is in the future
    if (reminderTime.isBefore(DateTime.now())) {
      print('❌ Reminder time is in the past, not scheduling notification');
      return;
    }

    final contentPreview = note.content.length > 50 
        ? '${note.content.substring(0, 50)}...' 
        : note.content;
    
    try {
      final notificationId = await _localNotifications.scheduleNotification(
        title: '📝 Note Reminder',
        body: contentPreview,
        scheduledTime: reminderTime,
        id: int.parse(note.id.substring(note.id.length - 6)),
        payload: note.id,
      );
      print('✅ Notification scheduled successfully with ID: $notificationId for time: $reminderTime');
      
      // Verify it was scheduled
      final pending = await _localNotifications.getPendingNotifications();
      print('📋 Total pending notifications: ${pending.length}');
    } catch (e) {
      print('❌ Error scheduling notification: $e');
    }
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'No reminder set';
    return DateFormat('MMM dd, yyyy - hh:mm a').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.note != null;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        constraints: BoxConstraints(
          maxWidth: 450,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Beautiful Header
              Container(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _selectedColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isEdit ? Icons.edit_note_rounded : Icons.note_add_rounded,
                        color: _getDarkAccentColor(_selectedColor),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        isEdit ? 'Edit Sticky Note' : 'Create Sticky Note',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    // Elegant pin button in the header
                    IconButton(
                      icon: Icon(
                        _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                        color: _isPinned ? AppColors.primary : Colors.grey.shade400,
                      ),
                      tooltip: _isPinned ? 'Unpin Note' : 'Pin Note',
                      onPressed: () {
                        setState(() {
                          _isPinned = !_isPinned;
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              
              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sticky-Note themed input area
                      Container(
                        decoration: BoxDecoration(
                          color: _selectedColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.black.withOpacity(0.04),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              offset: const Offset(0, 3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Frosted tape effect at the top center of the input box
                            Positioned(
                              top: -28,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Transform.rotate(
                                  angle: -0.04,
                                  child: Container(
                                    width: 55,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.4),
                                      borderRadius: BorderRadius.circular(2),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.03),
                                          blurRadius: 1,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            TextFormField(
                              controller: _controller,
                              autofocus: true,
                              maxLines: 6,
                              minLines: 4,
                              validator: AppValidators.validateNotEmpty,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.5,
                                color: _getDarkAccentColor(_selectedColor).withOpacity(0.85),
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Write down your thoughts...',
                                hintStyle: TextStyle(
                                  fontSize: 16,
                                  color: _getDarkAccentColor(_selectedColor).withOpacity(0.45),
                                  fontWeight: FontWeight.w400,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Color Selection Header
                      Row(
                        children: [
                          const Icon(Icons.palette_outlined, size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            'Note Theme Color',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      // Gorgeous Color Chips Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildColorSelector(AppColors.noteYellow, 'Amber'),
                          _buildColorSelector(AppColors.noteBlue, 'Sky'),
                          _buildColorSelector(AppColors.noteGreen, 'Mint'),
                          _buildColorSelector(AppColors.noteRed, 'Rose'),
                          _buildColorSelector(AppColors.notePurple, 'Lavender'),
                        ],
                      ),
                      
                      const SizedBox(height: 28),
                      
                      // Reminder section
                      Row(
                        children: [
                          const Icon(Icons.notifications_none_rounded, size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            'Reminder Alert',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      // Premium Reminder Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _reminderDateTime != null
                                ? AppColors.success.withValues(alpha: 0.3)
                                : Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        child: InkWell(
                          onTap: _selectDateTime,
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _reminderDateTime != null
                                        ? AppColors.success.withValues(alpha: 0.15)
                                        : Colors.grey.shade100,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _reminderDateTime != null
                                        ? Icons.alarm_on_rounded
                                        : Icons.add_alarm_rounded,
                                    color: _reminderDateTime != null
                                        ? AppColors.success
                                        : Colors.grey.shade600,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _reminderDateTime != null
                                            ? _formatDateTime(_reminderDateTime)
                                            : 'No reminder scheduled',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: _reminderDateTime != null
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          color: _reminderDateTime != null
                                              ? AppColors.textPrimary
                                              : Colors.grey.shade500,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _reminderDateTime != null
                                            ? 'Tap to change reminder'
                                            : 'Tap to pick date & time',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_reminderDateTime != null)
                                  IconButton(
                                    icon: const Icon(Icons.clear_rounded, color: AppColors.error, size: 20),
                                    tooltip: 'Remove reminder',
                                    onPressed: () {
                                      setState(() {
                                        _reminderDateTime = null;
                                      });
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      // Notification tester
                      if (_reminderDateTime != null) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: () async {
                              await _localNotifications.showImmediateNotification(
                                title: '🔔 Test Notification',
                                body: 'This is how your note reminder will sound!',
                              );
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Sent a test notification alert!'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.bolt_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Quick-test reminder notification',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              
              // Bottom Footer Actions
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        foregroundColor: Colors.grey.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ),
                    const SizedBox(width: 12),
                    CustomButton(
                      text: isEdit ? 'Update Note' : 'Add Note',
                      width: 140,
                      height: 44,
                      backgroundColor: _getDarkAccentColor(_selectedColor),
                      onPressed: () => _saveNote(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorSelector(Color color, String tooltip) {
    final bool isSelected = _selectedColor == color;
    
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: () => setState(() => _selectedColor = color),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: isSelected
                ? Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: color == AppColors.noteYellow ? Colors.black87 : Colors.white,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}