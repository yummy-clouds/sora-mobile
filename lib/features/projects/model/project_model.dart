import '../../../core/constants/api_constants.dart';

/// Framework presets supported by the backend deployment pipeline.
enum ProjectFramework { auto, staticSite, react, nextjs }

extension ProjectFrameworkX on ProjectFramework {
  String get apiValue => switch (this) {
        ProjectFramework.auto => 'auto',
        ProjectFramework.staticSite => 'static',
        ProjectFramework.react => 'react',
        ProjectFramework.nextjs => 'nextjs',
      };

  String get label => switch (this) {
        ProjectFramework.auto => 'Auto-detect',
        ProjectFramework.staticSite => 'Static HTML',
        ProjectFramework.react => 'React',
        ProjectFramework.nextjs => 'Next.js',
      };

  String get modeLabel => switch (this) {
        ProjectFramework.auto => 'Auto Mode',
        ProjectFramework.staticSite => 'Direct Storage',
        ProjectFramework.react => 'Static SPA',
        ProjectFramework.nextjs => 'Static Export',
      };

  String get defaultBuildCommand => switch (this) {
        ProjectFramework.auto => '',
        ProjectFramework.staticSite => '',
        ProjectFramework.react => 'npm run build',
        ProjectFramework.nextjs => 'next build',
      };

  String get defaultOutputDir => switch (this) {
        ProjectFramework.auto => '',
        ProjectFramework.staticSite => '.',
        ProjectFramework.react => 'dist',
        ProjectFramework.nextjs => 'out',
      };

  static ProjectFramework fromApi(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'static':
      case 'html':
      case 'static_site':
      case 'static-site':
        return ProjectFramework.staticSite;
      case 'react':
      case 'vite':
      case 'cra':
        return ProjectFramework.react;
      case 'nextjs':
      case 'next':
      case 'next.js':
        return ProjectFramework.nextjs;
      default:
        return ProjectFramework.auto;
    }
  }
}

/// Deployment lifecycle statuses matching backend deployments table.
enum DeploymentStatus { queued, building, deploying, live, failed, cancelled }

extension DeploymentStatusX on DeploymentStatus {
  String get label => switch (this) {
        DeploymentStatus.queued => 'QUEUED',
        DeploymentStatus.building => 'BUILDING',
        DeploymentStatus.deploying => 'DEPLOYING',
        DeploymentStatus.live => 'LIVE',
        DeploymentStatus.failed => 'FAILED',
        DeploymentStatus.cancelled => 'CANCELLED',
      };

  bool get isActive =>
      this == DeploymentStatus.queued ||
      this == DeploymentStatus.building ||
      this == DeploymentStatus.deploying;

  static DeploymentStatus fromApi(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'live':
      case 'ready':
      case 'succeeded':
      case 'success':
      case 'deployed':
      case 'completed':
        return DeploymentStatus.live;
      case 'building':
      case 'running':
      case 'in_progress':
        return DeploymentStatus.building;
      case 'deploying':
      case 'uploading':
        return DeploymentStatus.deploying;
      case 'failed':
      case 'error':
        return DeploymentStatus.failed;
      case 'cancelled':
      case 'canceled':
      case 'stopped':
        return DeploymentStatus.cancelled;
      case 'queued':
      case 'pending':
      default:
        return DeploymentStatus.queued;
    }
  }
}

/// Deployment mode selected by backend (`direct_storage` vs `ephemeral_vm`).
enum DeployMode { unknown, directStorage, ephemeralVm }

extension DeployModeX on DeployMode {
  String get apiValue => switch (this) {
        DeployMode.directStorage => 'direct_storage',
        DeployMode.ephemeralVm => 'ephemeral_vm',
        DeployMode.unknown => '',
      };

  String get label => switch (this) {
        DeployMode.directStorage => 'Direct Storage',
        DeployMode.ephemeralVm => 'Ephemeral VM',
        DeployMode.unknown => 'Pending',
      };

  static DeployMode fromApi(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'direct_storage':
      case 'direct':
      case 'static':
        return DeployMode.directStorage;
      case 'ephemeral_vm':
      case 'vm':
      case 'ec2':
      case 'gce':
        return DeployMode.ephemeralVm;
      default:
        return DeployMode.unknown;
    }
  }
}

String _formatRelative(DateTime? dt) {
  if (dt == null) return '—';
  final diff = DateTime.now().difference(dt);
  if (diff.inSeconds < 45) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 30) return '${diff.inDays}d ago';
  final months = diff.inDays ~/ 30;
  if (months < 12) return '${months}mo ago';
  return '${diff.inDays ~/ 365}y ago';
}

String _formatDuration(Duration? d) {
  if (d == null || d.isNegative) return '—';
  if (d.inSeconds < 60) return '${d.inSeconds}s';
  final mins = d.inMinutes;
  final secs = d.inSeconds % 60;
  if (mins < 60) return '${mins}m ${secs}s';
  return '${d.inHours}h ${mins % 60}m';
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  final raw = value.toString().trim();
  if (raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}

Map<String, String> _parseStringMap(dynamic raw) {
  if (raw is Map) {
    final out = <String, String>{};
    raw.forEach((k, v) {
      final key = k.toString().trim();
      if (key.isNotEmpty) {
        out[key] = v?.toString() ?? '';
      }
    });
    return out;
  }
  return const {};
}

class CloudProviderInfo {
  final String provider; // aws | gcp | local
  final String storageLabel;
  final String computeLabel;
  final bool ephemeralBuildEnabled;
  final String rawSummary;

  const CloudProviderInfo({
    required this.provider,
    this.storageLabel = '',
    this.computeLabel = '',
    this.ephemeralBuildEnabled = false,
    this.rawSummary = '',
  });

  String get displayName => switch (provider.toLowerCase()) {
        'aws' => 'AWS (S3 + EC2)',
        'gcp' || 'gcloud' => 'GCP (GCS + GCE)',
        'local' => 'Local Disk (/sites)',
        '' => 'Unconfigured',
        _ => provider.toUpperCase(),
      };

  String get shortBadge => switch (provider.toLowerCase()) {
        'aws' => 'AWS',
        'gcp' || 'gcloud' => 'GCP',
        'local' => 'LOCAL',
        '' => 'CLOUD',
        _ => provider.toUpperCase(),
      };

  factory CloudProviderInfo.fromJson(Map<String, dynamic> json) {
    final rawProvider = (json['provider'] ??
            json['cloud_provider'] ??
            json['name'] ??
            '')
        .toString()
        .trim()
        .toLowerCase();

    final storage = (json['storage'] ??
            json['storage_backend'] ??
            json['bucket'] ??
            '')
        .toString()
        .trim();
    final compute = (json['compute'] ??
            json['build_runner'] ??
            json['runner'] ??
            '')
        .toString()
        .trim();
    final supportsVm = json['ephemeral_vm_enabled'] is bool
        ? json['ephemeral_vm_enabled'] as bool
        : (json['supports_vm_builds'] is bool
            ? json['supports_vm_builds'] as bool
            : (rawProvider == 'aws' ||
                rawProvider == 'gcp' ||
                rawProvider == 'gcloud'));

    return CloudProviderInfo(
      provider: rawProvider,
      storageLabel: storage,
      computeLabel: compute,
      ephemeralBuildEnabled: supportsVm,
      rawSummary: (json['description'] ?? json['message'] ?? '').toString(),
    );
  }
}

class GitHubConnectionStatus {
  final bool connected;
  final String username;
  final String avatarUrl;
  final String profileUrl;
  final DateTime? connectedAt;

  const GitHubConnectionStatus({
    this.connected = false,
    this.username = '',
    this.avatarUrl = '',
    this.profileUrl = '',
    this.connectedAt,
  });

  factory GitHubConnectionStatus.fromJson(Map<String, dynamic> json) {
    final conn = json['connection'] is Map<String, dynamic>
        ? json['connection'] as Map<String, dynamic>
        : json;
    final username = (conn['github_username'] ??
            conn['username'] ??
            conn['login'] ??
            '')
        .toString()
        .trim();
    final connected = json['connected'] is bool
        ? json['connected'] as bool
        : (conn['connected'] is bool
            ? conn['connected'] as bool
            : username.isNotEmpty);

    return GitHubConnectionStatus(
      connected: connected,
      username: username,
      avatarUrl: (conn['avatar_url'] ?? '').toString(),
      profileUrl: (conn['profile_url'] ?? conn['html_url'] ?? '').toString(),
      connectedAt: _parseDate(conn['connected_at'] ?? conn['created_at']),
    );
  }
}

class GitHubRepoModel {
  final String id;
  final String name;
  final String fullName;
  final String defaultBranch;
  final String htmlUrl;
  final String cloneUrl;
  final String description;
  final String language;
  final bool isPrivate;
  final DateTime? updatedAt;

  const GitHubRepoModel({
    required this.id,
    required this.name,
    required this.fullName,
    this.defaultBranch = 'main',
    this.htmlUrl = '',
    this.cloneUrl = '',
    this.description = '',
    this.language = '',
    this.isPrivate = false,
    this.updatedAt,
  });

  factory GitHubRepoModel.fromJson(Map<String, dynamic> json) {
    final fullName =
        (json['full_name'] ?? json['repo_full_name'] ?? json['name'] ?? '')
            .toString();
    final name = (json['name'] ??
            (fullName.contains('/') ? fullName.split('/').last : fullName))
        .toString();
    final htmlUrl =
        (json['html_url'] ?? json['url'] ?? json['repo_url'] ?? '').toString();
    final cloneUrl = (json['clone_url'] ?? htmlUrl).toString();

    return GitHubRepoModel(
      id: (json['id'] ?? fullName).toString(),
      name: name,
      fullName: fullName,
      defaultBranch: (json['default_branch'] ?? 'main').toString().trim().isEmpty
          ? 'main'
          : (json['default_branch'] ?? 'main').toString().trim(),
      htmlUrl: htmlUrl,
      cloneUrl: cloneUrl,
      description: (json['description'] ?? '').toString(),
      language: (json['language'] ?? '').toString(),
      isPrivate: json['private'] == true || json['is_private'] == true,
      updatedAt: _parseDate(json['updated_at'] ?? json['pushed_at']),
    );
  }
}

class DeploymentLogLine {
  final String timestamp;
  final String message;
  final String level; // info, success, warn, error

  const DeploymentLogLine({
    this.timestamp = '',
    required this.message,
    this.level = 'info',
  });

  factory DeploymentLogLine.fromRaw(String line) {
    final trimmed = line.trimRight();
    final lower = trimmed.toLowerCase();
    String level = 'info';
    if (lower.contains('error') ||
        lower.contains('fail') ||
        lower.contains('fatal')) {
      level = 'error';
    } else if (lower.contains('warn')) {
      level = 'warn';
    } else if (lower.contains('success') ||
        lower.contains('complete') ||
        lower.contains('live at') ||
        lower.contains('uploaded') ||
        lower.contains('finished')) {
      level = 'success';
    }

    final match = RegExp(r'^\[([^\]]+)\]\s*(.*)$').firstMatch(trimmed);
    if (match != null) {
      return DeploymentLogLine(
        timestamp: match.group(1) ?? '',
        message: match.group(2) ?? trimmed,
        level: level,
      );
    }
    return DeploymentLogLine(message: trimmed, level: level);
  }

  factory DeploymentLogLine.fromJson(dynamic item) {
    if (item is Map<String, dynamic>) {
      return DeploymentLogLine(
        timestamp: (item['timestamp'] ?? item['time'] ?? '').toString(),
        message: (item['message'] ?? item['line'] ?? item['msg'] ?? '').toString(),
        level: (item['level'] ?? 'info').toString().toLowerCase(),
      );
    }
    return DeploymentLogLine.fromRaw(item.toString());
  }
}

class DeploymentModel {
  final String id;
  final String projectId;
  final DeploymentStatus status;
  final DeployMode deployMode;
  final String cloudProvider;
  final String branch;
  final String commitSha;
  final String commitMessage;
  final String liveUrl;
  final String errorMessage;
  final String instanceId;
  final String rawLogs;
  final List<DeploymentLogLine> logLines;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DeploymentModel({
    required this.id,
    required this.projectId,
    required this.status,
    this.deployMode = DeployMode.unknown,
    this.cloudProvider = '',
    this.branch = '',
    this.commitSha = '',
    this.commitMessage = '',
    this.liveUrl = '',
    this.errorMessage = '',
    this.instanceId = '',
    this.rawLogs = '',
    this.logLines = const [],
    this.startedAt,
    this.finishedAt,
    this.createdAt,
    this.updatedAt,
  });

  String get resolvedLiveUrl => ApiConstants.resolveMediaUrl(liveUrl);

  String get shortCommit =>
      commitSha.length > 7 ? commitSha.substring(0, 7) : commitSha;

  Duration? get duration {
    final start = startedAt ?? createdAt;
    if (start == null) return null;
    if (finishedAt != null) return finishedAt!.difference(start);
    if (status.isActive) return DateTime.now().difference(start);
    return null;
  }

  String get durationLabel =>
      status.isActive ? 'Running...' : _formatDuration(duration);

  String get triggeredAgoLabel => _formatRelative(createdAt ?? startedAt);

  factory DeploymentModel.fromJson(Map<String, dynamic> json) {
    final rawLogsField = json['logs'] ?? json['build_logs'] ?? '';
    String rawLogs = '';
    List<DeploymentLogLine> logLines = const [];

    if (rawLogsField is List) {
      logLines = rawLogsField.map(DeploymentLogLine.fromJson).toList();
      rawLogs = logLines.map((l) => l.message).join('\n');
    } else {
      rawLogs = rawLogsField.toString();
      if (rawLogs.trim().isNotEmpty) {
        logLines = rawLogs
            .split('\n')
            .where((line) => line.trim().isNotEmpty)
            .map(DeploymentLogLine.fromRaw)
            .toList();
      }
    }

    return DeploymentModel(
      id: (json['id'] ?? '').toString(),
      projectId: (json['project_id'] ?? '').toString(),
      status: DeploymentStatusX.fromApi(json['status']?.toString()),
      deployMode: DeployModeX.fromApi(json['deploy_mode']?.toString()),
      cloudProvider:
          (json['cloud_provider'] ?? json['provider'] ?? '').toString(),
      branch: (json['branch'] ?? '').toString(),
      commitSha:
          (json['commit_sha'] ?? json['commit_hash'] ?? json['sha'] ?? '')
              .toString(),
      commitMessage: (json['commit_message'] ?? '').toString(),
      liveUrl: (json['live_url'] ?? json['url'] ?? '').toString(),
      errorMessage:
          (json['error_message'] ?? json['error'] ?? '').toString(),
      instanceId:
          (json['instance_id'] ?? json['vm_instance_id'] ?? '').toString(),
      rawLogs: rawLogs,
      logLines: logLines,
      startedAt: _parseDate(json['started_at']),
      finishedAt: _parseDate(json['finished_at'] ?? json['completed_at']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }
}

class ProjectModel {
  final String id;
  final String userId;
  final String name;
  final String slug;
  final String repoUrl;
  final String repoFullName;
  final String branch;
  final ProjectFramework framework;
  final String buildCommand;
  final String outputDir;
  final String rootDir;
  final Map<String, String> envVars;
  final String liveUrl;
  final DeploymentStatus status;
  final DeployMode deployMode;
  final String cloudProvider;
  final DeploymentModel? latestDeployment;
  final DateTime? lastDeployedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProjectModel({
    required this.id,
    this.userId = '',
    required this.name,
    this.slug = '',
    this.repoUrl = '',
    this.repoFullName = '',
    this.branch = 'main',
    this.framework = ProjectFramework.auto,
    this.buildCommand = '',
    this.outputDir = '',
    this.rootDir = '',
    this.envVars = const {},
    this.liveUrl = '',
    this.status = DeploymentStatus.queued,
    this.deployMode = DeployMode.unknown,
    this.cloudProvider = '',
    this.latestDeployment,
    this.lastDeployedAt,
    this.createdAt,
    this.updatedAt,
  });

  String get frameworkLabel => framework.label;
  String get staticModeLabel =>
      deployMode != DeployMode.unknown ? deployMode.label : framework.modeLabel;

  String get displayRepo {
    if (repoFullName.trim().isNotEmpty) return repoFullName.trim();
    final trimmed = repoUrl.trim();
    if (trimmed.isEmpty) return '';
    final match =
        RegExp(r'github\.com[:/]([^/]+/[^/]+?)(?:\.git)?/?$').firstMatch(trimmed);
    return match?.group(1) ?? trimmed;
  }

  String get resolvedLiveUrl {
    final candidate = liveUrl.trim().isNotEmpty
        ? liveUrl.trim()
        : (latestDeployment?.liveUrl.trim() ?? '');
    return ApiConstants.resolveMediaUrl(candidate);
  }

  String get lastDeployedLabel =>
      _formatRelative(lastDeployedAt ?? latestDeployment?.finishedAt ?? latestDeployment?.createdAt ?? updatedAt);

  String get buildDuration => latestDeployment?.durationLabel ?? '—';

  String get commitHash => latestDeployment?.shortCommit ?? '';
  String get commitMessage => latestDeployment?.commitMessage ?? '';

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    final latestRaw = json['latest_deployment'] ?? json['last_deployment'];
    final latest = latestRaw is Map<String, dynamic>
        ? DeploymentModel.fromJson(latestRaw)
        : null;

    final repoUrl = (json['repo_url'] ?? json['repository_url'] ?? '').toString();
    final repoFullName = (json['repo_full_name'] ??
            json['repo_name'] ??
            json['repository'] ??
            '')
        .toString();

    final rawStatus =
        json['status'] ?? json['last_status'] ?? latest?.status.name;
    final status = rawStatus != null && rawStatus.toString().trim().isNotEmpty
        ? DeploymentStatusX.fromApi(rawStatus.toString())
        : (latest?.status ?? DeploymentStatus.queued);

    final deployMode = DeployModeX.fromApi(
      (json['deploy_mode'] ?? latest?.deployMode.apiValue ?? '').toString(),
    );

    final rawName = (json['name'] ?? json['slug'] ?? '').toString();
    final slug = (json['slug'] ?? rawName).toString();

    return ProjectModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? json['owner_id'] ?? '').toString(),
      name: rawName,
      slug: slug,
      repoUrl: repoUrl,
      repoFullName: repoFullName,
      branch: (json['branch'] ?? json['default_branch'] ?? 'main')
              .toString()
              .trim()
              .isEmpty
          ? 'main'
          : (json['branch'] ?? json['default_branch'] ?? 'main').toString().trim(),
      framework: ProjectFrameworkX.fromApi(json['framework']?.toString()),
      buildCommand: (json['build_command'] ?? '').toString(),
      outputDir: (json['output_dir'] ?? json['output_directory'] ?? '').toString(),
      rootDir: (json['root_dir'] ?? json['root_directory'] ?? '').toString(),
      envVars: _parseStringMap(json['env_vars']),
      liveUrl: (json['live_url'] ?? latest?.liveUrl ?? '').toString(),
      status: status,
      deployMode: deployMode,
      cloudProvider: (json['cloud_provider'] ??
              json['provider'] ??
              latest?.cloudProvider ??
              '')
          .toString(),
      latestDeployment: latest,
      lastDeployedAt:
          _parseDate(json['last_deployed_at'] ?? latest?.finishedAt),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  ProjectModel copyWith({
    String? name,
    String? branch,
    ProjectFramework? framework,
    String? buildCommand,
    String? outputDir,
    String? rootDir,
    Map<String, String>? envVars,
    String? liveUrl,
    DeploymentStatus? status,
    DeployMode? deployMode,
    String? cloudProvider,
    DeploymentModel? latestDeployment,
    DateTime? lastDeployedAt,
  }) {
    return ProjectModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      slug: slug,
      repoUrl: repoUrl,
      repoFullName: repoFullName,
      branch: branch ?? this.branch,
      framework: framework ?? this.framework,
      buildCommand: buildCommand ?? this.buildCommand,
      outputDir: outputDir ?? this.outputDir,
      rootDir: rootDir ?? this.rootDir,
      envVars: envVars ?? this.envVars,
      liveUrl: liveUrl ?? this.liveUrl,
      status: status ?? this.status,
      deployMode: deployMode ?? this.deployMode,
      cloudProvider: cloudProvider ?? this.cloudProvider,
      latestDeployment: latestDeployment ?? this.latestDeployment,
      lastDeployedAt: lastDeployedAt ?? this.lastDeployedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
