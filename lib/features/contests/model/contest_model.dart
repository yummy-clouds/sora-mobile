import 'package:flutter/material.dart';

enum ContestPlatform { codeforces, leetcode, codechef, atcoder, custom }

extension ContestPlatformX on ContestPlatform {
  String get apiValue => switch (this) {
        ContestPlatform.codeforces => 'codeforces',
        ContestPlatform.leetcode => 'leetcode',
        ContestPlatform.codechef => 'codechef',
        ContestPlatform.atcoder => 'atcoder',
        ContestPlatform.custom => 'custom',
      };

  static ContestPlatform fromApi(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'codeforces':
        return ContestPlatform.codeforces;
      case 'leetcode':
        return ContestPlatform.leetcode;
      case 'codechef':
        return ContestPlatform.codechef;
      case 'atcoder':
        return ContestPlatform.atcoder;
      default:
        return ContestPlatform.custom;
    }
  }
}

enum ContestStatus { live, upcoming, past }

class ContestModel {
  final String id;
  final String? externalId;
  final String title;
  final ContestPlatform platform;
  final String rawPlatform;
  final String url;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration duration;
  final ContestStatus status;
  final String source;
  final String? createdBy;
  final String divisionTag;
  final int participants;
  final bool isScheduled;
  final int reminderMinutesBefore;
  final DateTime? remindAt;
  final bool calendarSynced;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ContestModel({
    required this.id,
    this.externalId,
    required this.title,
    required this.platform,
    String? rawPlatform,
    this.url = '',
    required this.startTime,
    this.endTime,
    required this.duration,
    required this.status,
    this.source = 'fetched',
    this.createdBy,
    required this.divisionTag,
    this.participants = 0,
    this.isScheduled = false,
    this.reminderMinutesBefore = 30,
    this.remindAt,
    this.calendarSynced = false,
    this.createdAt,
    this.updatedAt,
  }) : rawPlatform = rawPlatform ?? '';

  bool get isManual => source == 'manual';

  String get platformName => switch (platform) {
        ContestPlatform.codeforces => 'Codeforces',
        ContestPlatform.leetcode => 'LeetCode',
        ContestPlatform.codechef => 'CodeChef',
        ContestPlatform.atcoder => 'AtCoder',
        ContestPlatform.custom =>
          rawPlatform.isNotEmpty ? _capitalize(rawPlatform) : 'Custom',
      };

  Color get platformColor => switch (platform) {
        ContestPlatform.codeforces => const Color(0xFF1F8ACB),
        ContestPlatform.leetcode => const Color(0xFFFFA116),
        ContestPlatform.codechef => const Color(0xFF7C4D3B),
        ContestPlatform.atcoder => const Color(0xFF334155),
        ContestPlatform.custom => const Color(0xFF4F46E5),
      };

  String get durationLabel {
    final hours = duration.inHours;
    final mins = duration.inMinutes % 60;
    if (hours > 0 && mins > 0) return '${hours}h ${mins}m';
    if (hours > 0) return '${hours}h';
    if (mins > 0) return '${mins}m';
    return 'TBD';
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  static ContestStatus computeStatus({
    required DateTime startTime,
    DateTime? endTime,
    Duration? duration,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final effectiveEnd = endTime ??
        (duration != null && duration.inSeconds > 0
            ? startTime.add(duration)
            : null);

    if (current.isBefore(startTime)) {
      return ContestStatus.upcoming;
    }
    if (effectiveEnd != null && current.isAfter(effectiveEnd)) {
      return ContestStatus.past;
    }
    if (effectiveEnd == null && current.difference(startTime).inHours >= 3) {
      return ContestStatus.past;
    }
    return ContestStatus.live;
  }

  factory ContestModel.fromJson(Map<String, dynamic> json) {
    final rawPlat = (json['platform'] as String? ?? 'custom').trim();
    final platform = ContestPlatformX.fromApi(rawPlat);
    final startRaw = json['start_time']?.toString() ?? '';
    final startTime = (DateTime.tryParse(startRaw) ?? DateTime.now()).toLocal();
    final endRaw = json['end_time']?.toString();
    final endTime = endRaw != null ? DateTime.tryParse(endRaw)?.toLocal() : null;
    final durationSeconds = (json['duration_seconds'] as num?)?.toInt() ?? 0;
    final duration = durationSeconds > 0
        ? Duration(seconds: durationSeconds)
        : (endTime != null && endTime.isAfter(startTime)
            ? endTime.difference(startTime)
            : Duration.zero);
    final source = (json['source'] as String? ?? 'fetched').toLowerCase();
    final remindAtRaw = json['remind_at']?.toString();
    final remindAt =
        remindAtRaw != null ? DateTime.tryParse(remindAtRaw)?.toLocal() : null;
    final remindMins = (json['remind_before_minutes'] as num?)?.toInt() ?? 30;
    final hasReminder = json['has_reminder'] as bool? ?? false;

    return ContestModel(
      id: json['id'] as String? ?? '',
      externalId: json['external_id'] as String?,
      title: json['name'] as String? ?? json['title'] as String? ?? '',
      platform: platform,
      rawPlatform: rawPlat,
      url: json['url'] as String? ?? '',
      startTime: startTime,
      endTime: endTime,
      duration: duration,
      status: computeStatus(
        startTime: startTime,
        endTime: endTime,
        duration: duration,
      ),
      source: source,
      createdBy: json['created_by'] as String?,
      divisionTag: source == 'manual' ? 'Manual' : 'Synced',
      isScheduled: hasReminder,
      reminderMinutesBefore: remindMins,
      remindAt: remindAt,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())?.toLocal()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (externalId != null) 'external_id': externalId,
      'name': title,
      'platform': rawPlatform.isNotEmpty ? rawPlatform : platform.apiValue,
      'url': url,
      'start_time': startTime.toUtc().toIso8601String(),
      if (endTime != null) 'end_time': endTime!.toUtc().toIso8601String(),
      'duration_seconds': duration.inSeconds,
      'source': source,
      if (createdBy != null) 'created_by': createdBy,
      'has_reminder': isScheduled,
      if (isScheduled) 'remind_before_minutes': reminderMinutesBefore,
      if (remindAt != null) 'remind_at': remindAt!.toUtc().toIso8601String(),
    };
  }

  ContestModel copyWith({
    String? id,
    String? externalId,
    String? title,
    ContestPlatform? platform,
    String? rawPlatform,
    String? url,
    DateTime? startTime,
    DateTime? endTime,
    Duration? duration,
    ContestStatus? status,
    String? source,
    String? createdBy,
    String? divisionTag,
    int? participants,
    bool? isScheduled,
    int? reminderMinutesBefore,
    DateTime? remindAt,
    bool clearRemindAt = false,
    bool? calendarSynced,
  }) {
    return ContestModel(
      id: id ?? this.id,
      externalId: externalId ?? this.externalId,
      title: title ?? this.title,
      platform: platform ?? this.platform,
      rawPlatform: rawPlatform ?? this.rawPlatform,
      url: url ?? this.url,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      source: source ?? this.source,
      createdBy: createdBy ?? this.createdBy,
      divisionTag: divisionTag ?? this.divisionTag,
      participants: participants ?? this.participants,
      isScheduled: isScheduled ?? this.isScheduled,
      reminderMinutesBefore: reminderMinutesBefore ?? this.reminderMinutesBefore,
      remindAt: clearRemindAt ? null : (remindAt ?? this.remindAt),
      calendarSynced: calendarSynced ?? this.calendarSynced,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class ContestReminderModel {
  final String id;
  final String contestId;
  final int remindBeforeMinutes;
  final DateTime remindAt;
  final bool notified;
  final DateTime? notifiedAt;
  final ContestModel contest;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ContestReminderModel({
    required this.id,
    required this.contestId,
    required this.remindBeforeMinutes,
    required this.remindAt,
    required this.notified,
    this.notifiedAt,
    required this.contest,
    this.createdAt,
    this.updatedAt,
  });

  factory ContestReminderModel.fromJson(Map<String, dynamic> json) {
    final remindAtRaw = json['remind_at']?.toString() ?? '';
    final notifiedAtRaw = json['notified_at']?.toString();
    final contestMap = json['contest'] as Map<String, dynamic>? ?? {};

    return ContestReminderModel(
      id: json['id'] as String? ?? '',
      contestId: json['contest_id'] as String? ?? '',
      remindBeforeMinutes:
          (json['remind_before_minutes'] as num?)?.toInt() ?? 30,
      remindAt: (DateTime.tryParse(remindAtRaw) ?? DateTime.now()).toLocal(),
      notified: json['notified'] as bool? ?? false,
      notifiedAt: notifiedAtRaw != null
          ? DateTime.tryParse(notifiedAtRaw)?.toLocal()
          : null,
      contest: ContestModel.fromJson(contestMap),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())?.toLocal()
          : null,
    );
  }

  ContestReminderModel copyWith({
    bool? notified,
    DateTime? notifiedAt,
  }) {
    return ContestReminderModel(
      id: id,
      contestId: contestId,
      remindBeforeMinutes: remindBeforeMinutes,
      remindAt: remindAt,
      notified: notified ?? this.notified,
      notifiedAt: notifiedAt ?? this.notifiedAt,
      contest: contest,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class PlatformSyncResult {
  final String platform;
  final int fetched;
  final int upserted;
  final String? error;

  const PlatformSyncResult({
    required this.platform,
    required this.fetched,
    required this.upserted,
    this.error,
  });

  bool get hasError => error != null && error!.isNotEmpty;

  factory PlatformSyncResult.fromJson(Map<String, dynamic> json) {
    return PlatformSyncResult(
      platform: json['platform'] as String? ?? '',
      fetched: (json['fetched'] as num?)?.toInt() ?? 0,
      upserted: (json['upserted'] as num?)?.toInt() ?? 0,
      error: json['error'] as String?,
    );
  }
}

class ContestSyncResponse {
  final DateTime syncedAt;
  final int total;
  final List<PlatformSyncResult> results;

  const ContestSyncResponse({
    required this.syncedAt,
    required this.total,
    required this.results,
  });

  int get failedPlatforms => results.where((r) => r.hasError).length;

  factory ContestSyncResponse.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'] as List<dynamic>? ?? [];
    return ContestSyncResponse(
      syncedAt:
          (DateTime.tryParse(json['synced_at']?.toString() ?? '') ??
                  DateTime.now())
              .toLocal(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      results: rawResults
          .whereType<Map<String, dynamic>>()
          .map(PlatformSyncResult.fromJson)
          .toList(),
    );
  }
}
