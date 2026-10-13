// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cooling_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CoolingRecordAdapter extends TypeAdapter<CoolingRecord> {
  @override
  final int typeId = 6;

  @override
  CoolingRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CoolingRecord(
      id: fields[0] as String,
      recordDate: fields[1] as DateTime,
      productName: fields[2] as String,
      initialTemperature: fields[3] as double,
      finalTemperature: fields[4] as double,
      startTime: fields[5] as DateTime,
      endTime: fields[6] as DateTime,
      coolingMethod: fields[7] as String,
      recordedBy: fields[8] as String,
      notes: fields[9] as String?,
      photoPath: fields[10] as String?,
      signaturePath: fields[11] as String?,
      ambientTemperature: fields[12] as double?,
      probeId: fields[13] as String?,
      correctiveAction: fields[14] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CoolingRecord obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.recordDate)
      ..writeByte(2)
      ..write(obj.productName)
      ..writeByte(3)
      ..write(obj.initialTemperature)
      ..writeByte(4)
      ..write(obj.finalTemperature)
      ..writeByte(5)
      ..write(obj.startTime)
      ..writeByte(6)
      ..write(obj.endTime)
      ..writeByte(7)
      ..write(obj.coolingMethod)
      ..writeByte(8)
      ..write(obj.recordedBy)
      ..writeByte(9)
      ..write(obj.notes)
      ..writeByte(10)
      ..write(obj.photoPath)
      ..writeByte(11)
      ..write(obj.signaturePath)
      ..writeByte(12)
      ..write(obj.ambientTemperature)
      ..writeByte(13)
      ..write(obj.probeId)
      ..writeByte(14)
      ..write(obj.correctiveAction);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoolingRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
