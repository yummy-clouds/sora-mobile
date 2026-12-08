class SocialLinkModel {
  final String platform;
  final String url;

  SocialLinkModel({
    required this.platform,
    required this.url,
  });

  factory SocialLinkModel.fromJson(Map<String, dynamic> json) {
    return SocialLinkModel(
      platform: json['platform'] as String? ?? '',
      url: json['url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'platform': platform,
      'url': url,
    };
  }

  SocialLinkModel copyWith({
    String? platform,
    String? url,
  }) {
    return SocialLinkModel(
      platform: platform ?? this.platform,
      url: url ?? this.url,
    );
  }
}
