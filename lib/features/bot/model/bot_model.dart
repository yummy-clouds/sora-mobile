enum AiTopic { general, systemDesign, techStack }

extension AiTopicX on AiTopic {
  String get apiValue => switch (this) {
        AiTopic.general => 'general',
        AiTopic.systemDesign => 'system_design',
        AiTopic.techStack => 'tech_stack',
      };

  String get label => switch (this) {
        AiTopic.general => 'General',
        AiTopic.systemDesign => 'System Design',
        AiTopic.techStack => 'Tech Stack',
      };

  static AiTopic fromApi(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'system_design':
        return AiTopic.systemDesign;
      case 'tech_stack':
        return AiTopic.techStack;
      default:
        return AiTopic.general;
    }
  }
}

class AiConversationModel {
  final String id;
  final String title;
  final AiTopic topic;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AiConversationModel({
    required this.id,
    required this.title,
    required this.topic,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AiConversationModel.fromJson(Map<String, dynamic> json) {
    return AiConversationModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'New Chat',
      topic: AiTopicX.fromApi(json['topic'] as String?),
      createdAt:
          (DateTime.tryParse(json['created_at']?.toString() ?? '') ??
                  DateTime.now())
              .toLocal(),
      updatedAt:
          (DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
                  DateTime.now())
              .toLocal(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'topic': topic.apiValue,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }
}

class AiMessageModel {
  final String id;
  final String conversationId;
  final String role;
  final String content;
  final String model;
  final int tokensUsed;
  final DateTime createdAt;

  const AiMessageModel({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    this.model = '',
    this.tokensUsed = 0,
    required this.createdAt,
  });

  bool get isUser => role == 'user';

  factory AiMessageModel.fromJson(Map<String, dynamic> json) {
    return AiMessageModel(
      id: json['id'] as String? ?? '',
      conversationId: json['conversation_id'] as String? ?? '',
      role: json['role'] as String? ?? 'assistant',
      content: json['content'] as String? ?? '',
      model: json['model'] as String? ?? '',
      tokensUsed: (json['tokens_used'] as num?)?.toInt() ?? 0,
      createdAt:
          (DateTime.tryParse(json['created_at']?.toString() ?? '') ??
                  DateTime.now())
              .toLocal(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'role': role,
      'content': content,
      if (model.isNotEmpty) 'model': model,
      if (tokensUsed > 0) 'tokens_used': tokensUsed,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }
}

class AiChatResponse {
  final AiConversationModel conversation;
  final AiMessageModel userMessage;
  final AiMessageModel assistantMessage;

  const AiChatResponse({
    required this.conversation,
    required this.userMessage,
    required this.assistantMessage,
  });

  factory AiChatResponse.fromJson(Map<String, dynamic> json) {
    return AiChatResponse(
      conversation: AiConversationModel.fromJson(
        json['conversation'] as Map<String, dynamic>? ?? {},
      ),
      userMessage: AiMessageModel.fromJson(
        json['user_message'] as Map<String, dynamic>? ?? {},
      ),
      assistantMessage: AiMessageModel.fromJson(
        json['assistant_message'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class AiConversationDetail {
  final AiConversationModel conversation;
  final List<AiMessageModel> messages;

  const AiConversationDetail({
    required this.conversation,
    required this.messages,
  });

  factory AiConversationDetail.fromJson(Map<String, dynamic> json) {
    final rawMsgs = json['messages'] as List<dynamic>? ?? [];
    return AiConversationDetail(
      conversation: AiConversationModel.fromJson(
        json['conversation'] as Map<String, dynamic>? ?? {},
      ),
      messages: rawMsgs
          .whereType<Map<String, dynamic>>()
          .map(AiMessageModel.fromJson)
          .toList(),
    );
  }
}
