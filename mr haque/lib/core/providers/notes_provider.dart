import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/payment.dart';

class NotesProvider extends ChangeNotifier {
  List<Note> _notes = [];
  bool _loading = false;

  List<Note> get notes => _notes;
  bool get loading => _loading;

  Future<void> loadNotes() async {
    _loading = true;
    notifyListeners();
    try {
      final maps = await DatabaseHelper.instance.getNotes();
      _notes = maps.map((m) => Note.fromMap(m)).toList();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<int> addNote(Note note) async {
    final id = await DatabaseHelper.instance.insertNote(note.toMap());
    await loadNotes();
    return id;
  }

  Future<void> updateNote(Note note) async {
    await DatabaseHelper.instance.updateNote(note.id!, note.toMap());
    await loadNotes();
  }

  Future<void> deleteNote(int id) async {
    await DatabaseHelper.instance.deleteNote(id);
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }
}
