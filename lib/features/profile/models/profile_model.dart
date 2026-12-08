import 'social_link_model.dart';

class ProfileModel {
  final String id;
  final String userId;
  final String username;
  final String fullName;
  final String bio;
  final String avatarUrl;
  final String location;
  final String website;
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
    required this.location,
    required this.website,
    required this.socialLinks,
    this.createdAt,
    this.updatedAt,
  });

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
      location: json['location'] as String? ?? '',
      website: json['website'] as String? ?? '',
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
      'location': location,
      'website': website,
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
    String? location,
    String? website,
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
      location: location ?? this.location,
      website: website ?? this.website,
      socialLinks: socialLinks ?? this.socialLinks,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
