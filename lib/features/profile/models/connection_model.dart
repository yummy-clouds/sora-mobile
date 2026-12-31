import 'package:flutter/material.dart';
import '../../../core/constants/api_constants.dart';

enum ConnectionCategory { github, coding, linkedin, email }

class ConnectionItem {
  final String id;
  final String name;
  final String handle;
  final String subtitle;
  final ConnectionCategory category;
  final Color accentColor;
  final IconData icon;
  final bool isConnected;
  final String statLabel;

  const ConnectionItem({
    required this.id,
    required this.name,
    required this.handle,
    required this.subtitle,
    required this.category,
    required this.accentColor,
    required this.icon,
    required this.isConnected,
    this.statLabel = '',
  });

  ConnectionItem copyWith({
    bool? isConnected,
    String? handle,
  }) {
    return ConnectionItem(
      id: id,
      name: name,
      handle: handle ?? this.handle,
      subtitle: subtitle,
      category: category,
      accentColor: accentColor,
      icon: icon,
      isConnected: isConnected ?? this.isConnected,
      statLabel: statLabel,
    );
  }
}

class UserSummaryModel {
  final String userId;
  final String username;
  final String fullName;
  final String bio;
  final String avatarUrl;
  final bool isFollowing;

  const UserSummaryModel({
    required this.userId,
    required this.username,
    required this.fullName,
    this.bio = '',
    this.avatarUrl = '',
    this.isFollowing = false,
  });

  String get resolvedAvatarUrl => ApiConstants.resolveMediaUrl(avatarUrl);

  String get displayName => fullName.isNotEmpty ? fullName : username;

  factory UserSummaryModel.fromJson(Map<String, dynamic> json) {
    return UserSummaryModel(
      userId: json['user_id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? '',
      isFollowing: json['is_following'] as bool? ?? false,
    );
  }

  UserSummaryModel copyWith({bool? isFollowing}) {
    return UserSummaryModel(
      userId: userId,
      username: username,
      fullName: fullName,
      bio: bio,
      avatarUrl: avatarUrl,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}

class NetworkConnectionModel {
  final String id;
  final String status; // pending | accepted | rejected
  final String direction; // sent | received
  final UserSummaryModel user;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const NetworkConnectionModel({
    required this.id,
    required this.status,
    required this.direction,
    required this.user,
    this.createdAt,
    this.updatedAt,
  });

  factory NetworkConnectionModel.fromJson(Map<String, dynamic> json) {
    final userRaw = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : <String, dynamic>{};
    return NetworkConnectionModel(
      id: json['id'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      direction: json['direction'] as String? ?? '',
      user: UserSummaryModel.fromJson(userRaw),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }
}
