import 'package:hive/hive.dart';

part 'reception_model.g.dart';

@HiveType(typeId: 3)
class ReceptionRecord {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime recordDate;

  @HiveField(2)
  final String supplierName;

  @HiveField(3)
  final String productName;

  @HiveField(4)
  final bool isCompliant;

  @HiveField(5)
  final String? notes;

  @HiveField(6)
  final String recordedBy;

  @HiveField(7)
  final String? deliveryNotePath;

  @HiveField(8)
  final String? signaturePath;

  @HiveField(9)
  final double? productTemperature;

  @HiveField(10)
  final String? batchNumber;

  @HiveField(11)
  final String? quantity;

  @HiveField(12)
  final DateTime? expiryDate;

  @HiveField(13)
  final double? vehicleTemperature;

  @HiveField(14)
  final String? packagingCondition;

  ReceptionRecord({
    required this.id,
    required this.recordDate,
    required this.supplierName,
    required this.productName,
    required this.isCompliant,
    this.notes,
    required this.recordedBy,
    this.deliveryNotePath,
    this.signaturePath,
    this.productTemperature,
    this.batchNumber,
    this.quantity,
    this.expiryDate,
    this.vehicleTemperature,
    this.packagingCondition,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recordDate': recordDate.toIso8601String(),
      'supplierName': supplierName,
      'productName': productName,
      'isCompliant': isCompliant,
      'notes': notes,
      'recordedBy': recordedBy,
      'deliveryNotePath': deliveryNotePath,
      'signaturePath': signaturePath,
      'productTemperature': productTemperature,
      'batchNumber': batchNumber,
      'quantity': quantity,
      'expiryDate': expiryDate?.toIso8601String(),
      'vehicleTemperature': vehicleTemperature,
      'packagingCondition': packagingCondition,
    };
  }

  ReceptionRecord copyWith({
    DateTime? recordDate,
    String? supplierName,
    String? productName,
    bool? isCompliant,
    String? notes,
    String? deliveryNotePath,
    String? signaturePath,
    double? productTemperature,
    String? batchNumber,
    String? quantity,
    DateTime? expiryDate,
    double? vehicleTemperature,
    String? packagingCondition,
  }) {
    return ReceptionRecord(
      id: id,
      recordDate: recordDate ?? this.recordDate,
      supplierName: supplierName ?? this.supplierName,
      productName: productName ?? this.productName,
      isCompliant: isCompliant ?? this.isCompliant,
      notes: notes ?? this.notes,
      recordedBy: recordedBy,
      deliveryNotePath: deliveryNotePath ?? this.deliveryNotePath,
      signaturePath: signaturePath ?? this.signaturePath,
      productTemperature: productTemperature ?? this.productTemperature,
      batchNumber: batchNumber ?? this.batchNumber,
      quantity: quantity ?? this.quantity,
      expiryDate: expiryDate ?? this.expiryDate,
      vehicleTemperature: vehicleTemperature ?? this.vehicleTemperature,
      packagingCondition: packagingCondition ?? this.packagingCondition,
    );
  }
}
