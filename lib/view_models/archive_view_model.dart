import 'package:flutter/material.dart';
import 'package:food_hygiene_app/data/models/archive_model.dart';
import 'package:food_hygiene_app/data/repositories/archive_repository.dart';

class ArchiveViewModel extends ChangeNotifier {
  final ArchiveRepository _repository;
  
  ArchiveViewModel(this._repository);
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;
  
  bool _hasMoreRecords = true;
  bool get hasMoreRecords => _hasMoreRecords;
  
  String? _error;
  String? get error => _error;
  
  List<ArchiveRecord> _records = [];
  List<ArchiveRecord> get records => _records;
  
  DateTime? _startDate;
  DateTime? _endDate;
  List<ArchiveRecordType> _selectedTypes = [];
  
  Future<void> loadRecords({
    DateTime? startDate,
    DateTime? endDate,
    List<ArchiveRecordType>? types,
    bool reset = true,
  }) async {
    if (reset) {
      _isLoading = true;
      _records = [];
      _hasMoreRecords = true;
    } else {
      _isLoadingMore = true;
    }
    
    _error = null;
    notifyListeners();
    
    try {
      _startDate = startDate;
      _endDate = endDate;
      _selectedTypes = types ?? [];
      
      final newRecords = await _repository.getAllRecords(
        startDate: startDate,
        endDate: endDate,
        types: types,
      );
      
      if (reset) {
        _records = newRecords;
      } else {
        _records.addAll(newRecords);
      }
      
      _hasMoreRecords = newRecords.length >= 20;
    } catch (e) {
      _error = 'Failed to load archive records: ${e.toString()}';
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }
  
  Future<void> loadMoreRecords() async {
    if (_isLoadingMore || !_hasMoreRecords) return;
    await loadRecords(
      startDate: _startDate,
      endDate: _endDate,
      types: _selectedTypes,
      reset: false,
    );
  }
  
  Future<void> refresh() async {
    await loadRecords(
      startDate: _startDate,
      endDate: _endDate,
      types: _selectedTypes,
    );
  }
}