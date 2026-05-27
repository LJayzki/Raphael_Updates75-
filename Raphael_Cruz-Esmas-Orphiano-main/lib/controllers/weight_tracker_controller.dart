import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/weight_entry_model.dart';
import '../services/weight_tracker_service.dart';

class WeightTrackerController extends ChangeNotifier {
  WeightTrackerController({WeightTrackerService? weightTrackerService})
    : _weightTrackerService = weightTrackerService ?? WeightTrackerService();

  final WeightTrackerService _weightTrackerService;

  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();

  List<WeightEntryModel> entries = [];

  WeightEntryModel? get latestEntry {
    if (entries.isEmpty) return null;
    return entries.last;
  }

  String get bmiStatus {
    final bmi = latestEntry?.bmi;
    if (bmi == null) return '--';

    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  Future<void> saveEntry() async {
    final weightText = weightController.text.trim();
    final heightText = heightController.text.trim();

    if (!_hasValidMeasurementInput(weightText) ||
        !_hasValidMeasurementInput(heightText)) {
      return;
    }

    final weight = double.tryParse(weightText);
    final height = double.tryParse(heightText);

    if (weight == null || height == null || weight <= 0 || height <= 0) {
      return;
    }

    await _weightTrackerService.saveEntry(
      weight: weight,
      heightCentimeters: height,
    );
    await loadEntries();

    weightController.clear();
    notifyListeners();
  }

  Future<bool> updateLatestEntry({
    required String entryId,
    required String weightText,
    required String heightText,
  }) async {
    final trimmedWeight = weightText.trim();
    final trimmedHeight = heightText.trim();

    if (!_hasValidMeasurementInput(trimmedWeight) ||
        !_hasValidMeasurementInput(trimmedHeight)) {
      return false;
    }

    final weight = double.tryParse(trimmedWeight);
    final height = double.tryParse(trimmedHeight);

    if (weight == null || height == null || weight <= 0 || height <= 0) {
      return false;
    }

    final wasUpdated = await _weightTrackerService.updateLatestEntry(
      entryId: entryId,
      weight: weight,
      heightCentimeters: height,
    );

    if (!wasUpdated) return false;

    await loadEntries();
    heightController.text = height.toStringAsFixed(0);
    notifyListeners();
    return true;
  }

  bool _hasValidMeasurementInput(String value) {
    return RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(value);
  }

  Future<void> loadEntries() async {
    entries = await _weightTrackerService.loadEntries();
    notifyListeners();
  }

  Future<void> loadProfileHeight() async {
    if (heightController.text.trim().isNotEmpty) return;

    final height = await _weightTrackerService.loadProfileHeight();
    if (height == null || height <= 0) return;

    heightController.text = height.toStringAsFixed(0);
    notifyListeners();
  }

  List<WeightEntryModel> get chartEntries {
    if (entries.length <= 7) return entries;
    return entries.sublist(entries.length - 7);
  }

  List<FlSpot> get chartSpots {
    final visibleEntries = chartEntries;

    if (visibleEntries.length == 1) {
      return [
        FlSpot(0, visibleEntries.first.weight),
        FlSpot(1, visibleEntries.first.weight),
      ];
    }

    return [
      for (var i = 0; i < visibleEntries.length; i++)
        FlSpot(i.toDouble(), visibleEntries[i].weight),
    ];
  }

  List<String> get chartDates {
    return chartEntries
        .map((entry) => '${entry.date.month}/${entry.date.day}')
        .toList();
  }

  String get latestDate {
    final date = latestEntry?.date;
    if (date == null) return '--';

    return '${_monthName(date.month)} ${date.day}, ${date.year}';
  }

  String _monthName(int month) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month];
  }

  @override
  void dispose() {
    weightController.dispose();
    heightController.dispose();
    super.dispose();
  }
}
