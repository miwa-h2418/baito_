// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shift_requirement.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ShiftRequirementAdapter extends TypeAdapter<ShiftRequirement> {
  @override
  final int typeId = 3;

  @override
  ShiftRequirement read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ShiftRequirement(
      date: fields[0] as DateTime,
      morningRequired: fields[1] as int,
      afternoonRequired: fields[2] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ShiftRequirement obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.morningRequired)
      ..writeByte(2)
      ..write(obj.afternoonRequired);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShiftRequirementAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
