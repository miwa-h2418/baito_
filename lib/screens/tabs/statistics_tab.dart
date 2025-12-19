import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/shift_provider.dart';
import '../../widgets/statistics_card.dart';

class StatisticsTab extends ConsumerStatefulWidget {
  const StatisticsTab({super.key});

  @override
  ConsumerState<StatisticsTab> createState() => _StatisticsTabState();
}

class _StatisticsTabState extends ConsumerState<StatisticsTab> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final shiftsNotifier = ref.watch(shiftsProvider.notifier);
    final monthlyStats = shiftsNotifier.getMonthlyStats(
      _selectedMonth.year,
      _selectedMonth.month,
    );

    // 週間データを取得（過去4週間）
    final weeklyData = <FlSpot>[];
    for (int i = 3; i >= 0; i--) {
      final weekStart = _selectedMonth.subtract(Duration(days: i * 7));
      final stats = shiftsNotifier.getWeeklyStats(weekStart);
      weeklyData.add(FlSpot((3 - i).toDouble(), stats.totalHours));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 月選択
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() {
                      _selectedMonth = DateTime(
                        _selectedMonth.year,
                        _selectedMonth.month - 1,
                      );
                    });
                  },
                ),
                Text(
                  DateFormat('yyyy年M月', 'ja_JP').format(_selectedMonth),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() {
                      _selectedMonth = DateTime(
                        _selectedMonth.year,
                        _selectedMonth.month + 1,
                      );
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 月間統計
        Row(
          children: [
            Expanded(
              child: StatisticsCard(
                title: '勤務時間',
                value: '${monthlyStats.totalHours.toStringAsFixed(1)}時間',
                icon: Icons.access_time,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: StatisticsCard(
                title: '収入',
                value:
                    '¥${NumberFormat('#,###').format(monthlyStats.totalEarnings)}',
                icon: Icons.payments,
                color: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        StatisticsCard(
          title: 'シフト日数',
          value: '${monthlyStats.shiftCount}日',
          icon: Icons.event,
          color: Colors.orange,
        ),
        const SizedBox(height: 24),

        // グラフ
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '週間勤務時間の推移',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 200,
                  child: weeklyData.isEmpty
                      ? Center(
                          child: Text(
                            'データがありません',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        )
                      : LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: 10,
                            ),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 40,
                                  getTitlesWidget: (value, meta) {
                                    return Text(
                                      '${value.toInt()}h',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    );
                                  },
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    return Text(
                                      '第${value.toInt() + 1}週',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    );
                                  },
                                ),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: weeklyData,
                                isCurved: true,
                                color: Theme.of(context).colorScheme.primary,
                                barWidth: 3,
                                dotData: const FlDotData(show: true),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withOpacity(0.1),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
