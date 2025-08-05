import 'package:flutter/material.dart';
import 'package:food_hygiene_app/data/models/oil_model.dart';
import 'package:food_hygiene_app/data/repositories/oil_tracking_repository.dart';

class OilViewModel extends ChangeNotifier {
  final OilRepository _repository;
  List<OilRecord> _oilRecords = [];
  List<String> _fryerNames = [];
  bool _isLoading = false;
  String? _currentError;

  OilViewModel(this._repository);

  List<OilRecord> get oilRecords => _oilRecords;
  List<String> get fryerNames => _fryerNames;
  bool get isLoading => _isLoading;
  String? get currentError => _currentError;

  Future<void> loadOilRecords({String? fryerName}) async {
    _setLoading(true);
    _currentError = null;
    
    try {
      _oilRecords = await _repository.getOilRecords(fryerName: fryerName);
      _fryerNames = await _repository.getFryerNames();
      notifyListeners();
    } catch (e) {
      _currentError = 'Failed to load oil records: ${e.toString()}';
      debugPrint(_currentError);
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addOilRecord(OilRecord record) async {
    _setLoading(true);
    _currentError = null;
    
    try {
      await _repository.addOilRecord(record);
      await loadOilRecords(fryerName: record.fryerName);
    } catch (e) {
      _currentError = 'Failed to add oil record: ${e.toString()}';
      debugPrint(_currentError);
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateOilRecord(OilRecord record) async {
    _setLoading(true);
    _currentError = null;
    
    try {
      await _repository.updateOilRecord(record);
      await loadOilRecords(fryerName: record.fryerName);
    } catch (e) {
      _currentError = 'Failed to update oil record: ${e.toString()}';
      debugPrint(_currentError);
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteOilRecord(String id, String fryerName) async {
    _setLoading(true);
    _currentError = null;
    
    try {
      await _repository.deleteOilRecord(id);
      await loadOilRecords(fryerName: fryerName);
    } catch (e) {
      _currentError = 'Failed to delete oil record: ${e.toString()}';
      debugPrint(_currentError);
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> incrementUsage(String fryerName) async {
    _setLoading(true);
    _currentError = null;
    
    try {
      await _repository.incrementUsage(fryerName);
      await loadOilRecords(fryerName: fryerName);
    } catch (e) {
      _currentError = 'Failed to increment usage: ${e.toString()}';
      debugPrint(_currentError);
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _currentError = null;
    notifyListeners();
  }
}