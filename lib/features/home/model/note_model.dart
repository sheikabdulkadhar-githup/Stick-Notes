import 'package:flutter/material.dart';

class NoteModel {
  final String id;
  final String content;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isPinned;
  final Color noteColor;
  final DateTime? reminderDateTime;

  NoteModel({
    required this.id,
    required this.content,
    required this.createdAt,
    this.updatedAt,
    this.isPinned = false,
    this.noteColor = const Color(0xFFFFEB3B),
    this.reminderDateTime,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      isPinned: json['isPinned'] as bool? ?? false,
      noteColor: Color(json['noteColor'] as int? ?? 0xFFFFEB3B),
      reminderDateTime: json['reminderDateTime'] != null
          ? DateTime.parse(json['reminderDateTime'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      'isPinned': isPinned,
      'noteColor': noteColor.toARGB32(),
      if (reminderDateTime != null) 'reminderDateTime': reminderDateTime!.toIso8601String(),
    };
  }

  NoteModel copyWith({
    String? id,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPinned,
    Color? noteColor,
    DateTime? reminderDateTime,
  }) {
    return NoteModel(
      id: id ?? this.id,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      noteColor: noteColor ?? this.noteColor,
      reminderDateTime: reminderDateTime ?? this.reminderDateTime,
    );
  }
}
