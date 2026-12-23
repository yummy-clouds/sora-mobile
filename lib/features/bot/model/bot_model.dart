enum BotMode { designDecisions, emailPolish, resumePolish, chat }

class DesignDecisionResult {
  final String title;
  final String recommendation;
  final String summary;
  final List<String> pros;
  final List<String> tradeoffs;
  final List<String> stack;

  const DesignDecisionResult({
    required this.title,
    required this.recommendation,
    required this.summary,
    required this.pros,
    required this.tradeoffs,
    required this.stack,
  });
}

class EmailPolishResult {
  final String tone;
  final String subject;
  final String body;
  final List<String> improvements;

  const EmailPolishResult({
    required this.tone,
    required this.subject,
    required this.body,
    required this.improvements,
  });
}

class ResumeBulletRewrite {
  final String before;
  final String after;
  final String impactNote;

  const ResumeBulletRewrite({
    required this.before,
    required this.after,
    required this.impactNote,
  });
}

class ResumePolishResult {
  final String targetRole;
  final int atsScore;
  final List<String> matchedKeywords;
  final List<String> missingKeywords;
  final List<ResumeBulletRewrite> rewrites;

  const ResumePolishResult({
    required this.targetRole,
    required this.atsScore,
    required this.matchedKeywords,
    required this.missingKeywords,
    required this.rewrites,
  });
}

class BotMessage {
  final String id;
  final bool isUser;
  final String text;
  final String timestamp;
  final List<String> bulletHighlights;

  const BotMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.bulletHighlights = const [],
  });
}
