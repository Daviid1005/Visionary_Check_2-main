import 'package:uuid/uuid.dart';

class BillCollection {
  final String id;
  final double denomination;
  final String currency;
  final String country;
  final int? yearIssued;
  final String? serialNumber;
  final String condition; // excellent, good, fair, poor
  final String? notes;
  final String? imagePath;
  final DateTime acquisitionDate;
  final double? estimatedValue;
  final bool rare;
  final DateTime createdAt;
  final DateTime updatedAt;

  BillCollection({
    String? id,
    required this.denomination,
    required this.currency,
    required this.country,
    this.yearIssued,
    this.serialNumber,
    required this.condition,
    this.notes,
    this.imagePath,
    DateTime? acquisitionDate,
    this.estimatedValue,
    this.rare = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        acquisitionDate = acquisitionDate ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'id': id,
    'denomination': denomination,
    'currency': currency,
    'country': country,
    'year_issued': yearIssued,
    'serial_number': serialNumber,
    'condition': condition,
    'notes': notes,
    'image_path': imagePath,
    'acquisition_date': acquisitionDate.toIso8601String(),
    'estimated_value': estimatedValue,
    'rare': rare ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory BillCollection.fromMap(Map<String, dynamic> map) => BillCollection(
    id: map['id'],
    denomination: map['denomination'],
    currency: map['currency'],
    country: map['country'],
    yearIssued: map['year_issued'],
    serialNumber: map['serial_number'],
    condition: map['condition'],
    notes: map['notes'],
    imagePath: map['image_path'],
    acquisitionDate: DateTime.parse(map['acquisition_date']),
    estimatedValue: map['estimated_value'],
    rare: (map['rare'] as int?) == 1,
    createdAt: DateTime.parse(map['created_at']),
    updatedAt: DateTime.parse(map['updated_at']),
  );

  BillCollection copyWith({
    String? id,
    double? denomination,
    String? currency,
    String? country,
    int? yearIssued,
    String? serialNumber,
    String? condition,
    String? notes,
    String? imagePath,
    DateTime? acquisitionDate,
    double? estimatedValue,
    bool? rare,
  }) =>
      BillCollection(
        id: id ?? this.id,
        denomination: denomination ?? this.denomination,
        currency: currency ?? this.currency,
        country: country ?? this.country,
        yearIssued: yearIssued ?? this.yearIssued,
        serialNumber: serialNumber ?? this.serialNumber,
        condition: condition ?? this.condition,
        notes: notes ?? this.notes,
        imagePath: imagePath ?? this.imagePath,
        acquisitionDate: acquisitionDate ?? this.acquisitionDate,
        estimatedValue: estimatedValue ?? this.estimatedValue,
        rare: rare ?? this.rare,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );
}