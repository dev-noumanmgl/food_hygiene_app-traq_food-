// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'temperature_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TemperatureRecordAdapter extends TypeAdapter<TemperatureRecord> {
  @override
  final int typeId = 1;

  @override
  TemperatureRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TemperatureRecord(
      deviceName: fields[0] as String,
      temperature: fields[1] as double,
      timestamp: fields[2] as DateTime,
      recordedBy: fields[3] as String,
      deviceType: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, TemperatureRecord obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.deviceName)
      ..writeByte(1)
      ..write(obj.temperature)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.recordedBy)
      ..writeByte(4)
      ..write(obj.deviceType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TemperatureRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
