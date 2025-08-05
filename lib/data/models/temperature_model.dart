import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

part 'temperature_model.g.dart';

@HiveType(typeId: 1)
class TemperatureRecord {
  @HiveField(0)
  final String deviceName;

  @HiveField(1)
  final double temperature;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final String recordedBy;

  @HiveField(4)
  final String deviceType;

  TemperatureRecord({
    required this.deviceName,
    required this.temperature,
    required this.timestamp,
    required this.recordedBy,
    required this.deviceType,
  });

  bool get isCompliant {
    switch (deviceType.toLowerCase()) {
      case 'freezer':
        return temperature >= -25 && temperature <= -18;
      case 'fridge':
        return temperature >= 0 && temperature <= 4;
      case 'hot':
        return temperature >= 63;
      default:
        return true;
    }
  }

  String get formattedTemperature => '${temperature.toStringAsFixed(1)}°C';
  
  String get formattedTimestamp => DateFormat('dd/MM/yyyy - HH:mm').format(timestamp);

  TemperatureRecord copyWith({
    String? deviceName,
    double? temperature,
    DateTime? timestamp,
    String? recordedBy,
    String? deviceType,
  }) {
    return TemperatureRecord(
      deviceName: deviceName ?? this.deviceName,
      temperature: temperature ?? this.temperature,
      timestamp: timestamp ?? this.timestamp,
      recordedBy: recordedBy ?? this.recordedBy,
      deviceType: deviceType ?? this.deviceType,
    );
  }
}