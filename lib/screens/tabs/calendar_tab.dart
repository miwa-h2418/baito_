import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../providers/shift_provider.dart';
import '../../models/shift_model.dart';
import '../shift_form_screen.dart';
import '../../widgets/shift_card.dart';

class CalendarTab extends ConsumerStatefulWidget {
  const CalendarTab({super.key});

  @override
  ConsumerState<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends ConsumerState<CalendarTab> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final shifts = ref.watch(shiftsProvider);
    final selectedDayShifts = _selectedDay != null
        ? shifts
              .where(
                (shift) =>
                    shift.date.year == _selectedDay!.year &&
                    shift.date.month == _selectedDay!.month &&
                    shift.date.day == _selectedDay!.day,
              )
              .toList()
        : <Shift>[];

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
          calendarStyle: CalendarStyle(
            markersMaxCount: 1,
            markerDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          eventLoader: (day) {
            return shifts
                .where(
                  (shift) =>
                      shift.date.year == day.year &&
                      shift.date.month == day.month &&
                      shift.date.day == day.day,
                )
                .toList();
          },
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
                    '日付を選択してください',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : selectedDayShifts.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'シフトがありません',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () => _addShift(context),
                          icon: const Icon(Icons.add),
                          label: const Text('シフトを追加'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: selectedDayShifts.length,
                  itemBuilder: (context, index) {
                    final shift = selectedDayShifts[index];
                    return ShiftCard(
                      shift: shift,
                      onTap: () => _editShift(context, shift),
                      onDelete: () => _deleteShift(shift),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _addShift(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ShiftFormScreen(initialDate: _selectedDay ?? DateTime.now()),
      ),
    );
  }

  void _editShift(BuildContext context, Shift shift) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ShiftFormScreen(shift: shift)),
    );
  }

  void _deleteShift(Shift shift) {
    ref.read(shiftsProvider.notifier).deleteShift(shift.id);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('シフトを削除しました')));
  }
}
