import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/shift_model.dart';
import '../services/database_service.dart';

// シフトリストのプロバイダー
final shiftsProvider = StateNotifierProvider<ShiftsNotifier, List<Shift>>((
  ref,
) {
  return ShiftsNotifier();
});

class ShiftsNotifier extends StateNotifier<List<Shift>> {
  ShiftsNotifier() : super([]) {
    _loadShifts();
  }

  // シフトを読み込む
  void _loadShifts() {
    state = DatabaseService.getAllShifts();
  }

  // シフトを追加
  Future<void> addShift(Shift shift) async {
    await DatabaseService.addShift(shift);
    _loadShifts();
  }

  // シフトを更新
  Future<void> updateShift(Shift shift) async {
    await DatabaseService.updateShift(shift);
    _loadShifts();
  }

  // シフトを削除
  Future<void> deleteShift(String id) async {
    await DatabaseService.deleteShift(id);
    _loadShifts();
  }

  // 日付範囲でシフトを取得
  List<Shift> getShiftsByDateRange(DateTime start, DateTime end) {
    return DatabaseService.getShiftsByDateRange(start, end);
  }

  // 特定の日のシフトを取得
  List<Shift> getShiftsByDate(DateTime date) {
    return DatabaseService.getShiftsByDate(date);
  }

  // 月間統計を計算
  MonthlyStats getMonthlyStats(int year, int month) {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    final shifts = getShiftsByDateRange(firstDay, lastDay);

    int totalMinutes = 0;
    int totalEarnings = 0;

    for (var shift in shifts) {
      totalMinutes += shift.workMinutes;
      totalEarnings += shift.earnings;
    }

    return MonthlyStats(
      totalHours: totalMinutes / 60.0,
      totalEarnings: totalEarnings,
      shiftCount: shifts.length,
    );
  }

  // 週間統計を計算
  WeeklyStats getWeeklyStats(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    final shifts = getShiftsByDateRange(weekStart, weekEnd);

    int totalMinutes = 0;
    int totalEarnings = 0;

    for (var shift in shifts) {
      totalMinutes += shift.workMinutes;
      totalEarnings += shift.earnings;
    }

    return WeeklyStats(
      totalHours: totalMinutes / 60.0,
      totalEarnings: totalEarnings,
      shiftCount: shifts.length,
    );
  }
}

// 月間統計クラス
class MonthlyStats {
  final double totalHours;
  final int totalEarnings;
  final int shiftCount;

  MonthlyStats({
    required this.totalHours,
    required this.totalEarnings,
    required this.shiftCount,
  });
}

// 週間統計クラス
class WeeklyStats {
  final double totalHours;
  final int totalEarnings;
  final int shiftCount;

  WeeklyStats({
    required this.totalHours,
    required this.totalEarnings,
    required this.shiftCount,
  });
}
