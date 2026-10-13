// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'oil_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OilRecordAdapter extends TypeAdapter<OilRecord> {
  @override
  final int typeId = 2;

  @override
  OilRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OilRecord(
      id: fields[0] as String,
      fryerName: fields[1] as String,
      recordDate: fields[2] as DateTime,
      usageCount: fields[3] as int,
      maxUsage: fields[4] as int,
      notes: fields[5] as String,
      recordedBy: fields[6] as String,
      photoPath: fields[7] as String?,
      signaturePath: fields[8] as String?,
      controlType: fields[9] as String,
      polarity: fields[10] as double?,
      oilBrand: fields[11] as String?,
      kitchenArea: fields[12] as String?,
      filterStatus: fields[13] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, OilRecord obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fryerName)
      ..writeByte(2)
      ..write(obj.recordDate)
      ..writeByte(3)
      ..write(obj.usageCount)
      ..writeByte(4)
      ..write(obj.maxUsage)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.recordedBy)
      ..writeByte(7)
      ..write(obj.photoPath)
      ..writeByte(8)
      ..write(obj.signaturePath)
      ..writeByte(9)
      ..write(obj.controlType)
      ..writeByte(10)
      ..write(obj.polarity)
      ..writeByte(11)
      ..write(obj.oilBrand)
      ..writeByte(12)
      ..write(obj.kitchenArea)
      ..writeByte(13)
      ..write(obj.filterStatus);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OilRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
