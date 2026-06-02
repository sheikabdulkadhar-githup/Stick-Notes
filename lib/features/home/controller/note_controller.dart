import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:mynotes/features/home/model/note_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class NoteController {
  final List<NoteModel> _notes = [];
  static const String _fileName = 'notes.json';
  final VoidCallback? onNotesLoaded;

  List<NoteModel> get notes => _notes;

  int get noteCount => _notes.length;

  NoteController({this.onNotesLoaded}) {
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File(path.join(directory.path, _fileName));
      
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonList = json.decode(jsonString) as List;
        
        _notes.clear();
        for (var json in jsonList) {
          _notes.add(NoteModel.fromJson(json));
        }
      }
    } catch (e) {
      // Log error or handle appropriately
      print('Error loading notes: $e');
    } finally {
      onNotesLoaded?.call();
    }
  }

  Future<void> _saveNotes() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File(path.join(directory.path, _fileName));
      final jsonString = json.encode(_notes.map((note) => note.toJson()).toList());
      await file.writeAsString(jsonString);
    } catch (e) {
      // Log error or handle appropriately
      print('Error saving notes: $e');
    }
  }

  void addNote(NoteModel note) {
    _notes.add(note);
    _saveNotes();
  }

  void removeNote(int index) {
    _notes.removeAt(index);
    _saveNotes();
  }

  void removeNoteById(String id) {
    _notes.removeWhere((note) => note.id == id);
    _saveNotes();
  }

  void updateNote(int index, NoteModel note) {
    _notes[index] = note;
    _saveNotes();
  }

  void togglePin(int index) {
    _notes[index] = _notes[index].copyWith(isPinned: !_notes[index].isPinned);
    _saveNotes();
  }

  NoteModel? getNote(int index) {
    return _notes.length > index ? _notes[index] : null;
  }

  List<NoteModel> getPinnedNotes() {
    return _notes.where((note) => note.isPinned).toList();
  }

  List<NoteModel> getUnpinnedNotes() {
    return _notes.where((note) => !note.isPinned).toList();
  }

  void clearAllNotes() {
    _notes.clear();
    _saveNotes();
  }
}