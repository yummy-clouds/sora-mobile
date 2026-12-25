import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../model/contest_model.dart';

final contestPlatformFilterProvider = StateProvider<String>((ref) => 'All');
final contestScheduleViewProvider = StateProvider<bool>((ref) => false);

class ContestsState {
  final List<ContestModel> contests;
  final List<ContestReminderModel> reminders;
  final int total;
  final bool isLoading;
  final bool isSyncing;
  final bool isLoadingReminders;
  final String? error;
  final ContestSyncResponse? lastSync;

  const ContestsState({
    this.contests = const [],
    this.reminders = const [],
    this.total = 0,
    this.isLoading = false,
    this.isSyncing = false,
    this.isLoadingReminders = false,
    this.error,
    this.lastSync,
  });

  ContestsState copyWith({
    List<ContestModel>? contests,
    List<ContestReminderModel>? reminders,
    int? total,
    bool? isLoading,
    bool? isSyncing,
    bool? isLoadingReminders,
    String? error,
    bool clearError = false,
    ContestSyncResponse? lastSync,
  }) {
    return ContestsState(
      contests: contests ?? this.contests,
      reminders: reminders ?? this.reminders,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      isSyncing: isSyncing ?? this.isSyncing,
      isLoadingReminders: isLoadingReminders ?? this.isLoadingReminders,
      error: clearError ? null : (error ?? this.error),
      lastSync: lastSync ?? this.lastSync,
    );
  }
}

class ContestsNotifier extends StateNotifier<ContestsState> {
  final ApiClient _apiClient;
  final bool _isDemo;
  final bool _isAuthenticated;

  ContestsNotifier(
    this._apiClient, {
    this._isDemo = false,
    this._isAuthenticated = false,
  }) : super(const ContestsState()) {
    fetchContests();
    if (_isAuthenticated && !_isDemo) {
      fetchReminders();
    }
  }

  static List<ContestModel> _seedContests() {
    final now = DateTime.now();
    return [
      ContestModel(
        id: 'ct-1',
        title: 'Codeforces Round 998 (Div. 2)',
        platform: ContestPlatform.codeforces,
        rawPlatform: 'codeforces',
        startTime: now.add(const Duration(hours: 2, minutes: 18)),
        duration: const Duration(hours: 2),
        status: ContestStatus.upcoming,
        source: 'fetched',
        divisionTag: 'Rated • Div. 2',
        participants: 18420,
        isScheduled: true,
        reminderMinutesBefore: 30,
        remindAt: now.add(const Duration(hours: 1, minutes: 48)),
      ),
      ContestModel(
        id: 'ct-2',
        title: 'LeetCode Weekly Contest 432',
        platform: ContestPlatform.leetcode,
        rawPlatform: 'leetcode',
        startTime: now.add(const Duration(days: 1, hours: 5)),
        duration: const Duration(hours: 1, minutes: 30),
        status: ContestStatus.upcoming,
        source: 'fetched',
        divisionTag: 'Weekly • Global',
        participants: 24100,
        isScheduled: true,
        reminderMinutesBefore: 15,
        remindAt: now.add(const Duration(days: 1, hours: 4, minutes: 45)),
      ),
      ContestModel(
        id: 'ct-3',
        title: 'AtCoder Beginner Contest 388',
        platform: ContestPlatform.atcoder,
        rawPlatform: 'atcoder',
        startTime: now.subtract(const Duration(minutes: 25)),
        duration: const Duration(hours: 1, minutes: 40),
        status: ContestStatus.live,
        source: 'fetched',
        divisionTag: 'ABC • Rated',
        participants: 11250,
      ),
      ContestModel(
        id: 'ct-4',
        title: 'CodeChef Starters 169',
        platform: ContestPlatform.codechef,
        rawPlatform: 'codechef',
        startTime: now.add(const Duration(days: 2, hours: 9)),
        duration: const Duration(hours: 2),
        status: ContestStatus.upcoming,
        source: 'fetched',
        divisionTag: 'Div 1–4',
        participants: 9840,
      ),
      ContestModel(
        id: 'ct-5',
        title: 'Mock System Design Sprint',
        platform: ContestPlatform.custom,
        rawPlatform: 'custom',
        startTime: now.add(const Duration(days: 3, hours: 3)),
        duration: const Duration(hours: 1),
        status: ContestStatus.upcoming,
        source: 'manual',
        divisionTag: 'Manual',
        participants: 4,
        isScheduled: true,
        reminderMinutesBefore: 60,
        remindAt: now.add(const Duration(days: 3, hours: 2)),
      ),
    ];
  }

  /// GET /api/v1/contests (optional auth)
  Future<void> fetchContests({
    String? platform,
    String? source,
    bool includePast = false,
    int limit = 50,
    int offset = 0,
  }) async {
    if (_isDemo) {
      final seed = _seedContests();
      state = state.copyWith(
        contests: seed,
        total: seed.length,
        isLoading: false,
        clearError: true,
      );
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final query = <String, dynamic>{
        'include_past': includePast.toString(),
        'limit': limit,
        'offset': offset,
      };
      if (platform != null && platform.trim().isNotEmpty) {
        query['platform'] = platform.trim().toLowerCase();
      }
      if (source != null && source.trim().isNotEmpty) {
        query['source'] = source.trim().toLowerCase();
      }

      final response = await _apiClient.get(
        ApiConstants.contests,
        queryParameters: query,
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final rawList = data['contests'] as List<dynamic>? ?? [];
        final contests = rawList
            .whereType<Map<String, dynamic>>()
            .map(ContestModel.fromJson)
            .toList()
          ..sort((a, b) => a.startTime.compareTo(b.startTime));
        final total = (data['total'] as num?)?.toInt() ?? contests.length;
        state = state.copyWith(
          contests: contests,
          total: total,
          isLoading: false,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to load contests',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ApiClient.getErrorMessage(e),
      );
    }
  }

  /// GET /api/v1/contests/:id (optional auth)
  Future<ContestModel?> getContest(String id) async {
    if (_isDemo) {
      try {
        return state.contests.firstWhere((c) => c.id == id);
      } catch (_) {
        return null;
      }
    }
    try {
      final response = await _apiClient.get(ApiConstants.contestById(id));
      if (response.statusCode == 200) {
        return ContestModel.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// POST /api/v1/contests/sync (auth)
  Future<(ContestSyncResponse?, String?)> syncContests({
    List<String>? platforms,
  }) async {
    if (_isDemo) {
      final fake = ContestSyncResponse(
        syncedAt: DateTime.now(),
        total: state.contests.length,
        results: const [
          PlatformSyncResult(platform: 'codeforces', fetched: 5, upserted: 5),
          PlatformSyncResult(platform: 'leetcode', fetched: 3, upserted: 3),
        ],
      );
      state = state.copyWith(lastSync: fake, isSyncing: false);
      return (fake, null);
    }

    state = state.copyWith(isSyncing: true);
    try {
      final query = <String, dynamic>{};
      if (platforms != null && platforms.isNotEmpty) {
        query['platforms'] = platforms.join(',');
      }
      final response = await _apiClient.post(
        ApiConstants.contestsSync,
        queryParameters: query.isEmpty ? null : query,
        options: Options(receiveTimeout: const Duration(seconds: 60)),
      );
      if (response.statusCode == 200) {
        final syncRes = ContestSyncResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
        state = state.copyWith(isSyncing: false, lastSync: syncRes);
        await fetchContests();
        return (syncRes, null);
      }
      state = state.copyWith(isSyncing: false);
      return (null, 'Failed to sync contests');
    } catch (e) {
      state = state.copyWith(isSyncing: false);
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// POST /api/v1/contests (auth)
  Future<(ContestModel?, String?)> createManualContest({
    required String name,
    required String platform,
    required DateTime startTime,
    DateTime? endTime,
    int? durationSeconds,
    String? url,
    bool notify = true,
    int remindBeforeMinutes = 30,
  }) async {
    final trimmedName = name.trim();
    final trimmedPlatform = platform.trim().toLowerCase();
    final trimmedUrl = url?.trim() ?? '';

    if (_isDemo) {
      final duration = durationSeconds != null && durationSeconds > 0
          ? Duration(seconds: durationSeconds)
          : (endTime != null && endTime.isAfter(startTime)
              ? endTime.difference(startTime)
              : const Duration(hours: 2));
      final contest = ContestModel(
        id: 'ct-${DateTime.now().millisecondsSinceEpoch}',
        title: trimmedName,
        platform: ContestPlatformX.fromApi(trimmedPlatform),
        rawPlatform: trimmedPlatform,
        url: trimmedUrl,
        startTime: startTime,
        endTime: endTime ?? startTime.add(duration),
        duration: duration,
        status: ContestModel.computeStatus(
          startTime: startTime,
          endTime: endTime,
          duration: duration,
        ),
        source: 'manual',
        divisionTag: 'Manual',
        isScheduled: notify,
        reminderMinutesBefore: remindBeforeMinutes,
        remindAt: notify
            ? startTime.subtract(Duration(minutes: remindBeforeMinutes))
            : null,
      );
      final updated = [...state.contests, contest]
        ..sort((a, b) => a.startTime.compareTo(b.startTime));
      state = state.copyWith(contests: updated, total: updated.length);
      return (contest, null);
    }

    try {
      final body = <String, dynamic>{
        'name': trimmedName,
        'platform': trimmedPlatform,
        'start_time': startTime.toUtc().toIso8601String(),
        'notify': notify,
        'remind_before_minutes': remindBeforeMinutes,
      };
      if (trimmedUrl.isNotEmpty) body['url'] = trimmedUrl;
      if (endTime != null) {
        body['end_time'] = endTime.toUtc().toIso8601String();
      }
      if (durationSeconds != null && durationSeconds > 0) {
        body['duration_seconds'] = durationSeconds;
      }

      final response = await _apiClient.post(ApiConstants.contests, data: body);
      if (response.statusCode == 201) {
        final created = ContestModel.fromJson(
          response.data as Map<String, dynamic>,
        );
        final updated = [...state.contests, created]
          ..sort((a, b) => a.startTime.compareTo(b.startTime));
        state = state.copyWith(contests: updated, total: updated.length);
        if (notify) {
          fetchReminders();
        }
        return (created, null);
      }
      return (null, 'Failed to add contest');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// DELETE /api/v1/contests/:id (auth)
  Future<String?> deleteManualContest(String contestId) async {
    if (_isDemo) {
      final updated = state.contests.where((c) => c.id != contestId).toList();
      final updatedReminders =
          state.reminders.where((r) => r.contestId != contestId).toList();
      state = state.copyWith(
        contests: updated,
        reminders: updatedReminders,
        total: updated.length,
      );
      return null;
    }

    try {
      final response = await _apiClient.delete(ApiConstants.contestById(contestId));
      if (response.statusCode == 200) {
        final updated = state.contests.where((c) => c.id != contestId).toList();
        final updatedReminders =
            state.reminders.where((r) => r.contestId != contestId).toList();
        state = state.copyWith(
          contests: updated,
          reminders: updatedReminders,
          total: updated.length,
        );
        return null;
      }
      return 'Failed to delete contest';
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }

  /// POST /api/v1/contests/:id/remind (auth)
  Future<String?> setReminder({
    required String contestId,
    int minutesBefore = 30,
  }) async {
    if (_isDemo) {
      final updated = state.contests.map((c) {
        if (c.id != contestId) return c;
        return c.copyWith(
          isScheduled: true,
          reminderMinutesBefore: minutesBefore,
          remindAt: c.startTime.subtract(Duration(minutes: minutesBefore)),
        );
      }).toList();
      state = state.copyWith(contests: updated);
      return null;
    }

    try {
      final response = await _apiClient.post(
        ApiConstants.contestRemind(contestId),
        data: {'remind_before_minutes': minutesBefore},
      );
      if (response.statusCode == 200) {
        final reminder = ContestReminderModel.fromJson(
          response.data as Map<String, dynamic>,
        );
        final updated = state.contests.map((c) {
          if (c.id != contestId) return c;
          return c.copyWith(
            isScheduled: true,
            reminderMinutesBefore: reminder.remindBeforeMinutes,
            remindAt: reminder.remindAt,
          );
        }).toList();
        state = state.copyWith(contests: updated);
        fetchReminders();
        return null;
      }
      return 'Failed to set reminder';
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }

  /// DELETE /api/v1/contests/:id/remind (auth)
  Future<String?> removeReminder(String contestId) async {
    if (_isDemo) {
      final updated = state.contests.map((c) {
        if (c.id != contestId) return c;
        return c.copyWith(isScheduled: false, clearRemindAt: true);
      }).toList();
      final updatedReminders =
          state.reminders.where((r) => r.contestId != contestId).toList();
      state = state.copyWith(contests: updated, reminders: updatedReminders);
      return null;
    }

    try {
      final response = await _apiClient.delete(
        ApiConstants.contestRemind(contestId),
      );
      if (response.statusCode == 200) {
        final updated = state.contests.map((c) {
          if (c.id != contestId) return c;
          return c.copyWith(isScheduled: false, clearRemindAt: true);
        }).toList();
        final updatedReminders =
            state.reminders.where((r) => r.contestId != contestId).toList();
        state = state.copyWith(contests: updated, reminders: updatedReminders);
        return null;
      }
      return 'Failed to remove reminder';
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }

  Future<String?> toggleSchedule(ContestModel contest) async {
    if (contest.isScheduled) {
      return removeReminder(contest.id);
    }
    return setReminder(
      contestId: contest.id,
      minutesBefore: contest.reminderMinutesBefore,
    );
  }

  /// GET /api/v1/contests/reminders (auth)
  Future<void> fetchReminders({
    bool dueOnly = false,
    bool includeNotified = false,
  }) async {
    if (_isDemo) {
      final demoReminders = state.contests
          .where((c) => c.isScheduled)
          .map(
            (c) => ContestReminderModel(
              id: 'rem-${c.id}',
              contestId: c.id,
              remindBeforeMinutes: c.reminderMinutesBefore,
              remindAt: c.remindAt ??
                  c.startTime
                      .subtract(Duration(minutes: c.reminderMinutesBefore)),
              notified: false,
              contest: c,
            ),
          )
          .toList();
      state = state.copyWith(
        reminders: demoReminders,
        isLoadingReminders: false,
      );
      return;
    }

    if (!_isAuthenticated) {
      state = state.copyWith(reminders: const [], isLoadingReminders: false);
      return;
    }

    state = state.copyWith(isLoadingReminders: true);
    try {
      final response = await _apiClient.get(
        ApiConstants.contestReminders,
        queryParameters: {
          'due_only': dueOnly.toString(),
          'include_notified': includeNotified.toString(),
        },
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final rawList = data['reminders'] as List<dynamic>? ?? [];
        final reminders = rawList
            .whereType<Map<String, dynamic>>()
            .map(ContestReminderModel.fromJson)
            .toList();
        state = state.copyWith(
          reminders: reminders,
          isLoadingReminders: false,
        );
      } else {
        state = state.copyWith(isLoadingReminders: false);
      }
    } catch (_) {
      state = state.copyWith(isLoadingReminders: false);
    }
  }

  /// POST /api/v1/contests/reminders/:id/ack (auth)
  Future<String?> ackReminder(String reminderId) async {
    if (_isDemo) {
      final updated = state.reminders.map((r) {
        if (r.id != reminderId) return r;
        return r.copyWith(notified: true, notifiedAt: DateTime.now());
      }).toList();
      state = state.copyWith(reminders: updated);
      return null;
    }

    try {
      final response = await _apiClient.post(
        ApiConstants.ackContestReminder(reminderId),
      );
      if (response.statusCode == 200) {
        final updatedReminder = ContestReminderModel.fromJson(
          response.data as Map<String, dynamic>,
        );
        final updated = state.reminders.map((r) {
          if (r.id != reminderId) return r;
          return updatedReminder;
        }).toList();
        state = state.copyWith(reminders: updated);
        return null;
      }
      return 'Failed to acknowledge reminder';
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }
}

final contestsProvider =
    StateNotifierProvider<ContestsNotifier, ContestsState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final isDemo = ref.watch(demoModeProvider);
  final token = ref.watch(authProvider.select((s) => s.token));
  return ContestsNotifier(
    apiClient,
    isDemo: isDemo,
    isAuthenticated: token != null && token.isNotEmpty,
  );
});

final filteredContestsProvider = Provider<List<ContestModel>>((ref) {
  final list = ref.watch(contestsProvider.select((s) => s.contests));
  final filter = ref.watch(contestPlatformFilterProvider);

  if (filter == 'All') return list;
  if (filter == 'Scheduled') {
    return list.where((c) => c.isScheduled).toList();
  }
  if (filter == 'Manual') {
    return list.where((c) => c.isManual).toList();
  }
  return list.where((c) => c.platformName == filter).toList();
});
