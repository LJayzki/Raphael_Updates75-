import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/goal_model.dart';
import '../models/reminder_model.dart';
import '../models/user_model.dart';
import '../models/weight_entry_model.dart';
import '../services/auth_service.dart';
import '../services/daily_health_fact_service.dart';
import '../services/reminder_service.dart';
import '../services/smart_progress_highlight_service.dart';
import '../services/weight_tracker_service.dart';
import './profile_screen.dart';
import './recommendation_screen.dart';
import './weight_tracker_screen.dart';

class DashboardScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final ValueListenable<List<GoalModel>> goalsOverviewListenable;
  final VoidCallback? onOpenReminders;

  const DashboardScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.goalsOverviewListenable,
    this.onOpenReminders,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Color _accentColor = Color(0xFF35E8AE);
  static const LinearGradient _streakGradient = LinearGradient(
    colors: [Color(0xFFFFA726), Color(0xFFE53935)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  final AuthService _authService = AuthService();
  final DailyHealthFactService _dailyHealthFactService =
      DailyHealthFactService();
  final ReminderService _reminderService = ReminderService();
  final SmartProgressHighlightService _smartProgressHighlightService =
      SmartProgressHighlightService();
  final WeightTrackerService _weightTrackerService = WeightTrackerService();

  int _lastStreakCount = 0;
  late final Stream<UserModel?> _userProfileStream;
  late final Future<String> _dailyFactFuture;
  late final Future<String> _smartProgressHighlightFuture;
  late final Stream<List<ReminderModel>> _remindersOverviewStream;
  late final Stream<List<WeightEntryModel>> _weightEntriesOverviewStream;

  @override
  void initState() {
    super.initState();
    _userProfileStream = _authService.currentUserProfileStream();
    _dailyFactFuture = _dailyHealthFactService.loadTodayFact();
    _smartProgressHighlightFuture = _smartProgressHighlightService
        .loadHighlight();
    _remindersOverviewStream = _reminderService.watchReminders();
    _weightEntriesOverviewStream = _weightTrackerService.watchEntries();
  }

  Widget _buildSurfaceCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF050606) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? const Color(0xFF222323) : const Color(0xFFE1E7E5),
        ),
      ),
      child: child,
    );
  }

  Widget _buildQuickOverviewContent({required Color mutedColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _buildReminderOverviewBox(mutedColor)),
            const SizedBox(width: 12),
            Expanded(child: _buildActiveGoalsOverviewBox(mutedColor)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildWeightOverviewBox(mutedColor)),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickOverviewBox(
                title: 'Placeholder',
                subtitle: 'Coming soon',
                icon: Icons.dashboard_customize_rounded,
                mutedColor: mutedColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFunFactContent(Color mutedColor) {
    return FutureBuilder<String>(
        future: _dailyFactFuture,
        builder: (context, factSnapshot) {
          final fact = factSnapshot.data;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Text(
                  factSnapshot.connectionState == ConnectionState.waiting &&
                          fact == null
                      ? 'Preparing today\'s fun fact...'
                      : '"${fact ?? 'A short walk after meals can support digestion and help you feel more energized. 🚶'}"',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          );
        },
    );
  }

  Widget _buildSmartProgressHighlightCard(Color mutedColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _buildSurfaceCard(
      child: FutureBuilder<String>(
        future: _smartProgressHighlightFuture,
        builder: (context, snapshot) {
          final isLoading =
              snapshot.connectionState == ConnectionState.waiting &&
              snapshot.data == null;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: _accentColor),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Raphael\'s Insight 🧐',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: isLoading
                    ? Row(
                        key: const ValueKey('smart-progress-loading'),
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: _accentColor,
                              backgroundColor: isDark
                                  ? Colors.white12
                                  : const Color(0xFFE4EBE8),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Reading your progress...',
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Text(
                        snapshot.data ??
                            'You are building a steady rhythm. Log one more update this week so I can spot a clearer trend for you.',
                        key: const ValueKey('smart-progress-message'),
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
              ),
              const SizedBox(height: 14),
              Divider(
                height: 1,
                color: isDark ? Colors.white10 : const Color(0xFFE1E7E5),
              ),
              const SizedBox(height: 14),
              _buildFunFactContent(mutedColor),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickOverviewBox({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color mutedColor,
    String? value,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        height: 132,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF101211) : const Color(0xFFF6FAF8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? const Color(0xFF2B2D2C) : const Color(0xFFE1E7E5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: _accentColor, size: 20),
                const Spacer(),
                if (value != null)
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 34),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: mutedColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
/*
          for (final reminder in reminders) ...[
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '•',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${reminder.title} at ${_formatReminderTime(reminder)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (reminder != reminders.last) const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }

*/

  Widget _buildReminderOverviewBox(Color mutedColor) {
    return StreamBuilder<List<ReminderModel>>(
      stream: _remindersOverviewStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildReminderListBox(
            mutedColor: mutedColor,
            count: 0,
            lines: const ['Unavailable'],
          );
        }

        final activeReminders = (snapshot.data ?? const [])
            .where((reminder) => reminder.isActive)
            .toList();
        final closestReminders = _closestReminders(activeReminders);
        final isLoading =
            snapshot.connectionState == ConnectionState.waiting &&
            snapshot.data == null;

        return _buildReminderListBox(
          mutedColor: mutedColor,
          count: activeReminders.length,
          lines: isLoading
              ? const ['Loading...']
              : closestReminders.isEmpty
              ? const ['No active reminders']
              : closestReminders
                    .map(
                      (reminder) =>
                          '${reminder.title} at ${_formatReminderTime(reminder)}',
                    )
                    .toList(),
        );
      },
    );
  }

  Widget _buildReminderListBox({
    required Color mutedColor,
    required int count,
    required List<String> lines,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 132,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101211) : const Color(0xFFF6FAF8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? const Color(0xFF2B2D2C) : const Color(0xFFE1E7E5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.notifications_active_rounded,
                color: _accentColor,
                size: 20,
              ),
              const Spacer(),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Reminders',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          for (final line in lines.take(3))
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                '• $line',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  height: 1.18,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveGoalsOverviewBox(Color mutedColor) {
    return ValueListenableBuilder<List<GoalModel>>(
      valueListenable: widget.goalsOverviewListenable,
      builder: (context, goals, child) {
        final completedCount = goals.where((goal) => goal.completed).length;
        final totalCount = goals.length;
        final activeCount = totalCount - completedCount;

        return _buildGoalProgressBox(
          mutedColor: mutedColor,
          completedCount: completedCount,
          totalCount: totalCount,
          subtitle: activeCount == 0
              ? 'No active goals'
              : '$activeCount active goals',
        );
      },
    );
  }

  Widget _buildGoalProgressBox({
    required Color mutedColor,
    required int completedCount,
    required int totalCount,
    required String subtitle,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    return Container(
      height: 132,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101211) : const Color(0xFFF6FAF8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? const Color(0xFF2B2D2C) : const Color(0xFFE1E7E5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.track_changes_rounded,
                color: _accentColor,
                size: 20,
              ),
              const Spacer(),
              Text(
                '$completedCount/$totalCount',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              SizedBox(
                width: 42,
                height: 42,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 5,
                      color: _accentColor,
                      backgroundColor: isDark
                          ? const Color(0xFF252525)
                          : const Color(0xFFE4EBE8),
                    ),
                    Center(
                      child: Text(
                        '${(progress * 100).round()}%',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Goals Progress',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeightOverviewBox(Color mutedColor) {
    return StreamBuilder<List<WeightEntryModel>>(
      stream: _weightEntriesOverviewStream,
      builder: (context, snapshot) {
        final entries = snapshot.data ?? const <WeightEntryModel>[];
        final latest = entries.isEmpty ? null : entries.last;
        final monthlyEntries = latest == null
            ? const <WeightEntryModel>[]
            : entries
                  .where(
                    (entry) =>
                        entry.date.year == latest.date.year &&
                        entry.date.month == latest.date.month &&
                        !entry.date.isAfter(latest.date),
                  )
                  .toList();

        return _buildWeightTrackerBox(
          latest: latest,
          chartEntries: monthlyEntries,
          isLoading:
              snapshot.connectionState == ConnectionState.waiting &&
              latest == null,
          mutedColor: mutedColor,
        );
      },
    );
  }

  Widget _buildWeightTrackerBox({
    required WeightEntryModel? latest,
    required List<WeightEntryModel> chartEntries,
    required bool isLoading,
    required Color mutedColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const WeightTrackerScreen()),
      ),
      child: Container(
        height: 132,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF101211) : const Color(0xFFF6FAF8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? const Color(0xFF2B2D2C) : const Color(0xFFE1E7E5),
          ),
        ),
        child: latest == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.monitor_weight_outlined,
                    color: _accentColor,
                    size: 20,
                  ),
                  const SizedBox(height: 22),
                  Text(
                    isLoading ? 'Weight: Loading...' : 'Weight: --',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'No entries yet',
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.monitor_weight_outlined,
                    color: _accentColor,
                    size: 20,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Weight: ${latest.weight.toStringAsFixed(1)} kg',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    _formatWeightDateTime(latest.date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 32,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _WeightDeltaChartPainter(
                        entries: chartEntries.isEmpty
                            ? [latest]
                            : chartEntries,
                        lineColor: _accentColor,
                        fillColor: _accentColor.withValues(alpha: 0.12),
                        labelColor: mutedColor,
                        startLabel: _formatWeightDate(
                          chartEntries.isEmpty
                              ? latest.date
                              : chartEntries.first.date,
                        ),
                        endLabel: _formatWeightDate(latest.date),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  List<ReminderModel> _closestReminders(
    List<ReminderModel> reminders, {
    int limit = 3,
  }) {
    if (reminders.isEmpty) return const [];

    final sorted = [...reminders]..sort(
      (a, b) => _nextReminderDateTime(a).compareTo(_nextReminderDateTime(b)),
    );

    return sorted.take(limit).toList();
  }

  DateTime _nextReminderDateTime(ReminderModel reminder) {
    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      reminder.hour,
      reminder.minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  String _formatReminderTime(ReminderModel reminder) {
    final hour = reminder.hour % 12 == 0 ? 12 : reminder.hour % 12;
    final minute = reminder.minute.toString().padLeft(2, '0');
    final period = reminder.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  String _formatWeightDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$month/$day';
  }

  String _formatWeightDateTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${_formatWeightDate(date)} - $hour-$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white60 : Colors.black54;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF6FAF8),
      endDrawer: Drawer(
        width: MediaQuery.of(context).size.width * 0.8,
        backgroundColor: isDark ? Colors.black : const Color(0xFFF6FAF8),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
        ),
        child: const ProfileScreen(isDrawer: true),
      ),
      body: StreamBuilder<UserModel?>(
        stream: _userProfileStream,
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            _lastStreakCount = snapshot.data!.streak;
          }
          final user = snapshot.data;
          final streakCount = _lastStreakCount;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Raphael',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Your wellness dashboard',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Builder(
                        builder: (context) {
                          return IconButton.filled(
                            style: IconButton.styleFrom(
                              backgroundColor: _accentColor,
                              foregroundColor: Colors.black,
                            ),
                            icon: Text(
                              _profileInitial(user),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            onPressed: () =>
                                Scaffold.of(context).openEndDrawer(),
                            tooltip: 'Profile',
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        style: IconButton.styleFrom(
                          foregroundColor: _accentColor,
                        ),
                        icon: const Icon(Icons.wb_sunny_rounded),
                        onPressed: () =>
                            widget.onThemeChanged(!widget.isDarkMode),
                        tooltip: 'Toggle theme',
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _buildSurfaceCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            gradient: _streakGradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFE53935,
                                ).withValues(alpha: 0.24),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.local_fire_department_rounded,
                            size: 28,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShaderMask(
                                shaderCallback: (bounds) =>
                                    _streakGradient.createShader(bounds),
                                blendMode: BlendMode.srcIn,
                                child: Text(
                                  '$streakCount Day Streak!',
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Synced with your account',
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Row(
                    children: [
                      Icon(Icons.dashboard_rounded, color: _accentColor),
                      SizedBox(width: 8),
                      Text(
                        'Quick Overview',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildSurfaceCard(
                    child: _buildQuickOverviewContent(mutedColor: mutedColor),
                  ),
                  const SizedBox(height: 12),
                  _buildSmartProgressHighlightCard(mutedColor),
                  const SizedBox(height: 24),
                  /*
                  _buildSurfaceCard(
                    child: FutureBuilder<String>(
                      future: _dailyFactFuture,
                      builder: (context, factSnapshot) {
                        final fact = factSnapshot.data;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                factSnapshot.connectionState ==
                                            ConnectionState.waiting &&
                                        fact == null
                                    ? 'Preparing today\'s fun fact...'
                                    : '"${fact ?? 'A short walk after meals can support digestion and help you feel more energized. 🚶'}"',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSurfaceCard(
                    child: _buildQuickOverviewContent(mutedColor: mutedColor),
                  ),
                  */
                  const SizedBox(height: 24),
                  const Row(
                    children: [
                      Icon(Icons.explore_rounded, color: _accentColor),
                      SizedBox(width: 8),
                      Text(
                        'Explore More',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildSurfaceCard(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RecommendationsScreen(),
                        ),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: _accentColor,
                            child: Icon(Icons.spa_rounded, color: Colors.black),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Personalized Recommendations',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Healthy foods, calorie guides, and workouts',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: mutedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: mutedColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _profileInitial(UserModel? user) {
    final username = user?.displayUsername ?? '';
    return username.isEmpty ? 'R' : username[0].toUpperCase();
  }
}

class _WeightDeltaChartPainter extends CustomPainter {
  const _WeightDeltaChartPainter({
    required this.entries,
    required this.lineColor,
    required this.fillColor,
    required this.labelColor,
    required this.startLabel,
    required this.endLabel,
  });

  final List<WeightEntryModel> entries;
  final Color lineColor;
  final Color fillColor;
  final Color labelColor;
  final String startLabel;
  final String endLabel;

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.isEmpty) return;

    const labelHeight = 10.0;
    final chartHeight = size.height - labelHeight;
    final minWeight = entries
        .map((entry) => entry.weight)
        .reduce((a, b) => a < b ? a : b);
    final maxWeight = entries
        .map((entry) => entry.weight)
        .reduce((a, b) => a > b ? a : b);
    final range = maxWeight == minWeight ? 1.0 : maxWeight - minWeight;
    final startTime = entries.first.date.millisecondsSinceEpoch;
    final endTime = entries.last.date.millisecondsSinceEpoch;
    final duration = endTime - startTime;

    double yFor(double weight) {
      final normalized = (weight - minWeight) / range;
      return chartHeight - (normalized * (chartHeight - 4)) - 2;
    }

    double xFor(int index, WeightEntryModel entry) {
      if (entries.length == 1) return size.width;
      if (duration <= 0) return size.width * (index / (entries.length - 1));

      final elapsed = entry.date.millisecondsSinceEpoch - startTime;
      return size.width * (elapsed / duration);
    }

    final points = [
      for (var index = 0; index < entries.length; index++)
        Offset(xFor(index, entries[index]), yFor(entries[index].weight)),
    ];

    final fillPath = Path()
      ..moveTo(points.first.dx, chartHeight)
      ..lineTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      fillPath.lineTo(point.dx, point.dy);
    }
    fillPath
      ..lineTo(points.last.dx, chartHeight)
      ..close();

    canvas.drawPath(fillPath, Paint()..color = fillColor);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      linePath.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(linePath, linePaint);

    _paintLabel(canvas, startLabel, Offset(0, chartHeight), TextAlign.left);
    _paintLabel(
      canvas,
      endLabel,
      Offset(size.width, chartHeight),
      TextAlign.right,
    );
  }

  void _paintLabel(
    Canvas canvas,
    String label,
    Offset offset,
    TextAlign align,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: labelColor,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout();

    final dx = align == TextAlign.right ? offset.dx - painter.width : offset.dx;
    painter.paint(canvas, Offset(dx, offset.dy));
  }

  @override
  bool shouldRepaint(covariant _WeightDeltaChartPainter oldDelegate) {
    return entries != oldDelegate.entries ||
        lineColor != oldDelegate.lineColor ||
        fillColor != oldDelegate.fillColor ||
        labelColor != oldDelegate.labelColor ||
        startLabel != oldDelegate.startLabel ||
        endLabel != oldDelegate.endLabel;
  }
}
