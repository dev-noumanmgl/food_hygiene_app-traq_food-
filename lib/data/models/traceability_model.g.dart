// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'traceability_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TraceabilityRecordAdapter extends TypeAdapter<TraceabilityRecord> {
  @override
  final int typeId = 5;

  @override
  TraceabilityRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TraceabilityRecord(
      id: fields[0] as String,
      recordDate: fields[1] as DateTime,
      productName: fields[2] as String,
      batchNumber: fields[3] as String,
      supplier: fields[4] as String,
      expiryDate: fields[5] as DateTime?,
      storageLocation: fields[6] as String,
      recordedBy: fields[7] as String,
      notes: fields[8] as String?,
      photoPath: fields[9] as String?,
      signaturePath: fields[10] as String?,
      quantity: fields[11] as String?,
      receivedDate: fields[12] as DateTime?,
      allergenInfo: fields[13] as String?,
      destination: fields[14] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TraceabilityRecord obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.recordDate)
      ..writeByte(2)
      ..write(obj.productName)
      ..writeByte(3)
      ..write(obj.batchNumber)
      ..writeByte(4)
      ..write(obj.supplier)
      ..writeByte(5)
      ..write(obj.expiryDate)
      ..writeByte(6)
      ..write(obj.storageLocation)
      ..writeByte(7)
      ..write(obj.recordedBy)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.photoPath)
      ..writeByte(10)
      ..write(obj.signaturePath)
      ..writeByte(11)
      ..write(obj.quantity)
      ..writeByte(12)
      ..write(obj.receivedDate)
      ..writeByte(13)
      ..write(obj.allergenInfo)
      ..writeByte(14)
      ..write(obj.destination);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TraceabilityRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
