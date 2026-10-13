import 'package:hive/hive.dart';

part 'oil_model.g.dart';

@HiveType(typeId: 2)
class OilRecord {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String fryerName;
  
  @HiveField(2)
  final DateTime recordDate;
  
  @HiveField(3)
  final int usageCount;
  
  @HiveField(4)
  final int maxUsage;
  
  @HiveField(5)
  final String notes;
  
  @HiveField(6)
  final String recordedBy;
  
  @HiveField(7)
  final String? photoPath;
  
  @HiveField(8)
  final String? signaturePath;

  @HiveField(9)
  final String controlType;

  @HiveField(10)
  final double? polarity;

  @HiveField(11)
  final String? oilBrand;

  @HiveField(12)
  final String? kitchenArea;

  @HiveField(13)
  final String? filterStatus;

  OilRecord({
    required this.id,
    required this.fryerName,
    required this.recordDate,
    required this.usageCount,
    required this.maxUsage,
    this.notes = '',
    required this.recordedBy,
    this.photoPath,
    this.signaturePath,
    this.controlType = 'Change + cleaning',
    this.polarity,
    this.oilBrand,
    this.kitchenArea,
    this.filterStatus,
  });

  bool get needsReplacement => usageCount >= maxUsage;
  double get usagePercentage => usageCount / maxUsage;

  OilRecord copyWith({
    String? id,
    String? fryerName,
    DateTime? recordDate,
    int? usageCount,
    int? maxUsage,
    String? notes,
    String? recordedBy,
    String? photoPath,
    String? signaturePath,
    String? controlType,
    double? polarity,
    String? oilBrand,
    String? kitchenArea,
    String? filterStatus,
  }) {
    return OilRecord(
      id: id ?? this.id,
      fryerName: fryerName ?? this.fryerName,
      recordDate: recordDate ?? this.recordDate,
      usageCount: usageCount ?? this.usageCount,
      maxUsage: maxUsage ?? this.maxUsage,
      notes: notes ?? this.notes,
      recordedBy: recordedBy ?? this.recordedBy,
      photoPath: photoPath ?? this.photoPath,
      signaturePath: signaturePath ?? this.signaturePath,
      controlType: controlType ?? this.controlType,
      polarity: polarity ?? this.polarity,
      oilBrand: oilBrand ?? this.oilBrand,
      kitchenArea: kitchenArea ?? this.kitchenArea,
      filterStatus: filterStatus ?? this.filterStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fryerName': fryerName,
      'recordDate': recordDate.toIso8601String(),
      'usageCount': usageCount,
      'maxUsage': maxUsage,
      'notes': notes,
      'recordedBy': recordedBy,
      'photoPath': photoPath,
      'signaturePath': signaturePath,
      'controlType': controlType,
      'polarity': polarity,
      'oilBrand': oilBrand,
      'kitchenArea': kitchenArea,
      'filterStatus': filterStatus,
      'needsReplacement': needsReplacement,
    };
  }
}
