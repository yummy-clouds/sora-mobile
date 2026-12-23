import 'package:flutter/material.dart';

enum ContestPlatform { codeforces, leetcode, codechef, atcoder, custom }

enum ContestStatus { live, upcoming, past }

class ContestModel {
  final String id;
  final String title;
  final ContestPlatform platform;
  final DateTime startTime;
  final Duration duration;
  final ContestStatus status;
  final String divisionTag;
  final int participants;
  final bool isScheduled;
  final int reminderMinutesBefore;
  final bool calendarSynced;

  const ContestModel({
    required this.id,
    required this.title,
    required this.platform,
    required this.startTime,
    required this.duration,
    required this.status,
    required this.divisionTag,
    this.participants = 0,
    this.isScheduled = false,
    this.reminderMinutesBefore = 30,
    this.calendarSynced = false,
  });

  String get platformName => switch (platform) {
        ContestPlatform.codeforces => 'Codeforces',
        ContestPlatform.leetcode => 'LeetCode',
        ContestPlatform.codechef => 'CodeChef',
        ContestPlatform.atcoder => 'AtCoder',
        ContestPlatform.custom => 'Custom',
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
    return '${mins}m';
  }

  ContestModel copyWith({
    bool? isScheduled,
    int? reminderMinutesBefore,
    bool? calendarSynced,
  }) {
    return ContestModel(
      id: id,
      title: title,
      platform: platform,
      startTime: startTime,
      duration: duration,
      status: status,
      divisionTag: divisionTag,
      participants: participants,
      isScheduled: isScheduled ?? this.isScheduled,
      reminderMinutesBefore: reminderMinutesBefore ?? this.reminderMinutesBefore,
      calendarSynced: calendarSynced ?? this.calendarSynced,
    );
  }
}
