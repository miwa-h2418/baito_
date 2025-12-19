import 'package:hive/hive.dart';

part 'shift_period.g.dart';

@HiveType(typeId: 2)
enum ShiftPeriod {
  @HiveField(0)
  morning, // 午前

  @HiveField(1)
  afternoon, // 午後

  @HiveField(2)
  allDay, // 通し
}

extension ShiftPeriodExtension on ShiftPeriod {
  String get displayName {
    switch (this) {
      case ShiftPeriod.morning:
        return '午前';
      case ShiftPeriod.afternoon:
        return '午後';
      case ShiftPeriod.allDay:
        return '通し';
    }
  }

  String get displayTime {
    switch (this) {
      case ShiftPeriod.morning:
        return '9:00-13:00';
      case ShiftPeriod.afternoon:
        return '13:00-18:00';
      case ShiftPeriod.allDay:
        return '9:00-18:00';
    }
  }
}
