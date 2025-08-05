import 'package:hive/hive.dart';
import 'package:food_hygiene_app/data/models/reception_model.dart';
import 'package:food_hygiene_app/data/repositories/auth_repository.dart';

class ReceptionRepository {
  final AuthRepository _authRepo;
  static const String _boxName = 'reception_records';

  ReceptionRepository(this._authRepo);

  String _getUserBoxName() {
    return '${_authRepo.getUserBoxPrefix()}$_boxName';
  }

  Future<Box<ReceptionRecord>> _openBox() async {
    final boxName = _getUserBoxName();
    try {
      if (!Hive.isBoxOpen(boxName)) {
        return await Hive.openBox<ReceptionRecord>(boxName);
      }
      return Hive.box<ReceptionRecord>(boxName);
    } catch (e) {
      throw Exception('Failed to open reception records box: $e');
    }
  }

  Future<List<ReceptionRecord>> getRecords({DateTime? startDate}) async {
    final box = await _openBox();
    try {
      DateTime sixMonthsAgo = DateTime.now().subtract(const Duration(days: 180));
      
      var records = box.values.where((record) => record.recordDate.isAfter(sixMonthsAgo));
      
      if (startDate != null) {
        records = records.where((record) => record.recordDate.isAfter(startDate));
      }
      
      return records.toList();
    } catch (e) {
      throw Exception('Failed to get reception records: $e');
    }
  }

  Future<List<String>> getSupplierNames() async {
    final box = await _openBox();
    try {
      return box.values.map((record) => record.supplierName).toSet().toList();
    } catch (e) {
      throw Exception('Failed to get supplier names: $e');
    }
  }

  Future<void> addRecord(ReceptionRecord record) async {
    final box = await _openBox();
    try {
      await box.put(record.id, record);
      await _cleanupOldRecords();
    } catch (e) {
      throw Exception('Failed to add reception record: $e');
    }
  }

  Future<void> updateRecord(ReceptionRecord record) async {
    final box = await _openBox();
    try {
      await box.put(record.id, record);
      await _cleanupOldRecords();
    } catch (e) {
      throw Exception('Failed to update reception record: $e');
    }
  }

  Future<void> deleteRecord(String id) async {
    final box = await _openBox();
    try {
      await box.delete(id);
    } catch (e) {
      throw Exception('Failed to delete reception record: $e');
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