import 'package:flutter/material.dart';
import 'package:food_hygiene_app/data/models/traceability_model.dart';
import 'package:food_hygiene_app/data/repositories/traceability_repository.dart';
import 'package:intl/intl.dart';

class TraceabilityViewModel extends ChangeNotifier {
  final TraceabilityRepository _repository;
  List<TraceabilityRecord> _records = [];
  List<TraceabilityRecord> _filteredRecords = [];
  List<String> _productNames = [];
  bool _isLoading = false;

  TraceabilityViewModel(this._repository);

  List<TraceabilityRecord> get records => _filteredRecords.isNotEmpty ? _filteredRecords : _records;
  List<String> get productNames => _productNames;
  bool get isLoading => _isLoading;

  Future<void> loadRecords({DateTime? startDate}) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _records = await _repository.getRecords(startDate: startDate);
      _productNames = await _repository.getProductNames();
      _filteredRecords = _records;
    } catch (e) {
      debugPrint('Error loading traceability records: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterRecords(String query) {
    if (query.isEmpty) {
      _filteredRecords = _records;
    } else {
      _filteredRecords = _records.where((record) {
        return record.productName.toLowerCase().contains(query.toLowerCase()) ||
            record.batchNumber.toLowerCase().contains(query.toLowerCase()) ||
            record.supplier.toLowerCase().contains(query.toLowerCase()) ||
            (record.notes?.toLowerCase().contains(query.toLowerCase()) ?? false);
      }).toList();
    }
    notifyListeners();
  }

  Future<void> addRecord(TraceabilityRecord record) async {
    try {
      await _repository.addRecord(record);
      await loadRecords();
    } catch (e) {
      debugPrint('Error adding traceability record: $e');
      rethrow;
    }
  }

  Future<void> updateRecord(TraceabilityRecord record) async {
    try {
      await _repository.updateRecord(record);
      await loadRecords();
    } catch (e) {
      debugPrint('Error updating traceability record: $e');
      rethrow;
    }
  }

  Future<void> deleteRecord(String id) async {
    try {
      await _repository.deleteRecord(id);
      await loadRecords();
    } catch (e) {
      debugPrint('Error deleting traceability record: $e');
      rethrow;
    }
  }

  String recordsToCsv() {
    final headers = ['Date', 'Product', 'Batch', 'Supplier', 'Expiry', 'Location', 'Notes'];
    final rows = _records.map((record) => [
      DateFormat('dd/MM/yyyy').format(record.recordDate),
      record.productName,
      record.batchNumber,
      record.supplier,
      record.expiryDate != null ? DateFormat('dd/MM/yyyy').format(record.expiryDate!) : 'N/A',
      record.storageLocation,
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