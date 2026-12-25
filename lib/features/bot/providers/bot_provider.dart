import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../model/bot_model.dart';

class BotState {
  final AiTopic selectedTopic;
  final AiConversationModel? activeConversation;
  final List<AiMessageModel> messages;
  final List<AiConversationModel> conversations;
  final int totalConversations;
  final bool isSending;
  final bool isLoadingConversations;
  final bool isLoadingMessages;
  final String? error;

  const BotState({
    this.selectedTopic = AiTopic.systemDesign,
    this.activeConversation,
    this.messages = const [],
    this.conversations = const [],
    this.totalConversations = 0,
    this.isSending = false,
    this.isLoadingConversations = false,
    this.isLoadingMessages = false,
    this.error,
  });

  BotState copyWith({
    AiTopic? selectedTopic,
    AiConversationModel? activeConversation,
    bool clearActiveConversation = false,
    List<AiMessageModel>? messages,
    List<AiConversationModel>? conversations,
    int? totalConversations,
    bool? isSending,
    bool? isLoadingConversations,
    bool? isLoadingMessages,
    String? error,
    bool clearError = false,
  }) {
    return BotState(
      selectedTopic: selectedTopic ?? this.selectedTopic,
      activeConversation: clearActiveConversation
          ? null
          : (activeConversation ?? this.activeConversation),
      messages: messages ?? this.messages,
      conversations: conversations ?? this.conversations,
      totalConversations: totalConversations ?? this.totalConversations,
      isSending: isSending ?? this.isSending,
      isLoadingConversations:
          isLoadingConversations ?? this.isLoadingConversations,
      isLoadingMessages: isLoadingMessages ?? this.isLoadingMessages,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class BotNotifier extends StateNotifier<BotState> {
  final ApiClient _apiClient;
  final bool _isDemo;
  final bool _isAuthenticated;

  BotNotifier(
    this._apiClient, {
    this._isDemo = false,
    this._isAuthenticated = false,
  }) : super(const BotState()) {
    if (_isDemo) {
      _loadDemoData();
    } else if (_isAuthenticated) {
      fetchConversations();
    }
  }

  void _loadDemoData() {
    final now = DateTime.now();
    final conv = AiConversationModel(
      id: 'demo-conv-1',
      title: 'SQLite vs Postgres for contest reminders',
      topic: AiTopic.systemDesign,
      createdAt: now.subtract(const Duration(minutes: 10)),
      updatedAt: now.subtract(const Duration(minutes: 2)),
    );
    state = state.copyWith(
      selectedTopic: AiTopic.systemDesign,
      activeConversation: conv,
      conversations: [conv],
      totalConversations: 1,
      messages: [
        AiMessageModel(
          id: 'dm-1',
          conversationId: conv.id,
          role: 'user',
          content:
              'Should I use SQLite or Postgres for my contest reminder scheduler?',
          createdAt: now.subtract(const Duration(minutes: 5)),
        ),
        AiMessageModel(
          id: 'dm-2',
          conversationId: conv.id,
          role: 'assistant',
          content:
              'Go with Postgres if multiple workers schedule and trigger reminders concurrently; SQLite shines for single-node prototypes or local mobile caching.\n\n'
              '- Use advisory locks or SKIP LOCKED in Postgres for safe cron polling.\n'
              '- Cache upcoming contests locally in Flutter for instant offline display.',
          model: 'openai/gpt-oss-20b',
          createdAt: now.subtract(const Duration(minutes: 4)),
        ),
      ],
    );
  }

  void selectTopic(AiTopic topic) {
    if (state.selectedTopic == topic) return;
    // When switching topics without an active conversation, keep it fresh.
    if (state.activeConversation != null &&
        state.activeConversation!.topic != topic) {
      state = state.copyWith(
        selectedTopic: topic,
        clearActiveConversation: true,
        messages: const [],
        clearError: true,
      );
    } else {
      state = state.copyWith(selectedTopic: topic, clearError: true);
    }
  }

  void startNewChat({AiTopic? topic}) {
    state = state.copyWith(
      selectedTopic: topic ?? state.selectedTopic,
      clearActiveConversation: true,
      messages: const [],
      clearError: true,
    );
  }

  /// GET /api/v1/ai/conversations (auth)
  Future<void> fetchConversations({int limit = 20, int offset = 0}) async {
    if (_isDemo) {
      return;
    }
    if (!_isAuthenticated) {
      state = state.copyWith(
        conversations: const [],
        totalConversations: 0,
        isLoadingConversations: false,
      );
      return;
    }

    state = state.copyWith(isLoadingConversations: true, clearError: true);
    try {
      final response = await _apiClient.get(
        ApiConstants.aiConversations,
        queryParameters: {'limit': limit, 'offset': offset},
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final rawList = data['conversations'] as List<dynamic>? ?? [];
        final conversations = rawList
            .whereType<Map<String, dynamic>>()
            .map(AiConversationModel.fromJson)
            .toList();
        final total =
            (data['total'] as num?)?.toInt() ?? conversations.length;
        state = state.copyWith(
          conversations: conversations,
          totalConversations: total,
          isLoadingConversations: false,
        );
      } else {
        state = state.copyWith(
          isLoadingConversations: false,
          error: 'Failed to load conversations',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoadingConversations: false,
        error: ApiClient.getErrorMessage(e),
      );
    }
  }

  /// GET /api/v1/ai/conversations/:id (auth)
  Future<String?> loadConversation(String conversationId) async {
    if (_isDemo) {
      return null;
    }

    state = state.copyWith(isLoadingMessages: true, clearError: true);
    try {
      final response = await _apiClient.get(
        ApiConstants.aiConversationById(conversationId),
      );
      if (response.statusCode == 200) {
        final detail = AiConversationDetail.fromJson(
          response.data as Map<String, dynamic>,
        );
        state = state.copyWith(
          selectedTopic: detail.conversation.topic,
          activeConversation: detail.conversation,
          messages: detail.messages,
          isLoadingMessages: false,
        );
        return null;
      }
      final msg = 'Failed to load conversation';
      state = state.copyWith(isLoadingMessages: false, error: msg);
      return msg;
    } catch (e) {
      final msg = ApiClient.getErrorMessage(e);
      state = state.copyWith(isLoadingMessages: false, error: msg);
      return msg;
    }
  }

  /// POST /api/v1/ai/chat (auth)
  Future<String?> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) return null;
    if (text.length > 4000) {
      const msg = 'Message must be 4000 characters or fewer';
      state = state.copyWith(error: msg);
      return msg;
    }

    if (_isDemo) {
      final now = DateTime.now();
      final conv = state.activeConversation ??
          AiConversationModel(
            id: 'demo-conv-${now.millisecondsSinceEpoch}',
            title: text.length > 60 ? '${text.substring(0, 59)}…' : text,
            topic: state.selectedTopic,
            createdAt: now,
            updatedAt: now,
          );
      final userMsg = AiMessageModel(
        id: 'du-${now.millisecondsSinceEpoch}',
        conversationId: conv.id,
        role: 'user',
        content: text,
        createdAt: now,
      );
      final aiMsg = AiMessageModel(
        id: 'da-${now.millisecondsSinceEpoch + 1}',
        conversationId: conv.id,
        role: 'assistant',
        content:
            '(Demo mode) Connect to the backend with GROQ_API_KEY configured to get live ${state.selectedTopic.label} guidance for: "$text".',
        model: 'demo',
        createdAt: now,
      );
      final updatedConvs = [
        conv,
        ...state.conversations.where((c) => c.id != conv.id),
      ];
      state = state.copyWith(
        activeConversation: conv,
        messages: [...state.messages, userMsg, aiMsg],
        conversations: updatedConvs,
        totalConversations: updatedConvs.length,
        clearError: true,
      );
      return null;
    }

    // Optimistic user bubble while waiting for Groq
    final tempId = 'temp-${DateTime.now().millisecondsSinceEpoch}';
    final optimisticMsg = AiMessageModel(
      id: tempId,
      conversationId: state.activeConversation?.id ?? '',
      role: 'user',
      content: text,
      createdAt: DateTime.now(),
    );

    final previousMessages = state.messages;
    state = state.copyWith(
      messages: [...previousMessages, optimisticMsg],
      isSending: true,
      clearError: true,
    );

    try {
      final body = <String, dynamic>{
        'message': text,
        if (state.activeConversation != null)
          'conversation_id': state.activeConversation!.id
        else
          'topic': state.selectedTopic.apiValue,
      };

      final response = await _apiClient.post(
        ApiConstants.aiChat,
        data: body,
        options: Options(receiveTimeout: const Duration(seconds: 45)),
      );

      if (response.statusCode == 200) {
        final chatRes = AiChatResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
        final updatedConvs = [
          chatRes.conversation,
          ...state.conversations.where((c) => c.id != chatRes.conversation.id),
        ];
        state = state.copyWith(
          activeConversation: chatRes.conversation,
          selectedTopic: chatRes.conversation.topic,
          messages: [
            ...previousMessages,
            chatRes.userMessage,
            chatRes.assistantMessage,
          ],
          conversations: updatedConvs,
          totalConversations: updatedConvs.length > state.totalConversations
              ? updatedConvs.length
              : state.totalConversations,
          isSending: false,
          clearError: true,
        );
        return null;
      }

      const msg = 'Failed to get AI response';
      state = state.copyWith(
        messages: previousMessages,
        isSending: false,
        error: msg,
      );
      return msg;
    } catch (e) {
      // Backend only persists after Groq succeeds, so roll back optimistic bubble
      final msg = ApiClient.getErrorMessage(e);
      state = state.copyWith(
        messages: previousMessages,
        isSending: false,
        error: msg,
      );
      return msg;
    }
  }

  /// DELETE /api/v1/ai/conversations/:id (auth)
  Future<String?> deleteConversation(String conversationId) async {
    if (_isDemo) {
      final updated =
          state.conversations.where((c) => c.id != conversationId).toList();
      final isActive = state.activeConversation?.id == conversationId;
      state = state.copyWith(
        conversations: updated,
        totalConversations: updated.length,
        clearActiveConversation: isActive,
        messages: isActive ? const [] : state.messages,
      );
      return null;
    }

    try {
      final response = await _apiClient.delete(
        ApiConstants.aiConversationById(conversationId),
      );
      if (response.statusCode == 200) {
        final updated =
            state.conversations.where((c) => c.id != conversationId).toList();
        final isActive = state.activeConversation?.id == conversationId;
        state = state.copyWith(
          conversations: updated,
          totalConversations:
              state.totalConversations > 0 ? state.totalConversations - 1 : 0,
          clearActiveConversation: isActive,
          messages: isActive ? const [] : state.messages,
        );
        return null;
      }
      return 'Failed to delete conversation';
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }
}

final botProvider = StateNotifierProvider<BotNotifier, BotState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final isDemo = ref.watch(demoModeProvider);
  final token = ref.watch(authProvider.select((s) => s.token));
  return BotNotifier(
    apiClient,
    isDemo: isDemo,
    isAuthenticated: token != null && token.isNotEmpty,
  );
});
