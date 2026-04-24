class AttendanceRecord {
  final int? id;
  final int workerId;
  final String date;
  final String? status; // 'P', 'A', 'OT', null
  final double otHours;
  // Joined fields
  final String? workerName;
  final String? workerPhoto;
  final double? dailyWage;

  AttendanceRecord({
    this.id,
    required this.workerId,
    required this.date,
    this.status,
    this.otHours = 0,
    this.workerName,
    this.workerPhoto,
    this.dailyWage,
  });

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map['id'],
      workerId: map['worker_id'],
      date: map['date'] ?? '',
      status: map['status'],
      otHours: (map['ot_hours'] ?? 0).toDouble(),
      workerName: map['name'],
      workerPhoto: map['photo_path'],
      dailyWage: map['daily_wage'] != null ? (map['daily_wage'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'worker_id': workerId,
      'date': date,
      'status': status,
      'ot_hours': otHours,
    };
  }

  AttendanceRecord copyWith({
    String? status,
    double? otHours,
  }) {
    return AttendanceRecord(
      id: id,
      workerId: workerId,
      date: date,
      status: status ?? this.status,
      otHours: otHours ?? this.otHours,
      workerName: workerName,
      workerPhoto: workerPhoto,
      dailyWage: dailyWage,
    );
  }

  bool get isPresent => status == 'P' || status == 'OT';
  bool get isAbsent => status == 'A';
  bool get isOT => status == 'OT';
}
