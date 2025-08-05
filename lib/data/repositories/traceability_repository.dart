import 'package:hive/hive.dart';
import 'package:food_hygiene_app/data/models/traceability_model.dart';
import 'package:food_hygiene_app/data/repositories/auth_repository.dart';

class TraceabilityRepository {
  final AuthRepository _authRepo;
  static const String _boxName = 'traceability_records';

  TraceabilityRepository(this._authRepo);

  String _getUserBoxName() {
    return '${_authRepo.getUserBoxPrefix()}$_boxName';
  }

  Future<Box<TraceabilityRecord>> _openBox() async {
    final boxName = _getUserBoxName();
    try {
      if (!Hive.isBoxOpen(boxName)) {
        return await Hive.openBox<TraceabilityRecord>(boxName);
      }
      return Hive.box<TraceabilityRecord>(boxName);
    } catch (e) {
      throw Exception('Failed to open traceability records box: $e');
    }
  }

  Future<List<TraceabilityRecord>> getRecords({DateTime? startDate}) async {
    final box = await _openBox();
    try {
      final sixMonthsAgo = DateTime.now().subtract(const Duration(days: 180));
      
      var records = box.values.where((record) => record.recordDate.isAfter(sixMonthsAgo));
      
      if (startDate != null) {
        records = records.where((record) => record.recordDate.isAfter(startDate));
      }
      
      return records.toList()..sort((a, b) => b.recordDate.compareTo(a.recordDate));
    } catch (e) {
      throw Exception('Failed to get traceability records: $e');
    }
  }

  Future<List<String>> getProductNames() async {
    final box = await _openBox();
    try {
      return box.values.map((record) => record.productName).toSet().toList();
    } catch (e) {
      throw Exception('Failed to get product names: $e');
    }
  }

  Future<void> addRecord(TraceabilityRecord record) async {
    final box = await _openBox();
    try {
      await box.put(record.id, record);
      await _cleanupOldRecords();
    } catch (e) {
      throw Exception('Failed to add traceability record: $e');
    }
  }

  Future<void> updateRecord(TraceabilityRecord record) async {
    final box = await _openBox();
    try {
      await box.put(record.id, record);
      await _cleanupOldRecords();
    } catch (e) {
      throw Exception('Failed to update traceability record: $e');
    }
  }

  Future<void> deleteRecord(String id) async {
    final box = await _openBox();
    try {
      await box.delete(id);
    } catch (e) {
      throw Exception('Failed to delete traceability record: $e');
    }
  }

  Future<void> _cleanupOldRecords() async {
    final box = await _openBox();
    try {
      final sixMonthsAgo = DateTime.now().subtract(const Duration(days: 180));
      
      final oldRecords = box.values.where((record) => record.recordDate.isBefore(sixMonthsAgo));
      
      for (final record in oldRecords) {
        await box.delete(record.id);
      }
    } catch (e) {
      throw Exception('Failed to cleanup old records: $e');
    }
  }
}