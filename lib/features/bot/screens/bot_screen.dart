import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../model/bot_model.dart';
import '../providers/bot_provider.dart';

class BotScreen extends ConsumerStatefulWidget {
  const BotScreen({super.key});

  @override
  ConsumerState<BotScreen> createState() => _BotScreenState();
}

class _BotScreenState extends ConsumerState<BotScreen> {
  final _chatCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _chatCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorColor : null,
      ),
    );
  }

  Future<void> _send([String? overrideText]) async {
    final text = (overrideText ?? _chatCtrl.text).trim();
    if (text.isEmpty) return;
    if (overrideText == null) _chatCtrl.clear();
    _scrollToBottom();
    final err = await ref.read(botProvider.notifier).sendMessage(text);
    if (!mounted) return;
    if (err != null) {
      // Restore message into input on failure so user can retry easily.
      if (_chatCtrl.text.isEmpty) {
        _chatCtrl.text = text;
      }
      _showSnack(err, isError: true);
    } else {
      _scrollToBottom();
    }
  }

  void _openHistorySheet() {
    ref.read(botProvider.notifier).fetchConversations();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceColor,
      builder: (ctx) => Consumer(
        builder: (context, ref, _) {
          final botState = ref.watch(botProvider);
          final conversations = botState.conversations;
          return DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.35,
            maxChildSize: 0.9,
            expand: false,
            builder: (context, scrollCtrl) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppTheme.borderColor.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Text(
                          'Conversations',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () {
                            ref.read(botProvider.notifier).startNewChat();
                            Navigator.pop(ctx);
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('New Chat'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (botState.isLoadingConversations)
                      const Expanded(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (conversations.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text(
                            'No saved conversations yet.\nStart a chat to save it here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.separated(
                          controller: scrollCtrl,
                          itemCount: conversations.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final conv = conversations[i];
                            final isActive =
                                botState.activeConversation?.id == conv.id;
                            return Card(
                              color: isActive
                                  ? AppTheme.primarySoft
                                  : AppTheme.surfaceColor,
                              child: ListTile(
                                title: Text(
                                  conv.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  '${conv.topic.label} • ${_formatTime(conv.updatedAt)}',
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                                onTap: () async {
                                  Navigator.pop(ctx);
                                  final err = await ref
                                      .read(botProvider.notifier)
                                      .loadConversation(conv.id);
                                  if (err != null) {
                                    _showSnack(err, isError: true);
                                  } else {
                                    _scrollToBottom();
                                  }
                                },
                                trailing: IconButton(
                                  tooltip: 'Delete conversation',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                    color: AppTheme.errorColor,
                                  ),
                                  onPressed: () async {
                                    final err = await ref
                                        .read(botProvider.notifier)
                                        .deleteConversation(conv.id);
                                    if (err != null) {
                                      _showSnack(err, isError: true);
                                    }
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  List<String> _quickPromptsFor(AiTopic topic) {
    return switch (topic) {
      AiTopic.systemDesign => const [
          'REST vs GraphQL for mobile feed',
          'Redis cache vs Postgres materialized views',
          'Design a contest reminder scheduler',
        ],
      AiTopic.techStack => const [
          'Best free-tier stack for a SaaS MVP',
          'Flutter + Go vs React Native + Node',
          'Postgres vs MongoDB for a social app',
        ],
      AiTopic.general => const [
          'Polish a recruiter follow-up email',
          'Rewrite a backend API resume bullet',
          'Monorepo vs polyrepo for Flutter + Go',
        ],
    };
  }

  String _formatTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month} $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final botState = ref.watch(botProvider);
    final topic = botState.selectedTopic;

    return Scaffold(
      body: Column(
        children: [
          // Header banner + Topic selector
          Container(
            color: AppTheme.surfaceColor,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppTheme.primaryColor,
                            AppTheme.secondaryColor,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppTheme.borderColor,
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sora AI Assistant',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            botState.activeConversation?.title ??
                                'System design & tech stack via Groq',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'New chat',
                      visualDensity: VisualDensity.compact,
                      onPressed: botState.isSending
                          ? null
                          : () =>
                              ref.read(botProvider.notifier).startNewChat(),
                      icon: const Icon(Icons.edit_square, size: 20),
                    ),
                    IconButton(
                      tooltip: 'Conversation history',
                      visualDensity: VisualDensity.compact,
                      onPressed: _openHistorySheet,
                      icon: const Icon(Icons.history_rounded, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _TopicChip(
                        label: 'System Design',
                        icon: Icons.architecture_rounded,
                        selected: topic == AiTopic.systemDesign,
                        onTap: () => ref
                            .read(botProvider.notifier)
                            .selectTopic(AiTopic.systemDesign),
                      ),
                      const SizedBox(width: 8),
                      _TopicChip(
                        label: 'Tech Stack',
                        icon: Icons.layers_outlined,
                        selected: topic == AiTopic.techStack,
                        onTap: () => ref
                            .read(botProvider.notifier)
                            .selectTopic(AiTopic.techStack),
                      ),
                      const SizedBox(width: 8),
                      _TopicChip(
                        label: 'General Chat',
                        icon: Icons.chat_bubble_outline_rounded,
                        selected: topic == AiTopic.general,
                        onTap: () => ref
                            .read(botProvider.notifier)
                            .selectTopic(AiTopic.general),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Error banner
          if (botState.error != null)
            Container(
              width: double.infinity,
              color: AppTheme.errorSoft,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 16,
                    color: AppTheme.errorColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      botState.error!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.errorColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Messages area
          Expanded(
            child: botState.isLoadingMessages
                ? const Center(child: CircularProgressIndicator())
                : botState.messages.isEmpty
                    ? _buildEmptyState(topic)
                    : ListView.separated(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.all(16),
                        itemCount: botState.messages.length +
                            (botState.isSending ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          if (i >= botState.messages.length) {
                            return _buildThinkingBubble();
                          }
                          final msg = botState.messages[i];
                          return _MessageBubble(
                            message: msg,
                            timestamp: _formatTime(msg.createdAt),
                            onCopy: () {
                              Clipboard.setData(
                                ClipboardData(text: msg.content),
                              );
                              _showSnack('Copied message');
                            },
                          );
                        },
                      ),
          ),

          // Input bar
          Container(
            color: AppTheme.surfaceColor,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _chatCtrl,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 4000,
                      textInputAction: TextInputAction.send,
                      enabled: !botState.isSending,
                      decoration: InputDecoration(
                        hintText: 'Ask about ${topic.label.toLowerCase()}...',
                        counterText: '',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(44, 44),
                    ),
                    onPressed: botState.isSending ? null : _send,
                    icon: botState.isSending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AiTopic topic) {
    final prompts = _quickPromptsFor(topic);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.brutalBox(
              color: AppTheme.primarySoft,
              boxShadow: AppTheme.shadowSm,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppTheme.primaryColor,
              size: 28,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '${topic.label} Assistant',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Get concise architecture recommendations, trade-offs, and practical next steps.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 20),
        ...prompts.map(
          (p) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                dense: true,
                title: Text(
                  p,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppTheme.primaryColor,
                ),
                onTap: () => _send(p),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThinkingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderColor, width: 1.5),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text(
              'Thinking...',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final AiMessageModel message;
  final String timestamp;
  final VoidCallback onCopy;

  const _MessageBubble({
    required this.message,
    required this.timestamp,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isUser ? AppTheme.primaryColor : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.borderColor,
            width: isUser ? 1.5 : 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(
              message.content,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: isUser ? Colors.white : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timestamp,
                  style: TextStyle(
                    fontSize: 10,
                    color: isUser ? Colors.white70 : AppTheme.textSecondary,
                  ),
                ),
                if (!isUser && message.model.isNotEmpty) ...[
                  Text(
                    ' • ${message.model}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
                if (!isUser) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onCopy,
                    child: const Icon(
                      Icons.copy_rounded,
                      size: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TopicChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor : AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppTheme.borderColor,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? Colors.white : AppTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
