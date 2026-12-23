import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../model/contest_model.dart';
import '../providers/contests_provider.dart';

class ContestsScreen extends ConsumerStatefulWidget {
  const ContestsScreen({super.key});

  @override
  ConsumerState<ContestsScreen> createState() => _ContestsScreenState();
}

class _ContestsScreenState extends ConsumerState<ContestsScreen> {
  static const List<String> _filters = [
    'All',
    'Scheduled',
    'Codeforces',
    'LeetCode',
    'CodeChef',
    'AtCoder',
  ];

  int _selectedDayOffset = 0;

  String _formatDate(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${days[dt.weekday - 1]}, ${months[dt.month - 1]} ${dt.day} • $hh:$mm';
  }

  String _countdown(DateTime start) {
    final diff = start.difference(DateTime.now());
    if (diff.isNegative) return 'LIVE NOW';
    final d = diff.inDays;
    final h = diff.inHours % 24;
    final m = diff.inMinutes % 60;
    if (d > 0) return '${d}d ${h}h ${m}m';
    return '${h}h ${m}m';
  }

  void _openReminderSheet(ContestModel contest) {
    int selectedMinutes = contest.reminderMinutesBefore;
    bool syncCalendar = contest.calendarSynced;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Schedule Reminder',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  contest.title,
                  style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Notify me before start',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [15, 30, 60, 1440].map((mins) {
                    final label = mins == 1440
                        ? '1 day'
                        : (mins >= 60 ? '${mins ~/ 60} hour' : '$mins min');
                    final selected = selectedMinutes == mins;
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) => setSheetState(() => selectedMinutes = mins),
                      selectedColor: AppTheme.primaryColor,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Sync to Device Calendar',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Automatically block contest time on your schedule',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: syncCalendar,
                  onChanged: (v) => setSheetState(() => syncCalendar = v),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(contestsProvider.notifier).updateReminder(
                          id: contest.id,
                          minutesBefore: selectedMinutes,
                          syncCalendar: syncCalendar,
                        );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text('Reminder scheduled for ${contest.title}'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Save Reminder'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openAddCustomDialog() {
    final titleCtrl = TextEditingController();
    int daysAhead = 1;
    int reminderMins = 30;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Schedule Custom Contest / Mock',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Event Title',
                    hintText: 'Weekend Hackathon / Mock DSA Round',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Start in:',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        children: [1, 2, 4, 7].map((d) {
                          return ChoiceChip(
                            label: Text('${d}d'),
                            selected: daysAhead == d,
                            onSelected: (_) => setSheetState(() => daysAhead = d),
                            selectedColor: AppTheme.primarySoft,
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    ref.read(contestsProvider.notifier).addCustomContest(
                          title: title,
                          startTime: DateTime.now().add(Duration(days: daysAhead, hours: 2)),
                          duration: const Duration(hours: 2),
                          reminderMinutesBefore: reminderMins,
                        );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('Added "$title" to schedule')),
                    );
                  },
                  icon: const Icon(Icons.event_available_outlined),
                  label: const Text('Add to Schedule'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allContests = ref.watch(contestsProvider);
    final contests = ref.watch(filteredContestsProvider);
    final activeFilter = ref.watch(contestPlatformFilterProvider);
    final isCalendarView = ref.watch(contestScheduleViewProvider);

    final nextContest = allContests
        .where((c) => c.status == ContestStatus.upcoming)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final featured = nextContest.isNotEmpty ? nextContest.first : null;
    final scheduledCount = allContests.where((c) => c.isScheduled).length;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Featured Next Contest Countdown Card
                  if (featured != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4F46E5), Color(0xFF06B6D4)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'NEXT CONTEST',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              Text(
                                '$scheduledCount Scheduled',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            featured.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${featured.platformName} • ${_formatDate(featured.startTime)}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.timer_outlined,
                                      color: Colors.white, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    _countdown(featured.startTime),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              FilledButton.icon(
                                onPressed: () => _openReminderSheet(featured),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppTheme.primaryColor,
                                  minimumSize: const Size(110, 36),
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                ),
                                icon: Icon(
                                  featured.isScheduled
                                      ? Icons.notifications_active
                                      : Icons.notifications_none,
                                  size: 16,
                                ),
                                label: Text(
                                  featured.isScheduled ? 'Scheduled' : 'Remind Me',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),

                  // View Toggle: List vs Week Strip
                  Row(
                    children: [
                      const Text(
                        'Contest Schedule',
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(
                            value: false,
                            icon: Icon(Icons.view_list_rounded, size: 16),
                            label: Text('List', style: TextStyle(fontSize: 11.5)),
                          ),
                          ButtonSegment(
                            value: true,
                            icon: Icon(Icons.calendar_view_week_rounded, size: 16),
                            label: Text('Week', style: TextStyle(fontSize: 11.5)),
                          ),
                        ],
                        selected: {isCalendarView},
                        onSelectionChanged: (s) {
                          ref.read(contestScheduleViewProvider.notifier).state = s.first;
                        },
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),

                  // Week Calendar Strip
                  if (isCalendarView) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 74,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 7,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final day = DateTime.now().add(Duration(days: index));
                          const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          final hasContest = allContests.any(
                            (c) =>
                                c.startTime.year == day.year &&
                                c.startTime.month == day.month &&
                                c.startTime.day == day.day,
                          );
                          final selected = _selectedDayOffset == index;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedDayOffset = index),
                            child: Container(
                              width: 54,
                              decoration: BoxDecoration(
                                color: selected ? AppTheme.primaryColor : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? AppTheme.primaryColor
                                      : AppTheme.borderColor,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    weekdays[day.weekday - 1],
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: selected
                                          ? Colors.white70
                                          : AppTheme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${day.day}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: selected
                                          ? Colors.white
                                          : AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: hasContest
                                          ? (selected
                                              ? Colors.cyanAccent
                                              : AppTheme.primaryColor)
                                          : Colors.transparent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),

                  // Platform Filter Chips
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final label = _filters[index];
                        final selected = activeFilter == label;
                        return ChoiceChip(
                          label: Text(label),
                          selected: selected,
                          onSelected: (_) => ref
                              .read(contestPlatformFilterProvider.notifier)
                              .state = label,
                          selectedColor: AppTheme.primaryColor,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: selected
                                ? AppTheme.primaryColor
                                : AppTheme.borderColor,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : AppTheme.textPrimary,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (contests.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'No contests match this filter.',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              sliver: SliverList.separated(
                itemCount: contests.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final contest = contests[index];
                  return _ContestCard(
                    contest: contest,
                    dateLabel: _formatDate(contest.startTime),
                    countdownLabel: _countdown(contest.startTime),
                    onScheduleTap: () => _openReminderSheet(contest),
                    onToggleQuick: () {
                      ref.read(contestsProvider.notifier).toggleSchedule(contest.id);
                    },
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddCustomDialog,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_alarm_rounded),
        label: const Text('Schedule'),
      ),
    );
  }
}

class _ContestCard extends StatelessWidget {
  final ContestModel contest;
  final String dateLabel;
  final String countdownLabel;
  final VoidCallback onScheduleTap;
  final VoidCallback onToggleQuick;

  const _ContestCard({
    required this.contest,
    required this.dateLabel,
    required this.countdownLabel,
    required this.onScheduleTap,
    required this.onToggleQuick,
  });

  @override
  Widget build(BuildContext context) {
    final isLive = contest.status == ContestStatus.live;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onScheduleTap,
        child: Row(
          children: [
            // Platform Color Accent Bar
            Container(width: 5, height: 112, color: contest.platformColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: contest.platformColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            contest.platformName.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: contest.platformColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (isLive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.circle, size: 6, color: Color(0xFFDC2626)),
                                SizedBox(width: 4),
                                Text(
                                  'LIVE',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Text(
                            contest.divisionTag,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        const Spacer(),
                        if (contest.calendarSynced)
                          const Icon(
                            Icons.event_available_rounded,
                            size: 16,
                            color: AppTheme.successColor,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      contest.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 13.5,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '$dateLabel (${contest.durationLabel})',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: onToggleQuick,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            foregroundColor: contest.isScheduled
                                ? AppTheme.successColor
                                : AppTheme.primaryColor,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          icon: Icon(
                            contest.isScheduled
                                ? Icons.notifications_active
                                : Icons.notifications_none,
                            size: 16,
                          ),
                          label: Text(
                            contest.isScheduled
                                ? '${contest.reminderMinutesBefore}m'
                                : (isLive ? 'Join' : countdownLabel),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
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
