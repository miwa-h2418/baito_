import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/settings_model.dart';
import '../services/database_service.dart';

// 設定のプロバイダー
final settingsProvider = StateNotifierProvider<SettingsNotifier, Settings>((
  ref,
) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<Settings> {
  SettingsNotifier() : super(Settings()) {
    _loadSettings();
  }

  // 設定を読み込む
  void _loadSettings() {
    state = DatabaseService.getSettings();
  }

  // デフォルト時給を更新
  Future<void> updateDefaultHourlyWage(int wage) async {
    final newSettings = state.copyWith(defaultHourlyWage: wage);
    await DatabaseService.saveSettings(newSettings);
    state = newSettings;
  }

  // ダークモードを切り替え
  Future<void> toggleDarkMode() async {
    final newSettings = state.copyWith(isDarkMode: !state.isDarkMode);
    await DatabaseService.saveSettings(newSettings);
    state = newSettings;
  }
}
