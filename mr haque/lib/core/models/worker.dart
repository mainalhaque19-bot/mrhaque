class Worker {
  final int? id;
  final String name;
  final String phone;
  final double dailyWage;
  final String joiningDate;
  final String? photoPath;
  final bool isActive;
  final String? createdAt;

  Worker({
    this.id,
    required this.name,
    required this.phone,
    required this.dailyWage,
    required this.joiningDate,
    this.photoPath,
    this.isActive = true,
    this.createdAt,
  });

  factory Worker.fromMap(Map<String, dynamic> map) {
    return Worker(
      id: map['id'],
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      dailyWage: (map['daily_wage'] ?? 0).toDouble(),
      joiningDate: map['joining_date'] ?? '',
      photoPath: map['photo_path'],
      isActive: (map['is_active'] ?? 1) == 1,
      createdAt: map['created_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      'daily_wage': dailyWage,
      'joining_date': joiningDate,
      'photo_path': photoPath,
      'is_active': isActive ? 1 : 0,
    };
  }

  Worker copyWith({
    int? id,
    String? name,
    String? phone,
    double? dailyWage,
    String? joiningDate,
    String? photoPath,
    bool? isActive,
  }) {
    return Worker(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      dailyWage: dailyWage ?? this.dailyWage,
      joiningDate: joiningDate ?? this.joiningDate,
      photoPath: photoPath ?? this.photoPath,
      isActive: isActive ?? this.isActive,
    );
  }
}
