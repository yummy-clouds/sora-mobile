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
    'Manual',
    'Codeforces',
    'LeetCode',
    'CodeChef',
    'AtCoder',
  ];

  int _selectedDayOffset = 0;

  String _formatDate(DateTime dt) {
    const months = [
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

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorColor : null,
      ),
    );
  }

  Future<void> _handleSync() async {
    final (res, err) = await ref.read(contestsProvider.notifier).syncContests();
    if (!mounted) return;
    if (err != null) {
      _showSnack(err, isError: true);
      return;
    }
    if (res != null) {
      final failed = res.failedPlatforms;
      final msg = failed > 0
          ? 'Synced ${res.total} contests ($failed platform${failed == 1 ? '' : 's'} failed)'
          : 'Synced ${res.total} contests across ${res.results.length} platforms';
      _showSnack(msg);
    }
  }

  void _openRemindersSheet() {
    ref.read(contestsProvider.notifier).fetchReminders(includeNotified: true);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceColor,
      builder: (ctx) => Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(contestsProvider);
          final reminders = state.reminders;
          return DraggableScrollableSheet(
            initialChildSize: 0.55,
            minChildSize: 0.35,
            maxChildSize: 0.85,
            expand: false,
            builder: (context, scrollCtrl) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppTheme.borderColor.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Text(
                          'My Reminders',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => ref
                              .read(contestsProvider.notifier)
                              .fetchReminders(includeNotified: true),
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (state.isLoadingReminders)
                      const Expanded(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (reminders.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text(
                            'No reminders yet.\nSign in and tap Remind Me on any contest.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.separated(
                          controller: scrollCtrl,
                          itemCount: reminders.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final r = reminders[i];
                            return Card(
                              child: ListTile(
                                title: Text(
                                  r.contest.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  '${r.contest.platformName} • Remind at ${_formatDate(r.remindAt)} (${r.remindBeforeMinutes}m before)',
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                                trailing: r.notified
                                    ? const Chip(
                                        label: Text(
                                          'Done',
                                          style: TextStyle(fontSize: 11),
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      )
                                    : TextButton(
                                        onPressed: () async {
                                          final err = await ref
                                              .read(contestsProvider.notifier)
                                              .ackReminder(r.id);
                                          if (err != null) {
                                            _showSnack(err, isError: true);
                                          }
                                        },
                                        child: const Text('Ack'),
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openReminderSheet(ContestModel contest) {
    int selectedMinutes = contest.reminderMinutesBefore;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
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
                      color: AppTheme.borderColor.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Schedule Reminder',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (contest.isManual)
                      IconButton(
                        tooltip: 'Delete manual contest',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppTheme.errorColor,
                        ),
                        onPressed: isSaving
                            ? null
                            : () async {
                                setSheetState(() => isSaving = true);
                                final err = await ref
                                    .read(contestsProvider.notifier)
                                    .deleteManualContest(contest.id);
                                if (!ctx.mounted) return;
                                Navigator.pop(ctx);
                                if (err != null) {
                                  _showSnack(err, isError: true);
                                } else {
                                  _showSnack('Deleted "${contest.title}"');
                                }
                              },
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  contest.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (contest.url.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    contest.url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Notify me before start',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [15, 30, 60, 1440].map((mins) {
                    final label = mins == 1440
                        ? '1 day'
                        : (mins >= 60 ? '${mins ~/ 60} hour' : '$mins min');
                    final selected = selectedMinutes == mins;
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) =>
                          setSheetState(() => selectedMinutes = mins),
                      selectedColor: AppTheme.primaryColor,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: isSaving
                      ? null
                      : () async {
                          setSheetState(() => isSaving = true);
                          final err = await ref
                              .read(contestsProvider.notifier)
                              .setReminder(
                                contestId: contest.id,
                                minutesBefore: selectedMinutes,
                              );
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          if (err != null) {
                            _showSnack(err, isError: true);
                          } else {
                            _showSnack(
                              'Reminder scheduled for ${contest.title}',
                            );
                          }
                        },
                  icon: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.notifications_active_outlined),
                  label: const Text('Save Reminder'),
                ),
                if (contest.isScheduled) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: isSaving
                        ? null
                        : () async {
                            setSheetState(() => isSaving = true);
                            final err = await ref
                                .read(contestsProvider.notifier)
                                .removeReminder(contest.id);
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            if (err != null) {
                              _showSnack(err, isError: true);
                            } else {
                              _showSnack('Reminder removed');
                            }
                          },
                    icon: const Icon(Icons.notifications_off_outlined),
                    label: const Text('Remove Reminder'),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _openAddManualDialog() {
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    String selectedPlatform = 'custom';
    DateTime startTime = DateTime.now().add(const Duration(days: 1, hours: 2));
    int durationMinutes = 120;
    bool notify = true;
    int reminderMins = 30;
    bool isSubmitting = false;

    const platforms = [
      'custom',
      'codeforces',
      'leetcode',
      'codechef',
      'atcoder',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceColor,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Add Manual Contest',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Contest Name',
                      hintText: 'Weekend Hackathon / Mock DSA Round',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Platform',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: platforms.map((p) {
                      final selected = selectedPlatform == p;
                      return ChoiceChip(
                        label: Text(p[0].toUpperCase() + p.substring(1)),
                        selected: selected,
                        onSelected: (_) =>
                            setSheetState(() => selectedPlatform = p),
                        selectedColor: AppTheme.primaryColor,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: selected ? Colors.white : AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: urlCtrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'URL (optional)',
                      hintText: 'https://...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                          ),
                          onPressed: () async {
                            final pickedDate = await showDatePicker(
                              context: context,
                              initialDate: startTime,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now()
                                  .add(const Duration(days: 365)),
                            );
                            if (pickedDate == null || !context.mounted) return;
                            final pickedTime = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(startTime),
                            );
                            if (pickedTime == null) return;
                            setSheetState(() {
                              startTime = DateTime(
                                pickedDate.year,
                                pickedDate.month,
                                pickedDate.day,
                                pickedTime.hour,
                                pickedTime.minute,
                              );
                            });
                          },
                          icon: const Icon(Icons.event_outlined, size: 16),
                          label: Text(
                            _formatDate(startTime),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text(
                        'Duration:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          children: [60, 90, 120, 180].map((m) {
                            return ChoiceChip(
                              label: Text('${m}m'),
                              selected: durationMinutes == m,
                              onSelected: (_) =>
                                  setSheetState(() => durationMinutes = m),
                              selectedColor: AppTheme.primarySoft,
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Notify me before start',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    value: notify,
                    onChanged: (v) => setSheetState(() => notify = v),
                  ),
                  if (notify)
                    Wrap(
                      spacing: 6,
                      children: [15, 30, 60, 1440].map((m) {
                        final label = m == 1440
                            ? '1d'
                            : (m >= 60 ? '${m ~/ 60}h' : '${m}m');
                        return ChoiceChip(
                          label: Text(label),
                          selected: reminderMins == m,
                          onSelected: (_) =>
                              setSheetState(() => reminderMins = m),
                          selectedColor: AppTheme.primarySoft,
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            final title = titleCtrl.text.trim();
                            if (title.length < 2) {
                              _showSnack(
                                'Contest name must be at least 2 characters',
                                isError: true,
                              );
                              return;
                            }
                            setSheetState(() => isSubmitting = true);
                            final (created, err) = await ref
                                .read(contestsProvider.notifier)
                                .createManualContest(
                                  name: title,
                                  platform: selectedPlatform,
                                  startTime: startTime,
                                  durationSeconds: durationMinutes * 60,
                                  url: urlCtrl.text.trim(),
                                  notify: notify,
                                  remindBeforeMinutes: reminderMins,
                                );
                            if (!ctx.mounted) return;
                            if (err != null) {
                              setSheetState(() => isSubmitting = false);
                              _showSnack(err, isError: true);
                              return;
                            }
                            Navigator.pop(ctx);
                            _showSnack(
                              'Added "${created?.title ?? title}" to schedule',
                            );
                          },
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.event_available_outlined),
                    label: const Text('Add to Schedule'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contestsState = ref.watch(contestsProvider);
    final allContests = contestsState.contests;
    final contests = ref.watch(filteredContestsProvider);
    final activeFilter = ref.watch(contestPlatformFilterProvider);
    final isCalendarView = ref.watch(contestScheduleViewProvider);

    final nextContest = allContests
        .where((c) => c.status == ContestStatus.upcoming)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final featured = nextContest.isNotEmpty ? nextContest.first : null;
    final scheduledCount = allContests.where((c) => c.isScheduled).length;
    final activeReminders =
        contestsState.reminders.where((r) => !r.notified).length;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(contestsProvider.notifier).fetchContests();
          await ref.read(contestsProvider.notifier).fetchReminders();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Error banner
                    if (contestsState.error != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: AppTheme.brutalBox(
                          color: AppTheme.errorSoft,
                          boxShadow: const [],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppTheme.errorColor,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                contestsState.error!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.errorColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => ref
                                  .read(contestsProvider.notifier)
                                  .fetchContests(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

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
                          border: Border.all(
                            color: AppTheme.borderColor,
                            width: AppTheme.borderWidth,
                          ),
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
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.timer_outlined,
                                      color: Colors.white,
                                      size: 18,
                                    ),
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
                                  onPressed: () =>
                                      _openReminderSheet(featured),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: AppTheme.primaryColor,
                                    minimumSize: const Size(110, 36),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                  ),
                                  icon: Icon(
                                    featured.isScheduled
                                        ? Icons.notifications_active
                                        : Icons.notifications_none,
                                    size: 16,
                                  ),
                                  label: Text(
                                    featured.isScheduled
                                        ? 'Scheduled'
                                        : 'Remind Me',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),

                    // Header row: Title, Sync, Reminders, List/Week toggle
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Contest Schedule',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Reminders',
                          visualDensity: VisualDensity.compact,
                          onPressed: _openRemindersSheet,
                          icon: Badge(
                            isLabelVisible: activeReminders > 0,
                            label: Text('$activeReminders'),
                            child: const Icon(
                              Icons.notifications_outlined,
                              size: 20,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Sync contests from APIs',
                          visualDensity: VisualDensity.compact,
                          onPressed:
                              contestsState.isSyncing ? null : _handleSync,
                          icon: contestsState.isSyncing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.sync_rounded, size: 20),
                        ),
                        const SizedBox(width: 4),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(
                              value: false,
                              icon: Icon(Icons.view_list_rounded, size: 16),
                              label: Text(
                                'List',
                                style: TextStyle(fontSize: 11.5),
                              ),
                            ),
                            ButtonSegment(
                              value: true,
                              icon: Icon(
                                Icons.calendar_view_week_rounded,
                                size: 16,
                              ),
                              label: Text(
                                'Week',
                                style: TextStyle(fontSize: 11.5),
                              ),
                            ),
                          ],
                          selected: {isCalendarView},
                          onSelectionChanged: (s) {
                            ref
                                .read(contestScheduleViewProvider.notifier)
                                .state = s.first;
                          },
                          style: const ButtonStyle(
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
                            final day =
                                DateTime.now().add(Duration(days: index));
                            const weekdays = [
                              'Mon',
                              'Tue',
                              'Wed',
                              'Thu',
                              'Fri',
                              'Sat',
                              'Sun',
                            ];
                            final hasContest = allContests.any(
                              (c) =>
                                  c.startTime.year == day.year &&
                                  c.startTime.month == day.month &&
                                  c.startTime.day == day.day,
                            );
                            final selected = _selectedDayOffset == index;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedDayOffset = index),
                              child: Container(
                                width: 54,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppTheme.primaryColor
                                      : Colors.white,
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
                              color: selected
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (contestsState.isLoading && contests.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (contests.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'No contests match this filter.',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed:
                            contestsState.isSyncing ? null : _handleSync,
                        icon: const Icon(Icons.sync_rounded, size: 16),
                        label: const Text('Sync Contests'),
                      ),
                    ],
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
                      onToggleQuick: () async {
                        final err = await ref
                            .read(contestsProvider.notifier)
                            .toggleSchedule(contest);
                        if (err != null) {
                          _showSnack(err, isError: true);
                        }
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddManualDialog,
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
                            color:
                                contest.platformColor.withValues(alpha: 0.12),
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
                                Icon(
                                  Icons.circle,
                                  size: 6,
                                  color: Color(0xFFDC2626),
                                ),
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
                        if (contest.isManual)
                          const Icon(
                            Icons.edit_calendar_rounded,
                            size: 16,
                            color: AppTheme.primaryColor,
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
