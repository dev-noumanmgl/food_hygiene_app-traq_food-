import 'package:hive/hive.dart';

part 'cooling_model.g.dart';

@HiveType(typeId: 6)
class CoolingRecord {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final DateTime recordDate;
  
  @HiveField(2)
  final String productName;
  
  @HiveField(3)
  final double initialTemperature;
  
  @HiveField(4)
  final double finalTemperature;
  
  @HiveField(5)
  final DateTime startTime;
  
  @HiveField(6)
  final DateTime endTime;
  
  @HiveField(7)
  final String coolingMethod;
  
  @HiveField(8)
  final String recordedBy;
  
  @HiveField(9)
  final String? notes;
  
  @HiveField(10)
  final String? photoPath;
  
  @HiveField(11)
  final String? signaturePath;

  @HiveField(12)
  final double? ambientTemperature;

  @HiveField(13)
  final String? probeId;

  @HiveField(14)
  final String? correctiveAction;

  CoolingRecord({
    required this.id,
    required this.recordDate,
    required this.productName,
    required this.initialTemperature,
    required this.finalTemperature,
    required this.startTime,
    required this.endTime,
    required this.coolingMethod,
    required this.recordedBy,
    this.notes,
    this.photoPath,
    this.signaturePath,
    this.ambientTemperature,
    this.probeId,
    this.correctiveAction,
  });

  Duration get coolingDuration => endTime.difference(startTime);
  double get temperatureDrop => initialTemperature - finalTemperature;
  double get coolingRate => temperatureDrop / coolingDuration.inMinutes;

  bool get isCompliant {
    if (initialTemperature >= 60 && finalTemperature <= 20) {
      return coolingDuration.inHours <= 2;
    } else if (initialTemperature >= 20 && finalTemperature <= 4) {
      return coolingDuration.inHours <= 4;
    }
    return true;
  }

  CoolingRecord copyWith({
    DateTime? recordDate,
    String? productName,
    double? initialTemperature,
    double? finalTemperature,
    DateTime? startTime,
    DateTime? endTime,
    String? coolingMethod,
    String? recordedBy,
    String? notes,
    String? photoPath,
    String? signaturePath,
    double? ambientTemperature,
    String? probeId,
    String? correctiveAction,
  }) {
    return CoolingRecord(
      id: id,
      recordDate: recordDate ?? this.recordDate,
      productName: productName ?? this.productName,
      initialTemperature: initialTemperature ?? this.initialTemperature,
      finalTemperature: finalTemperature ?? this.finalTemperature,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      coolingMethod: coolingMethod ?? this.coolingMethod,
      recordedBy: recordedBy ?? this.recordedBy,
      notes: notes ?? this.notes,
      photoPath: photoPath ?? this.photoPath,
      signaturePath: signaturePath ?? this.signaturePath,
      ambientTemperature: ambientTemperature ?? this.ambientTemperature,
      probeId: probeId ?? this.probeId,
      correctiveAction: correctiveAction ?? this.correctiveAction,
    );
  }
}
