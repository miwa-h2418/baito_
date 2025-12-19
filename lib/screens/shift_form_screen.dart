import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/shift_model.dart';
import '../models/shift_period.dart';
import '../providers/shift_provider.dart';
import '../providers/settings_provider.dart';

class ShiftFormScreen extends ConsumerStatefulWidget {
  final Shift? shift;
  final DateTime? initialDate;

  const ShiftFormScreen({super.key, this.shift, this.initialDate});

  @override
  ConsumerState<ShiftFormScreen> createState() => _ShiftFormScreenState();
}

class _ShiftFormScreenState extends ConsumerState<ShiftFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _selectedDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late TextEditingController _hourlyWageController;
  late TextEditingController _breakMinutesController;
  late TextEditingController _memoController;
  late TextEditingController _staffNameController;
  late ShiftPeriod _selectedPeriod;

  @override
  void initState() {
    super.initState();

    if (widget.shift != null) {
      // 編集モード
      _selectedDate = widget.shift!.date;
      _startTime = TimeOfDay.fromDateTime(widget.shift!.startTime);
      _endTime = TimeOfDay.fromDateTime(widget.shift!.endTime);
      _hourlyWageController = TextEditingController(
        text: widget.shift!.hourlyWage.toString(),
      );
      _breakMinutesController = TextEditingController(
        text: widget.shift!.breakMinutes.toString(),
      );
      _memoController = TextEditingController(text: widget.shift!.memo);
      _staffNameController = TextEditingController(
        text: widget.shift!.staffName,
      );
      _selectedPeriod = widget.shift!.period;
    } else {
      // 新規作成モード
      _selectedDate = widget.initialDate ?? DateTime.now();
      _startTime = const TimeOfDay(hour: 9, minute: 0);
      _endTime = const TimeOfDay(hour: 17, minute: 0);
      final defaultWage = ref.read(settingsProvider).defaultHourlyWage;
      _hourlyWageController = TextEditingController(
        text: defaultWage.toString(),
      );
      _breakMinutesController = TextEditingController(text: '60');
      _memoController = TextEditingController();
      _staffNameController = TextEditingController();
      _selectedPeriod = ShiftPeriod.allDay;
    }
  }

  @override
  void dispose() {
    _hourlyWageController.dispose();
    _breakMinutesController.dispose();
    _memoController.dispose();
    _staffNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.shift != null ? 'シフト編集' : 'シフト追加'),
        actions: [TextButton(onPressed: _saveShift, child: const Text('保存'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 日付選択
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('日付'),
                subtitle: Text(
                  DateFormat('yyyy年M月d日(E)', 'ja_JP').format(_selectedDate),
                ),
                onTap: _selectDate,
              ),
            ),
            const SizedBox(height: 16),

            // スタッフ名
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextFormField(
                  controller: _staffNameController,
                  decoration: const InputDecoration(
                    labelText: 'スタッフ名',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                    hintText: '例: 田中太郎',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'スタッフ名を入力してください';
                    }
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // シフト区分選択
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'シフト区分',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...ShiftPeriod.values.map((period) {
                      return RadioListTile<ShiftPeriod>(
                        title: Text(period.displayName),
                        subtitle: Text(period.displayTime),
                        value: period,
                        groupValue: _selectedPeriod,
                        onChanged: (value) {
                          setState(() {
                            _selectedPeriod = value!;
                          });
                        },
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 時刻選択
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.access_time),
                      title: const Text('開始時刻'),
                      subtitle: Text(_startTime.format(context)),
                      onTap: () => _selectTime(true),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.access_time),
                      title: const Text('終了時刻'),
                      subtitle: Text(_endTime.format(context)),
                      onTap: () => _selectTime(false),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 時給
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextFormField(
                  controller: _hourlyWageController,
                  decoration: const InputDecoration(
                    labelText: '時給',
                    prefixText: '¥',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '時給を入力してください';
                    }
                    if (int.tryParse(value) == null) {
                      return '数値を入力してください';
                    }
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 休憩時間
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextFormField(
                  controller: _breakMinutesController,
                  decoration: const InputDecoration(
                    labelText: '休憩時間',
                    suffixText: '分',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '休憩時間を入力してください';
                    }
                    if (int.tryParse(value) == null) {
                      return '数値を入力してください';
                    }
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // メモ
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextFormField(
                  controller: _memoController,
                  decoration: const InputDecoration(
                    labelText: 'メモ',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(bool isStartTime) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _saveShift() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final startDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _startTime.hour,
      _startTime.minute,
    );

    final endDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _endTime.hour,
      _endTime.minute,
    );

    final shift = Shift(
      id: widget.shift?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      date: _selectedDate,
      startTime: startDateTime,
      endTime: endDateTime,
      hourlyWage: int.parse(_hourlyWageController.text),
      breakMinutes: int.parse(_breakMinutesController.text),
      memo: _memoController.text,
      staffName: _staffNameController.text,
      period: _selectedPeriod,
    );

    if (widget.shift != null) {
      ref.read(shiftsProvider.notifier).updateShift(shift);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('シフトを更新しました')));
    } else {
      ref.read(shiftsProvider.notifier).addShift(shift);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('シフトを追加しました')));
    }

    Navigator.pop(context);
  }
}
