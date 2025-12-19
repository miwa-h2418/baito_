import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../providers/shift_provider.dart';
import '../../models/shift_model.dart';
import '../../models/shift_period.dart';

class ShiftSubmissionTab extends ConsumerStatefulWidget {
  const ShiftSubmissionTab({super.key});

  @override
  ConsumerState<ShiftSubmissionTab> createState() => _ShiftSubmissionTabState();
}

class _ShiftSubmissionTabState extends ConsumerState<ShiftSubmissionTab> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final shifts = ref.watch(shiftsProvider);

    return Column(
      children: [
        TableCalendar(
          firstDay: DateTime(2020, 1, 1),
          lastDay: DateTime(2030, 12, 31),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          locale: 'ja_JP',
          calendarFormat: CalendarFormat.month,
          startingDayOfWeek: StartingDayOfWeek.monday,
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
          ),
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, day, events) {
              final dayShifts = shifts
                  .where(
                    (shift) =>
                        shift.date.year == day.year &&
                        shift.date.month == day.month &&
                        shift.date.day == day.day,
                  )
                  .toList();

              if (dayShifts.isEmpty) return null;

              // ユニークなスタッフ数を計算
              final uniqueStaff = dayShifts
                  .map((s) => s.staffName)
                  .where((name) => name.isNotEmpty)
                  .toSet();
              final totalCount = uniqueStaff.length;

              const required = 4;
              final isShort = totalCount < required;

              return Positioned(
                bottom: 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isShort ? Colors.red : Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$totalCount人',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          },
          onPageChanged: (focusedDay) {
            _focusedDay = focusedDay;
          },
        ),
        const Divider(height: 1),
        Expanded(
          child: _selectedDay == null
              ? Center(
                  child: Text(
                    '日付を選択してシフト状況を確認',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : _buildDayDetails(shifts),
        ),
      ],
    );
  }

  Widget _buildDayDetails(List<Shift> allShifts) {
    final dayShifts = allShifts
        .where(
          (shift) =>
              shift.date.year == _selectedDay!.year &&
              shift.date.month == _selectedDay!.month &&
              shift.date.day == _selectedDay!.day,
        )
        .toList();

    final morningShifts = dayShifts
        .where(
          (s) =>
              s.period == ShiftPeriod.morning || s.period == ShiftPeriod.allDay,
        )
        .toList();
    final afternoonShifts = dayShifts
        .where(
          (s) =>
              s.period == ShiftPeriod.afternoon ||
              s.period == ShiftPeriod.allDay,
        )
        .toList();

    // ユニークなスタッフ数
    final uniqueStaff = dayShifts
        .map((s) => s.staffName)
        .where((name) => name.isNotEmpty)
        .toSet();
    final totalCount = uniqueStaff.length;
    const required = 4;
    final isShort = totalCount < required;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 全体サマリー
        Card(
          color: isShort ? Colors.red.shade50 : Colors.green.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  isShort ? Icons.warning : Icons.check_circle,
                  color: isShort ? Colors.red : Colors.green,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '出勤予定',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '$totalCount人 / 必要$required人',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isShort ? Colors.red : Colors.green,
                            ),
                      ),
                      if (isShort)
                        Text(
                          'あと${required - totalCount}人必要です',
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildPeriodSection('午前シフト', morningShifts, Icons.wb_sunny),
        const SizedBox(height: 16),
        _buildPeriodSection('午後シフト', afternoonShifts, Icons.wb_twilight),
      ],
    );
  }

  Widget _buildPeriodSection(String title, List<Shift> shifts, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${shifts.length}人',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (shifts.isEmpty)
              const Text('シフト提出なし')
            else
              ...shifts.map(
                (shift) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.person,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(shift.staffName.isEmpty ? '未設定' : shift.staffName),
                      const Spacer(),
                      Text(
                        shift.period.displayName,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
