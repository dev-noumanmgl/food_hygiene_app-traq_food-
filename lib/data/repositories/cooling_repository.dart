import 'package:hive/hive.dart';
import 'package:food_hygiene_app/data/models/cooling_model.dart';
import 'package:food_hygiene_app/data/repositories/auth_repository.dart';

class CoolingRepository {
  final AuthRepository _authRepo;
  static const String _boxName = 'cooling_records';

  CoolingRepository(this._authRepo);

  String _getUserBoxName() {
    return '${_authRepo.getUserBoxPrefix()}$_boxName';
  }

  Future<Box<CoolingRecord>> _openBox() async {
    final boxName = _getUserBoxName();
    try {
      if (!Hive.isBoxOpen(boxName)) {
        return await Hive.openBox<CoolingRecord>(boxName);
      }
      return Hive.box<CoolingRecord>(boxName);
    } catch (e) {
      throw Exception('Failed to open Hive box: $e');
    }
  }

  Future<List<CoolingRecord>> getRecords({DateTime? startDate}) async {
    final box = await _openBox();
    try {
      final sixMonthsAgo = DateTime.now().subtract(const Duration(days: 180));
      
      var records = box.values.where((record) => record.recordDate.isAfter(sixMonthsAgo));
      
      if (startDate != null) {
        records = records.where((record) => record.recordDate.isAfter(startDate));
      }
      
      return records.toList();
    } catch (e) {
      throw Exception('Failed to get cooling records: $e');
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

  Future<List<String>> getCoolingMethods() async {
    try {
      return ['Blast Chiller', 'Ice Bath', 'Shallow Pan', 'Cutting', 'Other'];
    } catch (e) {
      throw Exception('Failed to get cooling methods: $e');
    }
  }

  Future<void> addRecord(CoolingRecord record) async {
    final box = await _openBox();
    try {
      await box.put(record.id, record);
      await _cleanupOldRecords();
    } catch (e) {
      throw Exception('Failed to add cooling record: $e');
    }
  }

  Future<void> updateRecord(CoolingRecord record) async {
    final box = await _openBox();
    try {
      await box.put(record.id, record);
      await _cleanupOldRecords();
    } catch (e) {
      throw Exception('Failed to update cooling record: $e');
    }
  }

  Future<void> deleteRecord(String id) async {
    final box = await _openBox();
    try {
      await box.delete(id);
    } catch (e) {
      throw Exception('Failed to delete cooling record: $e');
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