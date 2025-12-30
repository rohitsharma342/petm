class Appointment {
  final String id;
  final String petId;
  final String title;
  final DateTime dateTime;
  final String vetName;
  final String vetAddress;
  final String notes;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  Appointment({
    required this.id,
    required this.petId,
    required this.title,
    required this.dateTime,
    required this.vetName,
    required this.vetAddress,
    required this.notes,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Appointment copyWith({
    String? id,
    String? petId,
    String? title,
    DateTime? dateTime,
    String? vetName,
    String? vetAddress,
    String? notes,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      vetName: vetName ?? this.vetName,
      vetAddress: vetAddress ?? this.vetAddress,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'petId': petId,
      'title': title,
      'dateTime': dateTime.toIso8601String(),
      'vetName': vetName,
      'vetAddress': vetAddress,
      'notes': notes,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] ?? '',
      petId: json['petId'] ?? '',
      title: json['title'] ?? '',
      dateTime: DateTime.parse(json['dateTime'] ?? DateTime.now().toIso8601String()),
      vetName: json['vetName'] ?? '',
      vetAddress: json['vetAddress'] ?? '',
      notes: json['notes'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  @override
  String toString() {
    return 'Appointment{id: $id, title: $title, dateTime: $dateTime, vetName: $vetName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Appointment && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}