// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shift_period.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ShiftPeriodAdapter extends TypeAdapter<ShiftPeriod> {
  @override
  final int typeId = 2;

  @override
  ShiftPeriod read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ShiftPeriod.morning;
      case 1:
        return ShiftPeriod.afternoon;
      case 2:
        return ShiftPeriod.allDay;
      default:
        return ShiftPeriod.morning;
    }
  }

  @override
  void write(BinaryWriter writer, ShiftPeriod obj) {
    switch (obj) {
      case ShiftPeriod.morning:
        writer.writeByte(0);
        break;
      case ShiftPeriod.afternoon:
        writer.writeByte(1);
        break;
      case ShiftPeriod.allDay:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShiftPeriodAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
