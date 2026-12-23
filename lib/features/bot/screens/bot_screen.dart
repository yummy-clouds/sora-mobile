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
  final _designPromptCtrl = TextEditingController();
  final _emailDraftCtrl = TextEditingController();
  final _resumeRoleCtrl = TextEditingController(text: 'Frontend / Full-Stack Engineer');
  final _resumeBulletCtrl = TextEditingController();
  final _chatCtrl = TextEditingController();

  @override
  void dispose() {
    _designPromptCtrl.dispose();
    _emailDraftCtrl.dispose();
    _resumeRoleCtrl.dispose();
    _resumeBulletCtrl.dispose();
    _chatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(botModeProvider);
    final botState = ref.watch(botProvider);

    return Scaffold(
      body: Column(
        children: [
          // Header banner + Mode Tabs
          Container(
            color: Colors.white,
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
                          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sora AI Studio',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Design decisions, email & resume polish with LLM',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'LLM Ready',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _ModeChip(
                        label: 'Design Decisions',
                        icon: Icons.architecture_rounded,
                        selected: mode == BotMode.designDecisions,
                        onTap: () => ref.read(botModeProvider.notifier).state =
                            BotMode.designDecisions,
                      ),
                      const SizedBox(width: 8),
                      _ModeChip(
                        label: 'Email Polish',
                        icon: Icons.mark_email_read_outlined,
                        selected: mode == BotMode.emailPolish,
                        onTap: () => ref.read(botModeProvider.notifier).state =
                            BotMode.emailPolish,
                      ),
                      const SizedBox(width: 8),
                      _ModeChip(
                        label: 'Resume Polish',
                        icon: Icons.description_outlined,
                        selected: mode == BotMode.resumePolish,
                        onTap: () => ref.read(botModeProvider.notifier).state =
                            BotMode.resumePolish,
                      ),
                      const SizedBox(width: 8),
                      _ModeChip(
                        label: 'Chat',
                        icon: Icons.chat_bubble_outline_rounded,
                        selected: mode == BotMode.chat,
                        onTap: () =>
                            ref.read(botModeProvider.notifier).state = BotMode.chat,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Active Workspace Body
          Expanded(
            child: switch (mode) {
              BotMode.designDecisions => _buildDesignDecisions(botState.designResult),
              BotMode.emailPolish => _buildEmailPolish(botState.emailResult),
              BotMode.resumePolish => _buildResumePolish(botState.resumeResult),
              BotMode.chat => _buildChat(botState.chatMessages),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDesignDecisions(DesignDecisionResult result) {
    final quickScenarios = [
      'REST vs GraphQL for mobile feed',
      'Redis cache vs Postgres materialized views',
      'Monorepo vs polyrepo for Flutter + Go',
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ask for an Architecture Decision',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _designPromptCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Should I use WebSockets or SSE for build logs?',
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: quickScenarios
                      .map(
                        (q) => ActionChip(
                          label: Text(q, style: const TextStyle(fontSize: 11)),
                          onPressed: () {
                            _designPromptCtrl.text = q;
                            ref.read(botProvider.notifier).generateDesignDecision(q);
                          },
                          backgroundColor: AppTheme.backgroundColor,
                          side: const BorderSide(color: AppTheme.borderColor),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    ref
                        .read(botProvider.notifier)
                        .generateDesignDecision(_designPromptCtrl.text);
                  },
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text('Generate ADR'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Structured ADR Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'RECOMMENDED ADR',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: '${result.title}\n\n${result.summary}'),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('ADR copied')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  result.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Text(
                    result.recommendation,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF065F46),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  result.summary,
                  style: const TextStyle(fontSize: 13.5, height: 1.45),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Pros',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Color(0xFF059669),
                  ),
                ),
                const SizedBox(height: 6),
                ...result.pros.map((p) => _BulletLine(text: p, color: AppTheme.successColor)),
                const SizedBox(height: 10),
                const Text(
                  'Trade-offs',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Color(0xFFD97706),
                  ),
                ),
                const SizedBox(height: 6),
                ...result.tradeoffs
                    .map((t) => _BulletLine(text: t, color: AppTheme.warningColor)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: result.stack
                      .map(
                        (s) => Chip(
                          label: Text(s, style: const TextStyle(fontSize: 11.5)),
                          backgroundColor: AppTheme.backgroundColor,
                          side: const BorderSide(color: AppTheme.borderColor),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailPolish(EmailPolishResult result) {
    final activeTone = ref.watch(emailToneProvider);
    final tones = ['Professional', 'Friendly', 'Concise', 'Follow-up'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Draft & Tone',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: tones.map((tone) {
                    final selected = activeTone == tone;
                    return ChoiceChip(
                      label: Text(tone),
                      selected: selected,
                      onSelected: (_) => ref.read(emailToneProvider.notifier).state = tone,
                      selectedColor: AppTheme.primaryColor,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppTheme.textPrimary,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _emailDraftCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Paste a rough email draft to rewrite with AI...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(botProvider.notifier).polishEmail(
                          draft: _emailDraftCtrl.text,
                          tone: activeTone,
                        );
                  },
                  icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                  label: Text('Polish Email ($activeTone)'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'POLISHED • ${result.tone.toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: 'Subject: ${result.subject}\n\n${result.body}'),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Polished email copied')),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('Copy'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Subject: ${result.subject}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const Divider(height: 18),
                Text(
                  result.body,
                  style: const TextStyle(fontSize: 13.5, height: 1.5),
                ),
                const SizedBox(height: 14),
                const Text(
                  'What improved',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
                const SizedBox(height: 6),
                ...result.improvements
                    .map((item) => _BulletLine(text: item, color: AppTheme.primaryColor)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResumePolish(ResumePolishResult result) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // ATS Score Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF312E81)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: result.atsScore / 100,
                      strokeWidth: 7,
                      backgroundColor: Colors.white24,
                      color: const Color(0xFF34D399),
                    ),
                    Center(
                      child: Text(
                        '${result.atsScore}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ATS Match Score',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      result.targetRole,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: result.missingKeywords
                          .map(
                            (k) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '+ $k',
                                style: const TextStyle(
                                  color: Color(0xFFFDE68A),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Rewrite Input
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Polish a Resume Bullet',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _resumeRoleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Target Role',
                    prefixIcon: Icon(Icons.work_outline),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _resumeBulletCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Original Bullet',
                    hintText: 'Worked on backend API for contest reminders',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(botProvider.notifier).polishResume(
                          role: _resumeRoleCtrl.text,
                          bullet: _resumeBulletCtrl.text,
                        );
                    _resumeBulletCtrl.clear();
                  },
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text('Rewrite with Impact Metrics'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        const Text(
          'Before vs After Rewrites',
          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ...result.rewrites.map(
          (rw) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'BEFORE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      rw.before,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const Divider(height: 18),
                    const Text(
                      'IMPROVED',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.successColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      rw.after,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            rw.impactNote,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.copy, size: 16),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: rw.after));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Bullet copied')),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChat(List<BotMessage> messages) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: messages.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final msg = messages[i];
              return Align(
                alignment:
                    msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 320),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: msg.isUser ? AppTheme.primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: msg.isUser
                        ? null
                        : Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        msg.text,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.4,
                          color: msg.isUser ? Colors.white : AppTheme.textPrimary,
                        ),
                      ),
                      if (msg.bulletHighlights.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        ...msg.bulletHighlights.map(
                          (b) => _BulletLine(
                            text: b,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        msg.timestamp,
                        style: TextStyle(
                          fontSize: 10,
                          color: msg.isUser
                              ? Colors.white70
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Ask Sora AI anything...',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (val) {
                      ref.read(botProvider.notifier).sendChatMessage(val);
                      _chatCtrl.clear();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                  ),
                  onPressed: () {
                    ref
                        .read(botProvider.notifier)
                        .sendChatMessage(_chatCtrl.text);
                    _chatCtrl.clear();
                  },
                  icon: const Icon(Icons.send_rounded, size: 18),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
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
            color: selected ? AppTheme.primaryColor : AppTheme.borderColor,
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
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  final String text;
  final Color color;

  const _BulletLine({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
