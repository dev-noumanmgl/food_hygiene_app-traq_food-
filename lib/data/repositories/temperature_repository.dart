import 'package:hive/hive.dart';
import 'package:food_hygiene_app/data/models/temperature_model.dart';
import 'package:food_hygiene_app/data/repositories/auth_repository.dart';

class TemperatureRepository {
  final AuthRepository _authRepo;
  static const String _recordsBoxName = 'temperature_records';
  static const String _devicesBoxName = 'temperature_devices';
  static const int _maxRetentionDays = 180;

  TemperatureRepository(this._authRepo);

  String _getUserRecordsBoxName() {
    return '${_authRepo.getUserBoxPrefix()}$_recordsBoxName';
  }

  String _getUserDevicesBoxName() {
    return '${_authRepo.getUserBoxPrefix()}$_devicesBoxName';
  }

  Future<Box<TemperatureRecord>> _openRecordsBox() async {
    final boxName = _getUserRecordsBoxName();
    try {
      if (!Hive.isBoxOpen(boxName)) {
        return await Hive.openBox<TemperatureRecord>(boxName);
      }
      return Hive.box<TemperatureRecord>(boxName);
    } catch (e) {
      throw Exception('Failed to open temperature records box: $e');
    }
  }

  Future<Box<String>> _openDevicesBox() async {
    final boxName = _getUserDevicesBoxName();
    try {
      if (!Hive.isBoxOpen(boxName)) {
        return await Hive.openBox<String>(boxName);
      }
      return Hive.box<String>(boxName);
    } catch (e) {
      throw Exception('Failed to open devices box: $e');
    }
  }

  Future<void> addRecord(TemperatureRecord record) async {
    final box = await _openRecordsBox();
    try {
      await box.add(record);
    } catch (e) {
      throw Exception('Failed to add temperature record: $e');
    }
  }

  Future<void> updateRecord(TemperatureRecord record) async {
    try {
      final box = await _openRecordsBox();
      final index = box.values.toList().indexWhere(
        (r) => r.timestamp == record.timestamp && r.deviceName == record.deviceName,
      );
      if (index != -1) {
        await box.putAt(index, record);
      }
    } catch (e) {
      throw Exception('Failed to update temperature record: $e');
    }
  }

  Future<List<TemperatureRecord>> getRecordsForDate(DateTime date) async {
    try {
      final box = await _openRecordsBox();
      final dateStart = DateTime(date.year, date.month, date.day);
      final dateEnd = dateStart.add(const Duration(days: 1));
      return box.values
          .where(
            (record) => record.timestamp.isAfter(dateStart) &&
                record.timestamp.isBefore(dateEnd),
          )
          .toList();
    } catch (e) {
      throw Exception('Failed to get records for date: $e');
    }
  }

  Future<List<TemperatureRecord>> getRecordsForDeviceAndDate(
    String deviceName,
    DateTime date,
  ) async {
    try {
      final box = await _openRecordsBox();
      final dateStart = DateTime(date.year, date.month, date.day);
      final dateEnd = dateStart.add(const Duration(days: 1));
      return box.values
          .where(
            (record) => record.deviceName == deviceName &&
                record.timestamp.isAfter(dateStart) &&
                record.timestamp.isBefore(dateEnd),
          )
          .toList();
    } catch (e) {
      throw Exception('Failed to get records for device and date: $e');
    }
  }

  Future<void> addDevice(String name, String type) async {
    try {
      final box = await _openDevicesBox();
      await box.put(name, type);
    } catch (e) {
      throw Exception('Failed to add device: $e');
    }
  }

  Future<List<TemperatureRecord>> getTodayRecords() async {
    try {
      final box = await _openRecordsBox();
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      return box.values
          .where((record) => record.timestamp.isAfter(todayStart))
          .toList();
    } catch (e) {
      throw Exception('Failed to get today records: $e');
    }
  }

  Future<Map<String, String>> getDevices() async {
    try {
      final box = await _openDevicesBox();
      return Map<String, String>.from(box.toMap());
    } catch (e) {
      throw Exception('Failed to get devices: $e');
    }
  }

  Future<void> _cleanupOldRecords() async {
  try {
    final box = await _openRecordsBox();
    final cutoffDate = DateTime.now().subtract(const Duration(days: _maxRetentionDays));
    
    // Get all keys and values together
    final oldRecords = box.toMap().entries.where(
      (entry) => entry.value.timestamp.isBefore(cutoffDate)
    ).toList();
    
    for (final entry in oldRecords) {
      await box.delete(entry.key);
    }
  } catch (e) {
    throw Exception('Failed to cleanup old records: $e');
  }
}
}