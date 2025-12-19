import 'package:hive/hive.dart';
import 'shift_period.dart';

part 'shift_model.g.dart';

@HiveType(typeId: 0)
class Shift extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  DateTime startTime;

  @HiveField(3)
  DateTime endTime;

  @HiveField(4)
  int hourlyWage;

  @HiveField(5)
  int breakMinutes;

  @HiveField(6)
  String memo;

  @HiveField(7)
  String staffName;

  @HiveField(8)
  ShiftPeriod period;

  Shift({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.hourlyWage,
    this.breakMinutes = 0,
    this.memo = '',
    this.staffName = '',
    this.period = ShiftPeriod.allDay,
  });

  // 勤務時間を分単位で計算
  int get workMinutes {
    final totalMinutes = endTime.difference(startTime).inMinutes;
    return totalMinutes - breakMinutes;
  }

  // 勤務時間を時間単位で計算
  double get workHours {
    return workMinutes / 60.0;
  }

  // 収入を計算
  int get earnings {
    return (workHours * hourlyWage).round();
  }

  // コピーメソッド
  Shift copyWith({
    String? id,
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    int? hourlyWage,
    int? breakMinutes,
    String? memo,
    String? staffName,
    ShiftPeriod? period,
  }) {
    return Shift(
      id: id ?? this.id,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      hourlyWage: hourlyWage ?? this.hourlyWage,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      memo: memo ?? this.memo,
      staffName: staffName ?? this.staffName,
      period: period ?? this.period,
    );
  }
}
