import 'package:hive/hive.dart';
import 'package:food_hygiene_app/data/models/temperature_model.dart';
import 'package:food_hygiene_app/data/models/oil_model.dart';
import 'package:food_hygiene_app/data/models/reception_model.dart';
import 'package:food_hygiene_app/data/models/traceability_model.dart';
import 'package:food_hygiene_app/data/models/cooling_model.dart';

part 'archive_model.g.dart';

@HiveType(typeId: 7)
enum ArchiveRecordType {
  @HiveField(0)
  temperature,
  @HiveField(1)
  oil,
  @HiveField(2)
  reception,
  @HiveField(3)
  traceability,
  @HiveField(4)
  cooling,
}

@HiveType(typeId: 8)
class ArchiveRecord {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final ArchiveRecordType type;
  
  @HiveField(2)
  final DateTime recordDate;
  
  @HiveField(3)
  final String title;
  
  @HiveField(4)
  final String details;
  
  @HiveField(5)
  final bool isCompliant;
  
  @HiveField(6)
  final String? photoPath;
  
  @HiveField(7)
  final String? signaturePath;

  ArchiveRecord({
    required this.id,
    required this.type,
    required this.recordDate,
    required this.title,
    required this.details,
    required this.isCompliant,
    this.photoPath,
    this.signaturePath,
  });

  factory ArchiveRecord.fromTemperature(TemperatureRecord record) {
    return ArchiveRecord(
      id: record.deviceName + record.timestamp.toString(),
      type: ArchiveRecordType.temperature,
      recordDate: record.timestamp,
      title: '${record.deviceName} (${record.deviceType})',
      details: 'Temperature: ${record.formattedTemperature}',
      isCompliant: record.isCompliant,
    );
  }

  factory ArchiveRecord.fromOil(OilRecord record) {
    return ArchiveRecord(
      id: record.id,
      type: ArchiveRecordType.oil,
      recordDate: record.recordDate,
      title: '${record.fryerName} - ${record.controlType}',
      details: 'Usage: ${record.usageCount}/${record.maxUsage}',
      isCompliant: !record.needsReplacement,
      photoPath: record.photoPath,
      signaturePath: record.signaturePath,
    );
  }

  factory ArchiveRecord.fromReception(ReceptionRecord record) {
    return ArchiveRecord(
      id: record.id,
      type: ArchiveRecordType.reception,
      recordDate: record.recordDate,
      title: '${record.supplierName} - ${record.productName}',
      details: record.isCompliant ? 'Compliant' : 'Non-Compliant',
      isCompliant: record.isCompliant,
      photoPath: record.deliveryNotePath,
      signaturePath: record.signaturePath,
    );
  }

  factory ArchiveRecord.fromTraceability(TraceabilityRecord record) {
    return ArchiveRecord(
      id: record.id,
      type: ArchiveRecordType.traceability,
      recordDate: record.recordDate,
      title: record.productName,
      details: 'Batch: ${record.batchNumber} | Location: ${record.storageLocation}',
      isCompliant: true,
      photoPath: record.photoPath,
      signaturePath: record.signaturePath,
    );
  }

  factory ArchiveRecord.fromCooling(CoolingRecord record) {
    return ArchiveRecord(
      id: record.id,
      type: ArchiveRecordType.cooling,
      recordDate: record.recordDate,
      title: '${record.productName} - ${record.coolingMethod}',
      details: '${record.initialTemperature}°C → ${record.finalTemperature}°C',
      isCompliant: record.isCompliant,
      photoPath: record.photoPath,
      signaturePath: record.signaturePath,
    );
  }
}