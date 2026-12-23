import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/bot_model.dart';

final botModeProvider = StateProvider<BotMode>((ref) => BotMode.designDecisions);

final emailToneProvider = StateProvider<String>((ref) => 'Professional');

class BotWorkspaceState {
  final DesignDecisionResult designResult;
  final EmailPolishResult emailResult;
  final ResumePolishResult resumeResult;
  final List<BotMessage> chatMessages;
  final bool isGenerating;

  const BotWorkspaceState({
    required this.designResult,
    required this.emailResult,
    required this.resumeResult,
    required this.chatMessages,
    this.isGenerating = false,
  });

  BotWorkspaceState copyWith({
    DesignDecisionResult? designResult,
    EmailPolishResult? emailResult,
    ResumePolishResult? resumeResult,
    List<BotMessage>? chatMessages,
    bool? isGenerating,
  }) {
    return BotWorkspaceState(
      designResult: designResult ?? this.designResult,
      emailResult: emailResult ?? this.emailResult,
      resumeResult: resumeResult ?? this.resumeResult,
      chatMessages: chatMessages ?? this.chatMessages,
      isGenerating: isGenerating ?? this.isGenerating,
    );
  }
}

class BotNotifier extends StateNotifier<BotWorkspaceState> {
  BotNotifier() : super(_initialState);

  static const BotWorkspaceState _initialState = BotWorkspaceState(
    designResult: DesignDecisionResult(
      title: 'ADR-014: Static Edge Hosting for Portfolio Projects',
      recommendation: 'Next.js Static Export (output: "export") + CDN Cache',
      summary:
          'For student and developer portfolios with mostly read-heavy content, pre-rendering HTML at build time eliminates server cold starts and keeps hosting free while keeping SEO strong.',
      pros: [
        'Sub-50ms TTFB from global edge CDN nodes',
        'Zero runtime server crashes or scaling bills',
        'Predictable CI builds with React & Next.js presets',
      ],
      tradeoffs: [
        'No server-side API routes or request-time SSR',
        'Dynamic mutations must call external APIs directly',
        'Rebuild required when static content changes',
      ],
      stack: ['Next.js 15', 'Static Export', 'Edge CDN', 'GitHub Actions'],
    ),
    emailResult: EmailPolishResult(
      tone: 'Professional',
      subject: 'Application Follow-Up — Software Engineering Intern (Alex Rivera)',
      body:
          'Hi Sarah,\n\nI hope your week is going well. I wanted to briefly follow up on my application for the Software Engineering Intern role submitted last Tuesday.\n\nSince applying, I shipped a static Next.js algorithm visualizer (algo-visualizer.sora.app) that focuses on 60fps canvas rendering and step-by-step pathfinding debugging. I would love to bring that same product focus to your engineering team.\n\nPlease let me know if there is any additional information I can share. Thank you for your time!\n\nBest regards,\nAlex Rivera',
      improvements: [
        'Strengthened subject line with role and name',
        'Replaced generic check-in with concrete shipped proof',
        'Tightened closing paragraph for clarity and warmth',
      ],
    ),
    resumeResult: ResumePolishResult(
      targetRole: 'Software Engineer — Frontend / Full-Stack',
      atsScore: 86,
      matchedKeywords: ['React', 'Next.js', 'TypeScript', 'REST API', 'CI/CD', 'Git'],
      missingKeywords: ['Playwright', 'Web Accessibility', 'Telemetry'],
      rewrites: [
        ResumeBulletRewrite(
          before: 'Built a web app with React and deployed it online.',
          after:
              'Architected a static React SPA served via edge CDN, achieving 100 Lighthouse Performance and supporting 4.8K+ monthly active users.',
          impactNote: 'Added architecture verb + measurable metrics',
        ),
        ResumeBulletRewrite(
          before: 'Fixed bugs in the API and improved database speed.',
          after:
              'Optimized REST API endpoints and query indexing, reducing p95 response latency by 38% across peak contest scheduling traffic.',
          impactNote: 'Replaced vague phrasing with p95 latency impact',
        ),
      ],
    ),
    chatMessages: [
      BotMessage(
        id: 'bm-1',
        isUser: false,
        text:
            'Hi Alex! I am Sora AI. Pick a workflow above to generate Architecture Decision Records, polish recruiter emails, optimize your resume for ATS, or ask any engineering question right here.',
        timestamp: '10:00',
        bulletHighlights: [
          'Compare architecture trade-offs & ADRs',
          'Rewrite emails with tone control',
          'Score & polish resume bullets',
        ],
      ),
      BotMessage(
        id: 'bm-2',
        isUser: true,
        text: 'Should I use SQLite or Postgres for my contest reminder scheduler?',
        timestamp: '10:04',
      ),
      BotMessage(
        id: 'bm-3',
        isUser: false,
        text:
            'Go with Postgres if multiple workers schedule and trigger push reminders concurrently; SQLite shines for single-node prototypes or local mobile caching.',
        timestamp: '10:04',
        bulletHighlights: [
          'Use advisory locks / SKIP LOCKED in Postgres for safe cron polling',
          'Cache upcoming contests locally in Flutter for instant offline display',
        ],
      ),
    ],
  );

  void generateDesignDecision(String prompt) {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;

    state = state.copyWith(
      designResult: DesignDecisionResult(
        title: 'ADR: $trimmed',
        recommendation: 'Start Simple, Isolate Boundaries Early',
        summary:
            'Based on "$trimmed", prefer a modular monolith with clear interface contracts before introducing distributed services. Keep deployment static where possible for speed and reliability.',
        pros: [
          'Faster iteration with lower operational overhead',
          'Clear upgrade path if scale bottlenecks appear',
          'Easier end-to-end testing and debugging',
        ],
        tradeoffs: [
          'Requires discipline to keep module boundaries clean',
          'Single deployment unit until traffic justifies splitting',
        ],
        stack: ['Modular Architecture', 'Typed API', 'Automated CI', 'Metrics'],
      ),
    );
  }

  void polishEmail({required String draft, required String tone}) {
    final trimmed = draft.trim();
    if (trimmed.isEmpty) return;

    final greeting = tone == 'Friendly' ? 'Hey there,' : 'Hi Team,';
    final signoff = tone == 'Concise' ? 'Best,\nAlex' : 'Best regards,\nAlex Rivera';

    state = state.copyWith(
      emailResult: EmailPolishResult(
        tone: tone,
        subject: '[$tone] Polished Follow-Up — Sora Portfolio & Update',
        body: '$greeting\n\n$trimmed\n\nI would really appreciate your thoughts and am happy to share more context or hop on a quick call.\n\n$signoff',
        improvements: [
          'Adjusted opening & closing for "$tone" tone',
          'Improved readability with concise paragraph spacing',
          'Added a clear, low-friction call to action',
        ],
      ),
    );
  }

  void polishResume({required String role, required String bullet}) {
    final trimmed = bullet.trim();
    if (trimmed.isEmpty) return;

    final newRewrite = ResumeBulletRewrite(
      before: trimmed,
      after:
          'Engineered and delivered "$trimmed" with automated testing and performance profiling, improving user workflow efficiency by 30%.',
      impactNote: 'Elevated action verb + added quantified outcome',
    );

    state = state.copyWith(
      resumeResult: ResumePolishResult(
        targetRole: role.trim().isEmpty ? state.resumeResult.targetRole : role.trim(),
        atsScore: 91,
        matchedKeywords: const ['React', 'Next.js', 'Flutter', 'TypeScript', 'REST API', 'CI/CD'],
        missingKeywords: const ['Observability', 'E2E Testing'],
        rewrites: [newRewrite, ...state.resumeResult.rewrites],
      ),
    );
  }

  void sendChatMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final userMsg = BotMessage(
      id: 'bm-u-${DateTime.now().millisecondsSinceEpoch}',
      isUser: true,
      text: trimmed,
      timestamp: 'now',
    );

    final aiMsg = BotMessage(
      id: 'bm-a-${DateTime.now().millisecondsSinceEpoch + 1}',
      isUser: false,
      text:
          'Great question! For "$trimmed", here is a quick structured recommendation you can apply right away:',
      timestamp: 'now',
      bulletHighlights: const [
        'Define the constraint first (latency, cost, or speed to ship)',
        'Draft a lightweight ADR in Sora AI so teammates understand the why',
        'Measure with one concrete metric before optimizing further',
      ],
    );

    state = state.copyWith(
      chatMessages: [...state.chatMessages, userMsg, aiMsg],
    );
  }
}

final botProvider = StateNotifierProvider<BotNotifier, BotWorkspaceState>((ref) {
  return BotNotifier();
});
