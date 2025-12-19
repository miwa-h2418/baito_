import 'package:hive_flutter/hive_flutter.dart';
import '../models/shift_model.dart';
import '../models/settings_model.dart';
import '../models/shift_requirement.dart';
import '../models/shift_period.dart';

class DatabaseService {
  static const String shiftsBoxName = 'shifts';
  static const String settingsBoxName = 'settings';
  static const String requirementsBoxName = 'shift_requirements';

  // Hiveの初期化
  static Future<void> initialize() async {
    await Hive.initFlutter();

    // アダプターの登録（既に登録されている場合はスキップ）
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ShiftAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(SettingsAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ShiftPeriodAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(ShiftRequirementAdapter());
    }

    // ボックスを開く（既に開いている場合はスキップ）
    try {
      if (!Hive.isBoxOpen(shiftsBoxName)) {
        await Hive.openBox<Shift>(shiftsBoxName);
      }
      if (!Hive.isBoxOpen(settingsBoxName)) {
        await Hive.openBox<Settings>(settingsBoxName);
      }
      if (!Hive.isBoxOpen(requirementsBoxName)) {
        await Hive.openBox<ShiftRequirement>(requirementsBoxName);
      }
    } catch (e) {
      // エラーが発生した場合、既存のボックスを閉じて再試行
      await Hive.close();
      await Hive.openBox<Shift>(shiftsBoxName);
      await Hive.openBox<Settings>(settingsBoxName);
      await Hive.openBox<ShiftRequirement>(requirementsBoxName);
    }
  }

  // シフトボックスを取得
  static Box<Shift> getShiftsBox() {
    return Hive.box<Shift>(shiftsBoxName);
  }

  // 設定ボックスを取得
  static Box<Settings> getSettingsBox() {
    return Hive.box<Settings>(settingsBoxName);
  }

  // すべてのシフトを取得
  static List<Shift> getAllShifts() {
    final box = getShiftsBox();
    return box.values.toList();
  }

  // シフトを追加
  static Future<void> addShift(Shift shift) async {
    final box = getShiftsBox();
    await box.put(shift.id, shift);
  }

  // シフトを更新
  static Future<void> updateShift(Shift shift) async {
    final box = getShiftsBox();
    await box.put(shift.id, shift);
  }

  // シフトを削除
  static Future<void> deleteShift(String id) async {
    final box = getShiftsBox();
    await box.delete(id);
  }

  // 設定を取得
  static Settings getSettings() {
    final box = getSettingsBox();
    if (box.isEmpty) {
      final defaultSettings = Settings();
      box.put('settings', defaultSettings);
      return defaultSettings;
    }
    return box.get('settings')!;
  }

  // 設定を保存
  static Future<void> saveSettings(Settings settings) async {
    final box = getSettingsBox();
    await box.put('settings', settings);
  }

  // 日付範囲でシフトを取得
  static List<Shift> getShiftsByDateRange(DateTime start, DateTime end) {
    final allShifts = getAllShifts();
    return allShifts.where((shift) {
      return shift.date.isAfter(start.subtract(const Duration(days: 1))) &&
          shift.date.isBefore(end.add(const Duration(days: 1)));
    }).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  // 特定の日のシフトを取得
  static List<Shift> getShiftsByDate(DateTime date) {
    final allShifts = getAllShifts();
    return allShifts.where((shift) {
      return shift.date.year == date.year &&
          shift.date.month == date.month &&
          shift.date.day == date.day;
    }).toList();
  }
}
