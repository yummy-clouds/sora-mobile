import '../../../core/constants/api_constants.dart';
import 'social_link_model.dart';

class ProfileModel {
  final String id;
  final String userId;
  final String username;
  final String fullName;
  final String bio;
  final String avatarUrl;
  final String bannerUrl;
  final String location;
  final String website;
  final int followersCount;
  final int followingCount;
  final int connectionsCount;
  final bool isFollowing;
  final bool isFollowedBy;
  final String connectionStatus; // none | pending_sent | pending_received | connected
  final String? connectionId;
  final List<SocialLinkModel> socialLinks;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ProfileModel({
    required this.id,
    required this.userId,
    required this.username,
    required this.fullName,
    required this.bio,
    required this.avatarUrl,
    this.bannerUrl = '',
    required this.location,
    required this.website,
    this.followersCount = 0,
    this.followingCount = 0,
    this.connectionsCount = 0,
    this.isFollowing = false,
    this.isFollowedBy = false,
    this.connectionStatus = 'none',
    this.connectionId,
    required this.socialLinks,
    this.createdAt,
    this.updatedAt,
  });

  String get resolvedAvatarUrl => ApiConstants.resolveMediaUrl(avatarUrl);
  String get resolvedBannerUrl => ApiConstants.resolveMediaUrl(bannerUrl);

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final socialsRaw = json['social_links'] as List<dynamic>? ?? [];
    final links = socialsRaw
        .map((item) => SocialLinkModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return ProfileModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? '',
      bannerUrl: json['banner_url'] as String? ?? '',
      location: json['location'] as String? ?? '',
      website: json['website'] as String? ?? '',
      followersCount: (json['followers_count'] as num?)?.toInt() ?? 0,
      followingCount: (json['following_count'] as num?)?.toInt() ?? 0,
      connectionsCount: (json['connections_count'] as num?)?.toInt() ?? 0,
      isFollowing: json['is_following'] as bool? ?? false,
      isFollowedBy: json['is_followed_by'] as bool? ?? false,
      connectionStatus: json['connection_status'] as String? ?? 'none',
      connectionId: json['connection_id'] as String?,
      socialLinks: links,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'username': username,
      'full_name': fullName,
      'bio': bio,
      'avatar_url': avatarUrl,
      'banner_url': bannerUrl,
      'location': location,
      'website': website,
      'followers_count': followersCount,
      'following_count': followingCount,
      'connections_count': connectionsCount,
      'is_following': isFollowing,
      'is_followed_by': isFollowedBy,
      'connection_status': connectionStatus,
      if (connectionId != null) 'connection_id': connectionId,
      'social_links': socialLinks.map((l) => l.toJson()).toList(),
    };
  }

  ProfileModel copyWith({
    String? id,
    String? userId,
    String? username,
    String? fullName,
    String? bio,
    String? avatarUrl,
    String? bannerUrl,
    String? location,
    String? website,
    int? followersCount,
    int? followingCount,
    int? connectionsCount,
    bool? isFollowing,
    bool? isFollowedBy,
    String? connectionStatus,
    String? connectionId,
    bool clearConnectionId = false,
    List<SocialLinkModel>? socialLinks,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      location: location ?? this.location,
      website: website ?? this.website,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      connectionsCount: connectionsCount ?? this.connectionsCount,
      isFollowing: isFollowing ?? this.isFollowing,
      isFollowedBy: isFollowedBy ?? this.isFollowedBy,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      connectionId: clearConnectionId ? null : (connectionId ?? this.connectionId),
      socialLinks: socialLinks ?? this.socialLinks,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
