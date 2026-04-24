import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/worker.dart';

class WorkerProvider extends ChangeNotifier {
  List<Worker> _workers = [];
  bool _loading = false;
  String _searchQuery = '';

  List<Worker> get workers => _searchQuery.isEmpty
      ? _workers
      : _workers
          .where((w) =>
              w.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();

  bool get loading => _loading;
  int get totalWorkers => _workers.length;

  Future<void> loadWorkers() async {
    _loading = true;
    notifyListeners();
    try {
      final maps = await DatabaseHelper.instance.getWorkers();
      _workers = maps.map((m) => Worker.fromMap(m)).toList();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Worker?> getWorker(int id) async {
    final map = await DatabaseHelper.instance.getWorker(id);
    return map != null ? Worker.fromMap(map) : null;
  }

  Future<int> addWorker(Worker worker) async {
    final id = await DatabaseHelper.instance.insertWorker(worker.toMap());
    await loadWorkers();
    return id;
  }

  Future<void> updateWorker(Worker worker) async {
    await DatabaseHelper.instance.updateWorker(worker.id!, worker.toMap());
    await loadWorkers();
  }

  Future<void> deleteWorker(int id) async {
    await DatabaseHelper.instance.softDeleteWorker(id);
    await loadWorkers();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }
}
