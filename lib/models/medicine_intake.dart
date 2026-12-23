class MedicineIntake {
  static const Object _unset = Object();

  final String id;
  final String userId;
  final String medicineId;
  final String medicineName;
  final String dosage;
  final String scheduledTime; // e.g. "08:00"
  final DateTime? actualTime; // Actual timestamp of intake event
  final String status; // 'taken', 'skipped', 'missed', 'pending'
  final String date; // yyyy-MM-dd

  MedicineIntake({
    required this.id,
    this.userId = '',
    required this.medicineId,
    required this.medicineName,
    required this.dosage,
    required this.scheduledTime,
    this.actualTime,
    required this.status,
    required this.date,
  });

  MedicineIntake copyWith({
    String? id,
    String? userId,
    String? medicineId,
    String? medicineName,
    String? dosage,
    String? scheduledTime,
    Object? actualTime = _unset,
    String? status,
    String? date,
  }) {
    return MedicineIntake(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      dosage: dosage ?? this.dosage,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      actualTime: identical(actualTime, _unset)
          ? this.actualTime
          : actualTime as DateTime?,
      status: status ?? this.status,
      date: date ?? this.date,
    );
  }

  // Convert to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'medicineId': medicineId,
      'medicineName': medicineName,
      'dosage': dosage,
      'scheduledTime': scheduledTime,
      'actualTime': actualTime?.toIso8601String(),
      'status': status,
      'date': date,
    };
  }

  // Parse from Map returned by SQLite
  factory MedicineIntake.fromMap(Map<String, dynamic> map) {
    return MedicineIntake(
      id: map['id'] as String,
      userId: map['userId'] as String? ?? '',
      medicineId: map['medicineId'] as String,
      medicineName: map['medicineName'] as String,
      dosage: map['dosage'] as String,
      scheduledTime: map['scheduledTime'] as String,
      actualTime: map['actualTime'] != null ? DateTime.parse(map['actualTime'] as String) : null,
      status: map['status'] as String,
      date: map['date'] as String,
    );
  }
}
