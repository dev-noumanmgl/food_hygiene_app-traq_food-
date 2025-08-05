import 'package:food_hygiene_app/data/models/archive_model.dart';
import 'package:food_hygiene_app/data/models/temperature_model.dart';
import 'package:food_hygiene_app/data/models/oil_model.dart';
import 'package:food_hygiene_app/data/models/reception_model.dart';
import 'package:food_hygiene_app/data/models/traceability_model.dart';
import 'package:food_hygiene_app/data/models/cooling_model.dart';
import 'package:food_hygiene_app/data/repositories/temperature_repository.dart';
import 'package:food_hygiene_app/data/repositories/oil_tracking_repository.dart';
import 'package:food_hygiene_app/data/repositories/reception_repository.dart';
import 'package:food_hygiene_app/data/repositories/traceability_repository.dart';
import 'package:food_hygiene_app/data/repositories/cooling_repository.dart';

class ArchiveRepository {
  final TemperatureRepository _tempRepo;
  final OilRepository _oilRepo;
  final ReceptionRepository _receptionRepo;
  final TraceabilityRepository _traceabilityRepo;
  final CoolingRepository _coolingRepo;

  ArchiveRepository(
    this._tempRepo,
    this._oilRepo,
    this._receptionRepo,
    this._traceabilityRepo,
    this._coolingRepo,
  );

  Future<List<ArchiveRecord>> getAllRecords({
    DateTime? startDate,
    DateTime? endDate,
    List<ArchiveRecordType>? types,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final now = DateTime.now();
      final sixMonthsAgo = now.subtract(const Duration(days: 180));
      
      final start = startDate ?? sixMonthsAgo;
      final end = endDate ?? now;
      
      final allRecords = <ArchiveRecord>[];
      
      if (types == null || types.contains(ArchiveRecordType.temperature)) {
        final tempRecords = await _tempRepo.getTodayRecords();
        allRecords.addAll(tempRecords
            .where((r) => r.timestamp.isAfter(start) && r.timestamp.isBefore(end))
            .map(ArchiveRecord.fromTemperature));
      }
      
      if (types == null || types.contains(ArchiveRecordType.oil)) {
        final oilRecords = await _oilRepo.getOilRecords();
        allRecords.addAll(oilRecords
            .where((r) => r.recordDate.isAfter(start) && r.recordDate.isBefore(end))
            .map(ArchiveRecord.fromOil));
      }
      
      if (types == null || types.contains(ArchiveRecordType.reception)) {
        final receptionRecords = await _receptionRepo.getRecords();
        allRecords.addAll(receptionRecords
            .where((r) => r.recordDate.isAfter(start) && r.recordDate.isBefore(end))
            .map(ArchiveRecord.fromReception));
      }
      
      if (types == null || types.contains(ArchiveRecordType.traceability)) {
        final traceabilityRecords = await _traceabilityRepo.getRecords();
        allRecords.addAll(traceabilityRecords
            .where((r) => r.recordDate.isAfter(start) && r.recordDate.isBefore(end))
            .map(ArchiveRecord.fromTraceability));
      }
      
      if (types == null || types.contains(ArchiveRecordType.cooling)) {
        final coolingRecords = await _coolingRepo.getRecords();
        allRecords.addAll(coolingRecords
            .where((r) => r.recordDate.isAfter(start) && r.recordDate.isBefore(end))
            .map(ArchiveRecord.fromCooling));
      }
      
      allRecords.sort((a, b) => b.recordDate.compareTo(a.recordDate));
      
      if (offset >= allRecords.length) return [];
      final endIndex = offset + limit;
      return allRecords.sublist(
        offset,
        endIndex > allRecords.length ? allRecords.length : endIndex,
      );
    } catch (e) {
      throw Exception('Failed to get archive records: $e');
    }
  }
}