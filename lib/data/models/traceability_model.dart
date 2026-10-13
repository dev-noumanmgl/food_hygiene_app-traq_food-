import 'package:hive/hive.dart';

part 'traceability_model.g.dart';

@HiveType(typeId: 5)
class TraceabilityRecord {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final DateTime recordDate;
  
  @HiveField(2)
  final String productName;
  
  @HiveField(3)
  final String batchNumber;
  
  @HiveField(4)
  final String supplier;
  
  @HiveField(5)
  final DateTime? expiryDate;
  
  @HiveField(6)
  final String storageLocation;
  
  @HiveField(7)
  final String recordedBy;
  
  @HiveField(8)
  final String? notes;
  
  @HiveField(9)
  final String? photoPath;
  
  @HiveField(10)
  final String? signaturePath;

  @HiveField(11)
  final String? quantity;

  @HiveField(12)
  final DateTime? receivedDate;

  @HiveField(13)
  final String? allergenInfo;

  @HiveField(14)
  final String? destination;

  TraceabilityRecord({
    required this.id,
    required this.recordDate,
    required this.productName,
    required this.batchNumber,
    required this.supplier,
    this.expiryDate,
    required this.storageLocation,
    required this.recordedBy,
    this.notes,
    this.photoPath,
    this.signaturePath,
    this.quantity,
    this.receivedDate,
    this.allergenInfo,
    this.destination,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recordDate': recordDate.toIso8601String(),
      'productName': productName,
      'batchNumber': batchNumber,
      'supplier': supplier,
      'expiryDate': expiryDate?.toIso8601String(),
      'storageLocation': storageLocation,
      'recordedBy': recordedBy,
      'notes': notes,
      'photoPath': photoPath,
      'signaturePath': signaturePath,
      'quantity': quantity,
      'receivedDate': receivedDate?.toIso8601String(),
      'allergenInfo': allergenInfo,
      'destination': destination,
    };
  }

  TraceabilityRecord copyWith({
    DateTime? recordDate,
    String? productName,
    String? batchNumber,
    String? supplier,
    DateTime? expiryDate,
    String? storageLocation,
    String? recordedBy,
    String? notes,
    String? photoPath,
    String? signaturePath,
    String? quantity,
    DateTime? receivedDate,
    String? allergenInfo,
    String? destination,
  }) {
    return TraceabilityRecord(
      id: id,
      recordDate: recordDate ?? this.recordDate,
      productName: productName ?? this.productName,
      batchNumber: batchNumber ?? this.batchNumber,
      supplier: supplier ?? this.supplier,
      expiryDate: expiryDate ?? this.expiryDate,
      storageLocation: storageLocation ?? this.storageLocation,
      recordedBy: recordedBy ?? this.recordedBy,
      notes: notes ?? this.notes,
      photoPath: photoPath ?? this.photoPath,
      signaturePath: signaturePath ?? this.signaturePath,
      quantity: quantity ?? this.quantity,
      receivedDate: receivedDate ?? this.receivedDate,
      allergenInfo: allergenInfo ?? this.allergenInfo,
      destination: destination ?? this.destination,
    );
  }
}
