import 'package:hive/hive.dart';

part 'shift_requirement.g.dart';

@HiveType(typeId: 3)
class ShiftRequirement extends HiveObject {
  @HiveField(0)
  DateTime date;

  @HiveField(1)
  int morningRequired;

  @HiveField(2)
  int afternoonRequired;

  ShiftRequirement({
    required this.date,
    this.morningRequired = 4,
    this.afternoonRequired = 4,
  });

  ShiftRequirement copyWith({
    DateTime? date,
    int? morningRequired,
    int? afternoonRequired,
  }) {
    return ShiftRequirement(
      date: date ?? this.date,
      morningRequired: morningRequired ?? this.morningRequired,
      afternoonRequired: afternoonRequired ?? this.afternoonRequired,
    );
  }
}
