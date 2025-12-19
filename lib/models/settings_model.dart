import 'package:hive/hive.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 1)
class Settings extends HiveObject {
  @HiveField(0)
  int defaultHourlyWage;

  @HiveField(1)
  bool isDarkMode;

  Settings({this.defaultHourlyWage = 1000, this.isDarkMode = false});

  Settings copyWith({int? defaultHourlyWage, bool? isDarkMode}) {
    return Settings(
      defaultHourlyWage: defaultHourlyWage ?? this.defaultHourlyWage,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}
