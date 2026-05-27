import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/weight_entry_model.dart';

class WeightStatsScreen extends StatefulWidget {
  const WeightStatsScreen({super.key});

  @override
  State<WeightStatsScreen> createState() => _WeightStatsScreenState();
}

class _WeightStatsScreenState extends State<WeightStatsScreen> {
  // Temporary Data
  final List<WeightEntryModel> entries = [
    _temporaryEntry(daysAgo: 4, weight: 78.5, heightMeters: 1.75),
    _temporaryEntry(daysAgo: 3, weight: 78.1, heightMeters: 1.75),
    _temporaryEntry(daysAgo: 2, weight: 77.6, heightMeters: 1.75),
    _temporaryEntry(daysAgo: 1, weight: 77.2, heightMeters: 1.75),
    _temporaryEntry(daysAgo: 0, weight: 76.8, heightMeters: 1.75),
  ];
  int? touchedIndex;

  static WeightEntryModel _temporaryEntry({
    required int daysAgo,
    required double weight,
    required double heightMeters,
  }) {
    return WeightEntryModel(
      id: 'temporary-$daysAgo',
      date: DateTime.now().subtract(Duration(days: daysAgo)),
      weight: weight,
      heightCentimeters: heightMeters * 100,
      bmi: weight / (heightMeters * heightMeters),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Current selected entry (defaults to the latest)
    final activeEntry = touchedIndex != null
        ? entries[touchedIndex!]
        : entries.last;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weight & BMI Tracker'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. BMI Display Section
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Weight', style: TextStyle(fontSize: 16)),
                        const SizedBox(height: 5),
                        Text(
                          '${activeEntry.weight.toStringAsFixed(1)} kg',
                          style: const TextStyle(fontSize: 22),
                        ),
                      ],
                    ),
                    Container(
                      height: 50,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),
                    Column(
                      children: [
                        const Text('BMI', style: TextStyle(fontSize: 16)),
                        const SizedBox(height: 5),
                        Text(
                          activeEntry.bmi.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: _getBmiColor(activeEntry.bmi),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            // 2. Statistics Graph Section
            const Text(
              'Weight Progress (kg)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: Card(
                child: LineChart(
                  LineChartData(
                    lineTouchData: LineTouchData(
                      handleBuiltInTouches: true,
                      touchCallback:
                          (
                            FlTouchEvent event,
                            LineTouchResponse? touchResponse,
                          ) {
                            if (touchResponse != null &&
                                touchResponse.lineBarSpots != null) {
                              setState(() {
                                touchedIndex =
                                    touchResponse.lineBarSpots!.first.spotIndex;
                              });
                            }
                          },
                    ),
                    gridData: FlGridData(show: true, drawVerticalLine: false),
                    titlesData: FlTitlesData(
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < entries.length) {
                              final date = entries[index].date;
                              return Text(
                                '${date.month}/${date.day}',
                                style: const TextStyle(fontSize: 12),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: entries.asMap().entries.map((entry) {
                          return FlSpot(
                            entry.key.toDouble(),
                            entry.value.weight,
                          );
                        }).toList(),
                        isCurved: true,
                        color: Colors.blue,
                        barWidth: 4,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Colors.blue.withValues(alpha: 0.2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getBmiColor(double bmi) {
    if (bmi < 18.5) return Colors.orange;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.amber;
    return Colors.red;
  }
}
