import 'package:flutter/material.dart';
import 'package:food_hygiene_app/data/models/cooling_model.dart';
import 'package:food_hygiene_app/data/repositories/cooling_repository.dart';
import 'package:intl/intl.dart';

class CoolingViewModel extends ChangeNotifier {
  final CoolingRepository _repository;
  List<CoolingRecord> _records = [];
  List<CoolingRecord> _filteredRecords = [];
  List<String> _productNames = [];
  List<String> _coolingMethods = [];
  bool _isLoading = false;
  String _searchQuery = '';

  CoolingViewModel(this._repository);

  List<CoolingRecord> get records => _filteredRecords.isNotEmpty ? _filteredRecords : _records;
  List<String> get productNames => _productNames;
  List<String> get coolingMethods => _coolingMethods;
  bool get isLoading => _isLoading;

  Future<void> loadRecords({DateTime? startDate}) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _records = await _repository.getRecords(startDate: startDate);
      _productNames = await _repository.getProductNames();
      _coolingMethods = await _repository.getCoolingMethods();
      if (_searchQuery.isNotEmpty) {
        filterRecords(_searchQuery);
      }
    } catch (e) {
      debugPrint('Error loading cooling records: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterRecords(String query) {
    _searchQuery = query.toLowerCase();
    if (query.isEmpty) {
      _filteredRecords = [];
    } else {
      _filteredRecords = _records.where((record) {
        return record.productName.toLowerCase().contains(query) ||
               record.coolingMethod.toLowerCase().contains(query) ||
               (record.notes?.toLowerCase().contains(query) ?? false);
      }).toList();
    }
    notifyListeners();
  }

  Future<void> addRecord(CoolingRecord record) async {
    try {
      await _repository.addRecord(record);
      await loadRecords();
    } catch (e) {
      debugPrint('Error adding cooling record: $e');
      rethrow;
    }
  }

  Future<void> updateRecord(CoolingRecord record) async {
    try {
      await _repository.updateRecord(record);
      await loadRecords();
    } catch (e) {
      debugPrint('Error updating cooling record: $e');
      rethrow;
    }
  }

  Future<void> deleteRecord(String id) async {
    try {
      await _repository.deleteRecord(id);
      await loadRecords();
    } catch (e) {
      debugPrint('Error deleting cooling record: $e');
      rethrow;
    }
  }

  String recordsToCsv() {
    final headers = ['Date', 'Product', 'Method', 'Initial Temp', 'Final Temp', 'Duration', 'Compliant', 'Notes'];
    final rows = _records.map((record) => [
      DateFormat('dd/MM/yyyy').format(record.recordDate),
      record.productName,
      record.coolingMethod,
      record.initialTemperature.toString(),
      record.finalTemperature.toString(),
      '${record.coolingDuration.inHours}h ${record.coolingDuration.inMinutes.remainder(60)}m',
      record.isCompliant ? 'Yes' : 'No',
      record.notes ?? ''
    ]).toList();

    final csv = StringBuffer();
    csv.writeln(headers.join(','));
    for (final row in rows) {
      csv.writeln(row.map((cell) => '"${cell.toString().replaceAll('"', '""')}"').join(','));
    }
    return csv.toString();
  }
}