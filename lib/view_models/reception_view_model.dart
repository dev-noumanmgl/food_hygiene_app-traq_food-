import 'package:flutter/material.dart';
import 'package:food_hygiene_app/data/models/reception_model.dart';
import 'package:food_hygiene_app/data/repositories/reception_repository.dart';
import 'package:intl/intl.dart';

class ReceptionViewModel extends ChangeNotifier {
  final ReceptionRepository _repository;
  List<ReceptionRecord> _receptionRecords = [];
  List<ReceptionRecord> _filteredRecords = [];
  List<String> _supplierNames = [];
  bool _isLoading = false;

  ReceptionViewModel(this._repository);

  List<ReceptionRecord> get receptionRecords => _filteredRecords.isNotEmpty ? _filteredRecords : _receptionRecords;
  List<String> get supplierNames => _supplierNames;
  bool get isLoading => _isLoading;

  Future<void> loadRecords({DateTime? startDate}) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _receptionRecords = await _repository.getRecords(startDate: startDate);
      _supplierNames = await _repository.getSupplierNames();
      _filteredRecords = _receptionRecords;
    } catch (e) {
      debugPrint('Error loading reception records: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterRecords(String query) {
    if (query.isEmpty) {
      _filteredRecords = _receptionRecords;
    } else {
      _filteredRecords = _receptionRecords.where((record) {
        return record.supplierName.toLowerCase().contains(query.toLowerCase()) ||
               record.productName.toLowerCase().contains(query.toLowerCase()) ||
               (record.notes?.toLowerCase().contains(query.toLowerCase()) ?? false);
      }).toList();
    }
    notifyListeners();
  }

  String recordsToCsv() {
    final headers = ['Date', 'Supplier', 'Product', 'Compliant', 'Notes'];
    final rows = _receptionRecords.map((record) => [
      DateFormat('dd/MM/yyyy').format(record.recordDate),
      record.supplierName,
      record.productName,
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

  Future<void> addRecord(ReceptionRecord record) async {
    try {
      await _repository.addRecord(record);
      await loadRecords();
    } catch (e) {
      debugPrint('Error adding reception record: $e');
      rethrow;
    }
  }

  Future<void> updateRecord(ReceptionRecord record) async {
    try {
      await _repository.updateRecord(record);
      await loadRecords();
    } catch (e) {
      debugPrint('Error updating reception record: $e');
      rethrow;
    }
  }

  Future<void> deleteRecord(String id) async {
    try {
      await _repository.deleteRecord(id);
      await loadRecords();
    } catch (e) {
      debugPrint('Error deleting reception record: $e');
      rethrow;
    }
  }
}