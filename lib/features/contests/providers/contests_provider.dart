import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/contest_model.dart';

final contestPlatformFilterProvider = StateProvider<String>((ref) => 'All');
final contestScheduleViewProvider = StateProvider<bool>((ref) => false);

class ContestsNotifier extends StateNotifier<List<ContestModel>> {
  ContestsNotifier() : super(_seedContests());

  static List<ContestModel> _seedContests() {
    final now = DateTime.now();
    return [
      ContestModel(
        id: 'ct-1',
        title: 'Codeforces Round 998 (Div. 2)',
        platform: ContestPlatform.codeforces,
        startTime: now.add(const Duration(hours: 2, minutes: 18)),
        duration: const Duration(hours: 2),
        status: ContestStatus.upcoming,
        divisionTag: 'Rated • Div. 2',
        participants: 18420,
        isScheduled: true,
        reminderMinutesBefore: 30,
        calendarSynced: true,
      ),
      ContestModel(
        id: 'ct-2',
        title: 'LeetCode Weekly Contest 432',
        platform: ContestPlatform.leetcode,
        startTime: now.add(const Duration(days: 1, hours: 5)),
        duration: const Duration(hours: 1, minutes: 30),
        status: ContestStatus.upcoming,
        divisionTag: 'Weekly • Global',
        participants: 24100,
        isScheduled: true,
        reminderMinutesBefore: 15,
      ),
      ContestModel(
        id: 'ct-3',
        title: 'AtCoder Beginner Contest 388',
        platform: ContestPlatform.atcoder,
        startTime: now.subtract(const Duration(minutes: 25)),
        duration: const Duration(hours: 1, minutes: 40),
        status: ContestStatus.live,
        divisionTag: 'ABC • Rated',
        participants: 11250,
      ),
      ContestModel(
        id: 'ct-4',
        title: 'CodeChef Starters 169',
        platform: ContestPlatform.codechef,
        startTime: now.add(const Duration(days: 2, hours: 9)),
        duration: const Duration(hours: 2),
        status: ContestStatus.upcoming,
        divisionTag: 'Div 1–4',
        participants: 9840,
      ),
      ContestModel(
        id: 'ct-5',
        title: 'Mock System Design Sprint',
        platform: ContestPlatform.custom,
        startTime: now.add(const Duration(days: 3, hours: 3)),
        duration: const Duration(hours: 1),
        status: ContestStatus.upcoming,
        divisionTag: 'Peer Session',
        participants: 4,
        isScheduled: true,
        reminderMinutesBefore: 60,
        calendarSynced: true,
      ),
    ];
  }

  void toggleSchedule(String id) {
    state = state.map((c) {
      if (c.id != id) return c;
      return c.copyWith(isScheduled: !c.isScheduled);
    }).toList();
  }

  void updateReminder({
    required String id,
    required int minutesBefore,
    required bool syncCalendar,
  }) {
    state = state.map((c) {
      if (c.id != id) return c;
      return c.copyWith(
        isScheduled: true,
        reminderMinutesBefore: minutesBefore,
        calendarSynced: syncCalendar,
      );
    }).toList();
  }

  void addCustomContest({
    required String title,
    required DateTime startTime,
    required Duration duration,
    required int reminderMinutesBefore,
  }) {
    final contest = ContestModel(
      id: 'ct-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      platform: ContestPlatform.custom,
      startTime: startTime,
      duration: duration,
      status: ContestStatus.upcoming,
      divisionTag: 'Custom Schedule',
      participants: 1,
      isScheduled: true,
      reminderMinutesBefore: reminderMinutesBefore,
      calendarSynced: true,
    );
    state = [...state, contest]..sort((a, b) => a.startTime.compareTo(b.startTime));
  }
}

final contestsProvider =
    StateNotifierProvider<ContestsNotifier, List<ContestModel>>((ref) {
  return ContestsNotifier();
});

final filteredContestsProvider = Provider<List<ContestModel>>((ref) {
  final list = ref.watch(contestsProvider);
  final filter = ref.watch(contestPlatformFilterProvider);

  if (filter == 'All') return list;
  if (filter == 'Scheduled') {
    return list.where((c) => c.isScheduled).toList();
  }
  return list.where((c) => c.platformName == filter).toList();
});
