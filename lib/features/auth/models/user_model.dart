import '../../profile/models/profile_model.dart';

class UserModel {
  final String id;
  final String email;
  final ProfileModel? profile;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.email,
    this.profile,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      profile: json['profile'] != null
          ? ProfileModel.fromJson(json['profile'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'profile': profile?.toJson(),
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
