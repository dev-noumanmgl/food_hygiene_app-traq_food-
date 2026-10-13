import 'package:flutter/material.dart';
import 'package:food_hygiene_app/data/models/temperature_model.dart';
import 'package:food_hygiene_app/data/repositories/temperature_repository.dart';

class TemperatureViewModel with ChangeNotifier {
  final TemperatureRepository _repository;

  TemperatureViewModel(this._repository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<Map<String, String>> getDevices() async => await _repository.getDevices();

  Future<List<TemperatureRecord>> getTodayRecords() async => await _repository.getTodayRecords();

  Future<List<TemperatureRecord>> getRecordsForDeviceAndDate(
    String deviceName,
    DateTime date,
  ) async {
    return await _repository.getRecordsForDeviceAndDate(deviceName, date);
  }

  Future<List<TemperatureRecord>> getRecordsForDevice(String? deviceName) async {
    if (deviceName == null) return [];
    final records = await _repository.getTodayRecords();
    return records.where((record) => record.deviceName == deviceName).toList();
  }

  Future<void> addTemperatureRecord({
    required String deviceName,
    required double temperature,
    required String recordedBy,
    required String deviceType,
    required DateTime customTimestamp,
    String? notes,
    String? location,
    String? correctiveAction,
    String? checkShift,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final record = TemperatureRecord(
        deviceName: deviceName,
        temperature: temperature,
        timestamp: customTimestamp,
        recordedBy: recordedBy,
        deviceType: deviceType,
        notes: notes,
        location: location,
        correctiveAction: correctiveAction,
        checkShift: checkShift,
      );

      await _repository.addRecord(record);
      _error = null;
    } catch (e) {
      _error = 'Failed to save temperature record: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateRecord(
    TemperatureRecord record, {
    required double newTemp,
    required DateTime newTimestamp,
    String? notes,
    String? location,
    String? correctiveAction,
    String? checkShift,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updatedRecord = record.copyWith(
        temperature: newTemp,
        timestamp: newTimestamp,
        notes: notes,
        location: location,
        correctiveAction: correctiveAction,
        checkShift: checkShift,
      );

      await _repository.updateRecord(updatedRecord);
      _error = null;
    } catch (e) {
      _error = 'Failed to update record: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addNewDevice(String name, String type) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.addDevice(name, type);
      _error = null;
    } catch (e) {
      _error = 'Failed to add device: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}