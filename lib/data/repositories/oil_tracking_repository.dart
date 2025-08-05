import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:food_hygiene_app/data/models/oil_model.dart';
import 'package:food_hygiene_app/data/repositories/auth_repository.dart';

class OilRepository {
  final AuthRepository _authRepo;
  static const String _boxName = 'oil_records';
  static const int _maxRetentionDays = 180;

  OilRepository(this._authRepo);

  String _getUserBoxName() {
    return '${_authRepo.getUserBoxPrefix()}$_boxName';
  }

  Future<Box<OilRecord>> _openBox() async {
    final boxName = _getUserBoxName();
    try {
      if (!Hive.isBoxOpen(boxName)) {
        return await Hive.openBox<OilRecord>(boxName);
      }
      return Hive.box<OilRecord>(boxName);
    } catch (e) {
      throw Exception('Failed to open oil records box: $e');
    }
  }

  Future<List<OilRecord>> getOilRecords({String? fryerName, DateTime? startDate}) async {
    final box = await _openBox();
    try {
      final cutoffDate = DateTime.now().subtract(const Duration(days: _maxRetentionDays));
      
      var records = box.values.where((record) => record.recordDate.isAfter(cutoffDate));
      
      if (fryerName != null) {
        records = records.where((record) => record.fryerName == fryerName);
      }
      
      if (startDate != null) {
        records = records.where((record) => record.recordDate.isAfter(startDate));
      }
      
      return records.toList()
        ..sort((a, b) => b.recordDate.compareTo(a.recordDate));
    } catch (e) {
      throw Exception('Failed to get oil records: $e');
    }
  }

  Future<List<String>> getFryerNames() async {
    final box = await _openBox();
    try {
      return box.values
          .map((record) => record.fryerName)
          .toSet()
          .toList()
        ..sort();
    } catch (e) {
      throw Exception('Failed to get fryer names: $e');
    }
  }

  Future<void> addOilRecord(OilRecord record) async {
    final box = await _openBox();
    try {
      await box.put(record.id, record);
      await _cleanupOldRecords();
    } catch (e) {
      throw Exception('Failed to add oil record: $e');
    }
  }

  Future<void> updateOilRecord(OilRecord record) async {
    final box = await _openBox();
    try {
      await box.put(record.id, record);
      await _cleanupOldRecords();
    } catch (e) {
      throw Exception('Failed to update oil record: $e');
    }
  }

  Future<void> deleteOilRecord(String id) async {
    final box = await _openBox();
    try {
      await box.delete(id);
    } catch (e) {
      throw Exception('Failed to delete oil record: $e');
    }
  }

  Future<void> incrementUsage(String fryerName) async {
    final box = await _openBox();
    try {
      final records = box.values
          .where((record) => record.fryerName == fryerName)
          .toList();
      
      if (records.isNotEmpty) {
        records.sort((a, b) => b.recordDate.compareTo(a.recordDate));
        final latestRecord = records.first;
        final updatedRecord = latestRecord.copyWith(
          usageCount: latestRecord.usageCount + 1,
        );
        await box.put(latestRecord.id, updatedRecord);
      }
    } catch (e) {
      throw Exception('Failed to increment usage: $e');
    }
  }

  Future<void> _cleanupOldRecords() async {
    final box = await _openBox();
    try {
      final cutoffDate = DateTime.now().subtract(const Duration(days: _maxRetentionDays));
      final oldRecords = box.values
          .where((record) => record.recordDate.isBefore(cutoffDate))
          .toList();
      
      for (final record in oldRecords) {
        await _deleteAssociatedFiles(record);
        await box.delete(record.id);
      }
    } catch (e) {
      throw Exception('Failed to cleanup old records: $e');
    }
  }

  Future<void> _deleteAssociatedFiles(OilRecord record) async {
    try {
      if (record.photoPath != null) {
        final photoFile = File(record.photoPath!);
        if (await photoFile.exists()) {
          await photoFile.delete();
        }
      }
      if (record.signaturePath != null) {
        final signatureFile = File(record.signaturePath!);
        if (await signatureFile.exists()) {
          await signatureFile.delete();
        }
      }
    } catch (e) {
      debugPrint('Error deleting associated files: $e');
    }
  }
}