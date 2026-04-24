import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/attendance_record.dart';
import '../models/worker.dart';

class AttendanceProvider extends ChangeNotifier {
  Map<int, AttendanceRecord> _attendanceMap = {};
  List<Worker> _workersForDate = [];
  bool _loading = false;
  String _selectedDate = '';
  Map<String, dynamic> _todaySummary = {};

  Map<int, AttendanceRecord> get attendanceMap => _attendanceMap;
  List<Worker> get workersForDate => _workersForDate;
  bool get loading => _loading;
  String get selectedDate => _selectedDate;
  Map<String, dynamic> get todaySummary => _todaySummary;

  Future<void> loadAttendanceForDate(String date) async {
    _loading = true;
    _selectedDate = date;
    notifyListeners();

    try {
      // Load all active workers
      final workerMaps = await DatabaseHelper.instance.getWorkers();
      _workersForDate = workerMaps.map((m) => Worker.fromMap(m)).toList();

      // Load attendance for this date
      final attendanceMaps =
          await DatabaseHelper.instance.getAttendanceByDate(date);

      _attendanceMap = {};
      for (final map in attendanceMaps) {
        final record = AttendanceRecord.fromMap(map);
        _attendanceMap[record.workerId] = record;
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadTodaySummary(String date) async {
    final result =
        await DatabaseHelper.instance.getTodayAttendanceSummary(date);
    if (result.isNotEmpty) {
      _todaySummary = Map<String, dynamic>.from(result.first);
      notifyListeners();
    }
  }

  Future<void> markAttendance(int workerId, String status, double otHours) async {
    final record = AttendanceRecord(
      workerId: workerId,
      date: _selectedDate,
      status: status,
      otHours: otHours,
    );
    await DatabaseHelper.instance.upsertAttendance(record.toMap());
    _attendanceMap[workerId] = record;
    notifyListeners();
  }

  Future<void> markAllPresent() async {
    for (final worker in _workersForDate) {
      await markAttendance(worker.id!, 'P', 0);
    }
  }

  Future<Map<String, dynamic>> getWorkerMonthSummary(
      int workerId, String month) async {
    return await DatabaseHelper.instance.getAttendanceSummary(workerId, month);
  }

  Future<List<AttendanceRecord>> getWorkerMonthAttendance(
      int workerId, String month) async {
    final maps =
        await DatabaseHelper.instance.getWorkerAttendance(workerId, month);
    return maps.map((m) => AttendanceRecord.fromMap(m)).toList();
  }

  String? getStatus(int workerId) => _attendanceMap[workerId]?.status;
  double getOtHours(int workerId) =>
      _attendanceMap[workerId]?.otHours ?? 0;

  int get presentCount =>
      _attendanceMap.values.where((a) => a.status == 'P').length;
  int get absentCount =>
      _attendanceMap.values.where((a) => a.status == 'A').length;
  int get otCount =>
      _attendanceMap.values.where((a) => a.status == 'OT').length;
}
