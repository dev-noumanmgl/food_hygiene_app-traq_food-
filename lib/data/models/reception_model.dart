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
    );
  }
}