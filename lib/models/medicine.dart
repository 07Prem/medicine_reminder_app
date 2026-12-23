class Medicine {
  static const Object _unset = Object();

  final String id;
  final String userId;
  final String name;
  final String dosage;
  final String type; // e.g., 'Tablet', 'Capsule', 'Syrup', etc.
  final String frequency; // e.g., 'Once a day', 'Twice a day', 'Custom'
  final List<String> reminderTimes; // List of times like ["08:00", "14:00"]
  final DateTime startDate;
  final DateTime endDate;
  final String? notes;
  final String? instructions; // e.g., 'Before food', 'After food'
  final int? quantity;
  final bool isActive;
  final String? imagePath; // Relative path to the app documents directory
  final DateTime createdAt;

  Medicine({
    required this.id,
    this.userId = '',
    required this.name,
    required this.dosage,
    required this.type,
    required this.frequency,
    required this.reminderTimes,
    required this.startDate,
    required this.endDate,
    this.notes,
    this.instructions,
    this.quantity,
    this.isActive = true,
    this.imagePath,
    required this.createdAt,
  });

  Medicine copyWith({
    String? id,
    String? userId,
    String? name,
    String? dosage,
    String? type,
    String? frequency,
    List<String>? reminderTimes,
    DateTime? startDate,
    DateTime? endDate,
    Object? notes = _unset,
    Object? instructions = _unset,
    Object? quantity = _unset,
    bool? isActive,
    Object? imagePath = _unset,
    DateTime? createdAt,
  }) {
    return Medicine(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      type: type ?? this.type,
      frequency: frequency ?? this.frequency,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notes: identical(notes, _unset) ? this.notes : notes as String?,
      instructions: identical(instructions, _unset)
          ? this.instructions
          : instructions as String?,
      quantity: identical(quantity, _unset) ? this.quantity : quantity as int?,
      isActive: isActive ?? this.isActive,
      imagePath: identical(imagePath, _unset)
          ? this.imagePath
          : imagePath as String?,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Convert to Map for SQLite database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'dosage': dosage,
      'type': type,
      'frequency': frequency,
      'reminderTimes': reminderTimes.join(
        ',',
      ), // Convert list ["08:00", "14:00"] to "08:00,14:00"
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'notes': notes,
      'instructions': instructions,
      'quantity': quantity,
      'isActive': isActive ? 1 : 0, // SQLite stores boolean as 1/0
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Parse from Map returned by SQLite database
  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'] as String,
      userId: map['userId'] as String? ?? '',
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      type: map['type'] as String,
      frequency: map['frequency'] as String,
      reminderTimes: (map['reminderTimes'] as String).isEmpty
          ? []
          : (map['reminderTimes'] as String).split(','),
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: DateTime.parse(map['endDate'] as String),
      notes: map['notes'] as String?,
      instructions: map['instructions'] as String?,
      quantity: map['quantity'] as int?,
      isActive: (map['isActive'] as int) == 1,
      imagePath: map['imagePath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
