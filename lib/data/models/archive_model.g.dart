// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'archive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ArchiveRecordAdapter extends TypeAdapter<ArchiveRecord> {
  @override
  final int typeId = 8;

  @override
  ArchiveRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ArchiveRecord(
      id: fields[0] as String,
      type: fields[1] as ArchiveRecordType,
      recordDate: fields[2] as DateTime,
      title: fields[3] as String,
      details: fields[4] as String,
      isCompliant: fields[5] as bool,
      photoPath: fields[6] as String?,
      signaturePath: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ArchiveRecord obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.recordDate)
      ..writeByte(3)
      ..write(obj.title)
      ..writeByte(4)
      ..write(obj.details)
      ..writeByte(5)
      ..write(obj.isCompliant)
      ..writeByte(6)
      ..write(obj.photoPath)
      ..writeByte(7)
      ..write(obj.signaturePath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ArchiveRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ArchiveRecordTypeAdapter extends TypeAdapter<ArchiveRecordType> {
  @override
  final int typeId = 7;

  @override
  ArchiveRecordType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ArchiveRecordType.temperature;
      case 1:
        return ArchiveRecordType.oil;
      case 2:
        return ArchiveRecordType.reception;
      case 3:
        return ArchiveRecordType.traceability;
      case 4:
        return ArchiveRecordType.cooling;
      default:
        return ArchiveRecordType.temperature;
    }
  }

  @override
  void write(BinaryWriter writer, ArchiveRecordType obj) {
    switch (obj) {
      case ArchiveRecordType.temperature:
        writer.writeByte(0);
        break;
      case ArchiveRecordType.oil:
        writer.writeByte(1);
        break;
      case ArchiveRecordType.reception:
        writer.writeByte(2);
        break;
      case ArchiveRecordType.traceability:
        writer.writeByte(3);
        break;
      case ArchiveRecordType.cooling:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ArchiveRecordTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
