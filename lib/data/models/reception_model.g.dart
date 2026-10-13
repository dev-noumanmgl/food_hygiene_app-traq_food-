// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reception_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReceptionRecordAdapter extends TypeAdapter<ReceptionRecord> {
  @override
  final int typeId = 3;

  @override
  ReceptionRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReceptionRecord(
      id: fields[0] as String,
      recordDate: fields[1] as DateTime,
      supplierName: fields[2] as String,
      productName: fields[3] as String,
      isCompliant: fields[4] as bool,
      notes: fields[5] as String?,
      recordedBy: fields[6] as String,
      deliveryNotePath: fields[7] as String?,
      signaturePath: fields[8] as String?,
      productTemperature: fields[9] as double?,
      batchNumber: fields[10] as String?,
      quantity: fields[11] as String?,
      expiryDate: fields[12] as DateTime?,
      vehicleTemperature: fields[13] as double?,
      packagingCondition: fields[14] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ReceptionRecord obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.recordDate)
      ..writeByte(2)
      ..write(obj.supplierName)
      ..writeByte(3)
      ..write(obj.productName)
      ..writeByte(4)
      ..write(obj.isCompliant)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.recordedBy)
      ..writeByte(7)
      ..write(obj.deliveryNotePath)
      ..writeByte(8)
      ..write(obj.signaturePath)
      ..writeByte(9)
      ..write(obj.productTemperature)
      ..writeByte(10)
      ..write(obj.batchNumber)
      ..writeByte(11)
      ..write(obj.quantity)
      ..writeByte(12)
      ..write(obj.expiryDate)
      ..writeByte(13)
      ..write(obj.vehicleTemperature)
      ..writeByte(14)
      ..write(obj.packagingCondition);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceptionRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
