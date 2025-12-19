import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/shift_provider.dart';
import '../../models/shift_model.dart';
import '../shift_form_screen.dart';
import '../../widgets/shift_card.dart';

class ShiftListTab extends ConsumerWidget {
  const ShiftListTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shifts = ref.watch(shiftsProvider);
    final sortedShifts = List<Shift>.from(shifts)
      ..sort((a, b) => b.date.compareTo(a.date));

    if (sortedShifts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_note,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'シフトがありません',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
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
      );
    }

    return Stack(
      children: [
        ListView.builder(
          padding: const EdgeInsets.all(16).copyWith(bottom: 88),
          itemCount: sortedShifts.length,
          itemBuilder: (context, index) {
            final shift = sortedShifts[index];
            return Dismissible(
              key: Key(shift.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.delete,
                  color: Theme.of(context).colorScheme.onError,
                ),
              ),
              onDismissed: (direction) {
                ref.read(shiftsProvider.notifier).deleteShift(shift.id);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('シフトを削除しました')));
              },
              child: ShiftCard(
                shift: shift,
                onTap: () => _editShift(context, shift),
              ),
            );
          },
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: () => _addShift(context),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  void _addShift(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ShiftFormScreen(initialDate: DateTime.now()),
      ),
    );
  }

  void _editShift(BuildContext context, Shift shift) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ShiftFormScreen(shift: shift)),
    );
  }
}
