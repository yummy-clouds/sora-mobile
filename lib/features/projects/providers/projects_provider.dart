import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../model/project_model.dart';

final projectsFilterProvider = StateProvider<String>((ref) => 'All');

class ProjectsState {
  final List<ProjectModel> projects;
  final Map<String, List<DeploymentModel>> deploymentsByProject;
  final CloudProviderInfo? cloudProvider;
  final GitHubConnectionStatus githubStatus;
  final List<GitHubRepoModel> githubRepos;
  final bool isLoading;
  final bool isLoadingRepos;
  final bool isLoadingDeployments;
  final bool isConnectingGitHub;
  final String? error;
  final String? reposError;

  const ProjectsState({
    this.projects = const [],
    this.deploymentsByProject = const {},
    this.cloudProvider,
    this.githubStatus = const GitHubConnectionStatus(),
    this.githubRepos = const [],
    this.isLoading = false,
    this.isLoadingRepos = false,
    this.isLoadingDeployments = false,
    this.isConnectingGitHub = false,
    this.error,
    this.reposError,
  });

  ProjectsState copyWith({
    List<ProjectModel>? projects,
    Map<String, List<DeploymentModel>>? deploymentsByProject,
    CloudProviderInfo? cloudProvider,
    GitHubConnectionStatus? githubStatus,
    List<GitHubRepoModel>? githubRepos,
    bool? isLoading,
    bool? isLoadingRepos,
    bool? isLoadingDeployments,
    bool? isConnectingGitHub,
    String? error,
    bool clearError = false,
    String? reposError,
    bool clearReposError = false,
  }) {
    return ProjectsState(
      projects: projects ?? this.projects,
      deploymentsByProject: deploymentsByProject ?? this.deploymentsByProject,
      cloudProvider: cloudProvider ?? this.cloudProvider,
      githubStatus: githubStatus ?? this.githubStatus,
      githubRepos: githubRepos ?? this.githubRepos,
      isLoading: isLoading ?? this.isLoading,
      isLoadingRepos: isLoadingRepos ?? this.isLoadingRepos,
      isLoadingDeployments: isLoadingDeployments ?? this.isLoadingDeployments,
      isConnectingGitHub: isConnectingGitHub ?? this.isConnectingGitHub,
      error: clearError ? null : (error ?? this.error),
      reposError: clearReposError ? null : (reposError ?? this.reposError),
    );
  }
}

class ProjectsNotifier extends StateNotifier<ProjectsState> {
  final ApiClient _apiClient;
  final bool _isDemo;
  final bool _isAuthenticated;

  ProjectsNotifier(
    this._apiClient, {
    required this._isDemo,
    required this._isAuthenticated,
  }) : super(const ProjectsState()) {
    refreshAll();
  }

  Future<void> refreshAll() async {
    await Future.wait([
      fetchCloudProvider(),
      fetchProjects(),
      if (_isAuthenticated && !_isDemo) fetchGitHubStatus(),
    ]);
  }

  ProjectModel _extractProject(dynamic data) {
    if (data is Map<String, dynamic>) {
      final inner = data['project'];
      if (inner is Map<String, dynamic>) {
        return ProjectModel.fromJson(inner);
      }
      return ProjectModel.fromJson(data);
    }
    throw const FormatException('Unexpected project response format');
  }

  DeploymentModel _extractDeployment(dynamic data) {
    if (data is Map<String, dynamic>) {
      final inner = data['deployment'];
      if (inner is Map<String, dynamic>) {
        return DeploymentModel.fromJson(inner);
      }
      return DeploymentModel.fromJson(data);
    }
    throw const FormatException('Unexpected deployment response format');
  }

  List<dynamic> _extractList(dynamic data, List<String> keys) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in keys) {
        final v = data[key];
        if (v is List) return v;
      }
    }
    return const [];
  }

  void _upsertProject(ProjectModel project) {
    final idx = state.projects.indexWhere((p) => p.id == project.id);
    final updated = List<ProjectModel>.from(state.projects);
    if (idx >= 0) {
      updated[idx] = project;
    } else {
      updated.insert(0, project);
    }
    state = state.copyWith(projects: updated);
  }

  void _upsertDeployment(String projectId, DeploymentModel deployment) {
    final existing = List<DeploymentModel>.from(
      state.deploymentsByProject[projectId] ?? const [],
    );
    final idx = existing.indexWhere((d) => d.id == deployment.id);
    if (idx >= 0) {
      existing[idx] = deployment;
    } else {
      existing.insert(0, deployment);
    }
    final nextMap =
        Map<String, List<DeploymentModel>>.from(state.deploymentsByProject)
          ..[projectId] = existing;

    final nextProjects = state.projects.map((p) {
      if (p.id != projectId) return p;
      final isLatest =
          p.latestDeployment == null || p.latestDeployment!.id == deployment.id;
      if (!isLatest) return p;
      return p.copyWith(
        status: deployment.status,
        deployMode: deployment.deployMode != DeployMode.unknown
            ? deployment.deployMode
            : p.deployMode,
        cloudProvider: deployment.cloudProvider.isNotEmpty
            ? deployment.cloudProvider
            : p.cloudProvider,
        liveUrl:
            deployment.liveUrl.isNotEmpty ? deployment.liveUrl : p.liveUrl,
        latestDeployment: deployment,
        lastDeployedAt: deployment.finishedAt ?? p.lastDeployedAt,
      );
    }).toList();

    state = state.copyWith(
      deploymentsByProject: nextMap,
      projects: nextProjects,
    );
  }

  /// GET /api/v1/cloud/provider
  Future<void> fetchCloudProvider() async {
    if (_isDemo) {
      state = state.copyWith(
        cloudProvider: const CloudProviderInfo(
          provider: 'local',
          storageLabel: 'Local Disk (/sites)',
          computeLabel: 'Demo Preview',
          ephemeralBuildEnabled: false,
        ),
      );
      return;
    }

    try {
      final response = await _apiClient.get(ApiConstants.cloudProvider);
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final info = CloudProviderInfo.fromJson(
          response.data as Map<String, dynamic>,
        );
        state = state.copyWith(cloudProvider: info);
      }
    } catch (_) {
      // Non-fatal: keep cloudProvider null if endpoint is unavailable
    }
  }

  /// GET /api/v1/projects
  Future<void> fetchProjects() async {
    if (_isDemo) {
      state = state.copyWith(isLoading: false, clearError: true);
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _apiClient.get(ApiConstants.projects);
      if (response.statusCode == 200) {
        final rawList = _extractList(response.data, ['projects', 'items']);
        final projects = rawList
            .whereType<Map<String, dynamic>>()
            .map(ProjectModel.fromJson)
            .toList();
        state = state.copyWith(
          projects: projects,
          isLoading: false,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to load projects',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ApiClient.getErrorMessage(e),
      );
    }
  }

  /// GET /api/v1/projects/:id
  Future<ProjectModel?> fetchProjectById(String id) async {
    if (_isDemo) {
      return state.projects.where((p) => p.id == id).firstOrNull;
    }
    try {
      final response = await _apiClient.get(ApiConstants.projectById(id));
      if (response.statusCode == 200) {
        final project = _extractProject(response.data);
        _upsertProject(project);
        return project;
      }
      return null;
    } catch (_) {
      return state.projects.where((p) => p.id == id).firstOrNull;
    }
  }

  /// POST /api/v1/projects
  Future<(ProjectModel?, String?)> createProject({
    required String name,
    required String repoUrl,
    required String repoFullName,
    required String branch,
    required ProjectFramework framework,
    String buildCommand = '',
    String outputDir = '',
    String rootDir = '',
    Map<String, String> envVars = const {},
  }) async {
    final trimmedName = name.trim();
    final trimmedRepoUrl = repoUrl.trim();
    final trimmedRepoFullName = repoFullName.trim();
    final trimmedBranch = branch.trim().isEmpty ? 'main' : branch.trim();

    if (trimmedName.isEmpty) {
      return (null, 'Project name is required.');
    }
    if (trimmedRepoUrl.isEmpty && trimmedRepoFullName.isEmpty) {
      return (null, 'Select a GitHub repository or enter a repository URL.');
    }

    if (_isDemo) {
      final now = DateTime.now();
      final slug = trimmedName
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9-]'), '-');
      final created = ProjectModel(
        id: 'proj-${now.millisecondsSinceEpoch}',
        name: trimmedName,
        slug: slug,
        repoUrl: trimmedRepoUrl,
        repoFullName: trimmedRepoFullName,
        branch: trimmedBranch,
        framework: framework,
        buildCommand: buildCommand.trim(),
        outputDir: outputDir.trim(),
        rootDir: rootDir.trim(),
        envVars: envVars,
        status: DeploymentStatus.queued,
        deployMode: framework == ProjectFramework.staticSite
            ? DeployMode.directStorage
            : DeployMode.ephemeralVm,
        cloudProvider: state.cloudProvider?.provider ?? 'local',
        createdAt: now,
        updatedAt: now,
      );
      _upsertProject(created);
      return (created, null);
    }

    try {
      final body = <String, dynamic>{
        'name': trimmedName,
        'branch': trimmedBranch,
        if (trimmedRepoUrl.isNotEmpty) 'repo_url': trimmedRepoUrl,
        if (trimmedRepoFullName.isNotEmpty)
          'repo_full_name': trimmedRepoFullName,
        if (framework != ProjectFramework.auto) 'framework': framework.apiValue,
        if (buildCommand.trim().isNotEmpty)
          'build_command': buildCommand.trim(),
        if (outputDir.trim().isNotEmpty) 'output_dir': outputDir.trim(),
        if (rootDir.trim().isNotEmpty) 'root_dir': rootDir.trim(),
        if (envVars.isNotEmpty) 'env_vars': envVars,
      };

      final response = await _apiClient.post(ApiConstants.projects, data: body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final created = _extractProject(response.data);
        _upsertProject(created);
        return (created, null);
      }
      return (null, 'Failed to create project.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// PUT /api/v1/projects/:id
  Future<(ProjectModel?, String?)> updateProject({
    required String projectId,
    String? name,
    String? branch,
    ProjectFramework? framework,
    String? buildCommand,
    String? outputDir,
    String? rootDir,
    Map<String, String>? envVars,
  }) async {
    if (_isDemo) {
      final existing =
          state.projects.where((p) => p.id == projectId).firstOrNull;
      if (existing == null) return (null, 'Project not found.');
      final updated = existing.copyWith(
        name: name?.trim(),
        branch: branch?.trim(),
        framework: framework,
        buildCommand: buildCommand?.trim(),
        outputDir: outputDir?.trim(),
        rootDir: rootDir?.trim(),
        envVars: envVars,
      );
      _upsertProject(updated);
      return (updated, null);
    }

    try {
      final body = <String, dynamic>{
        if (name != null) 'name': name.trim(),
        if (branch != null) 'branch': branch.trim(),
        if (framework != null && framework != ProjectFramework.auto)
          'framework': framework.apiValue,
        if (buildCommand != null) 'build_command': buildCommand.trim(),
        if (outputDir != null) 'output_dir': outputDir.trim(),
        if (rootDir != null) 'root_dir': rootDir.trim(),
        'env_vars': ?envVars,
      };
      final response = await _apiClient.put(
        ApiConstants.projectById(projectId),
        data: body,
      );
      if (response.statusCode == 200) {
        final updated = _extractProject(response.data);
        _upsertProject(updated);
        return (updated, null);
      }
      return (null, 'Failed to update project.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// DELETE /api/v1/projects/:id
  Future<String?> deleteProject(String projectId) async {
    if (!_isDemo) {
      try {
        final response =
            await _apiClient.delete(ApiConstants.projectById(projectId));
        if (response.statusCode != 200 && response.statusCode != 204) {
          return 'Failed to delete project.';
        }
      } catch (e) {
        return ApiClient.getErrorMessage(e);
      }
    }

    final nextDeployments =
        Map<String, List<DeploymentModel>>.from(state.deploymentsByProject)
          ..remove(projectId);
    state = state.copyWith(
      projects: state.projects.where((p) => p.id != projectId).toList(),
      deploymentsByProject: nextDeployments,
    );
    return null;
  }

  /// POST /api/v1/projects/:id/deploy
  Future<(DeploymentModel?, String?)> triggerDeployment(
    String projectId, {
    String? branch,
  }) async {
    if (_isDemo) {
      final project =
          state.projects.where((p) => p.id == projectId).firstOrNull;
      final now = DateTime.now();
      final dep = DeploymentModel(
        id: 'dep-${now.millisecondsSinceEpoch}',
        projectId: projectId,
        status: DeploymentStatus.queued,
        deployMode: project?.framework == ProjectFramework.staticSite
            ? DeployMode.directStorage
            : DeployMode.ephemeralVm,
        cloudProvider: state.cloudProvider?.provider ?? 'local',
        branch: branch ?? project?.branch ?? 'main',
        createdAt: now,
        startedAt: now,
        rawLogs: 'Demo mode enabled: connect to the backend to run real builds.',
        logLines: const [
          DeploymentLogLine(
            message: 'Demo mode enabled: connect to the backend to run real builds.',
            level: 'warn',
          ),
        ],
      );
      _upsertDeployment(projectId, dep);
      return (dep, null);
    }

    try {
      final body = <String, dynamic>{
        if (branch != null && branch.trim().isNotEmpty)
          'branch': branch.trim(),
      };
      final response = await _apiClient.post(
        ApiConstants.projectDeploy(projectId),
        data: body.isEmpty ? null : body,
      );
      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 202) {
        final deployment = _extractDeployment(response.data);
        _upsertDeployment(projectId, deployment);
        return (deployment, null);
      }
      return (null, 'Failed to trigger deployment.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// GET /api/v1/projects/:id/deployments
  Future<List<DeploymentModel>> fetchDeployments(String projectId) async {
    if (_isDemo) {
      return state.deploymentsByProject[projectId] ?? const [];
    }

    state = state.copyWith(isLoadingDeployments: true);
    try {
      final response = await _apiClient.get(
        ApiConstants.projectDeployments(projectId),
      );
      if (response.statusCode == 200) {
        final rawList = _extractList(response.data, ['deployments', 'items']);
        final deployments = rawList
            .whereType<Map<String, dynamic>>()
            .map(DeploymentModel.fromJson)
            .toList();
        final nextMap =
            Map<String, List<DeploymentModel>>.from(state.deploymentsByProject)
              ..[projectId] = deployments;
        state = state.copyWith(
          deploymentsByProject: nextMap,
          isLoadingDeployments: false,
        );
        if (deployments.isNotEmpty) {
          _upsertDeployment(projectId, deployments.first);
        }
        return deployments;
      }
      state = state.copyWith(isLoadingDeployments: false);
      return state.deploymentsByProject[projectId] ?? const [];
    } catch (_) {
      state = state.copyWith(isLoadingDeployments: false);
      return state.deploymentsByProject[projectId] ?? const [];
    }
  }

  /// GET /api/v1/deployments/:id
  Future<DeploymentModel?> fetchDeploymentById(
    String deploymentId, {
    String? projectId,
  }) async {
    if (_isDemo) return null;
    try {
      final response = await _apiClient.get(
        ApiConstants.deploymentById(deploymentId),
      );
      if (response.statusCode == 200) {
        final dep = _extractDeployment(response.data);
        final ownerProjectId =
            dep.projectId.isNotEmpty ? dep.projectId : (projectId ?? '');
        if (ownerProjectId.isNotEmpty) {
          _upsertDeployment(ownerProjectId, dep);
        }
        return dep;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// POST /api/v1/deployments/:id/cancel
  Future<String?> cancelDeployment(
    String deploymentId, {
    required String projectId,
  }) async {
    if (_isDemo) {
      final list = state.deploymentsByProject[projectId] ?? const [];
      final target = list.where((d) => d.id == deploymentId).firstOrNull;
      if (target != null) {
        _upsertDeployment(
          projectId,
          DeploymentModel(
            id: target.id,
            projectId: projectId,
            status: DeploymentStatus.cancelled,
            deployMode: target.deployMode,
            cloudProvider: target.cloudProvider,
            branch: target.branch,
            startedAt: target.startedAt,
            finishedAt: DateTime.now(),
            createdAt: target.createdAt,
            rawLogs: target.rawLogs,
            logLines: target.logLines,
          ),
        );
      }
      return null;
    }

    try {
      final response = await _apiClient.post(
        ApiConstants.deploymentCancel(deploymentId),
      );
      if (response.statusCode == 200 || response.statusCode == 202) {
        if (response.data is Map<String, dynamic>) {
          final dep = _extractDeployment(response.data);
          _upsertDeployment(
            dep.projectId.isNotEmpty ? dep.projectId : projectId,
            dep,
          );
        } else {
          await fetchDeployments(projectId);
        }
        return null;
      }
      return 'Failed to cancel deployment.';
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }

  // ---- GitHub Integration ----

  /// GET /api/v1/github/status
  Future<void> fetchGitHubStatus() async {
    if (_isDemo || !_isAuthenticated) return;
    try {
      final response = await _apiClient.get(ApiConstants.githubStatus);
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final status = GitHubConnectionStatus.fromJson(
          response.data as Map<String, dynamic>,
        );
        state = state.copyWith(githubStatus: status);
        if (status.connected) {
          fetchGitHubRepos();
        }
      }
    } catch (_) {
      // Leave current status unchanged
    }
  }

  /// GET /api/v1/github/auth-url
  Future<(String?, String?)> getGitHubAuthUrl() async {
    if (_isDemo) {
      return (null, 'OAuth URL is unavailable in Demo Mode.');
    }
    try {
      final response = await _apiClient.get(ApiConstants.githubAuthUrl);
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        final url = (data['url'] ?? data['auth_url'] ?? '').toString();
        if (url.isNotEmpty) return (url, null);
      }
      return (null, 'Server did not return a GitHub OAuth URL.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// POST /api/v1/github/connect (Personal Access Token)
  Future<String?> connectGitHubWithToken(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) {
      return 'Personal Access Token is required.';
    }
    if (_isDemo) {
      state = state.copyWith(
        githubStatus: const GitHubConnectionStatus(
          connected: true,
          username: 'demo-user',
        ),
      );
      return null;
    }

    state = state.copyWith(isConnectingGitHub: true);
    try {
      final response = await _apiClient.post(
        ApiConstants.githubConnect,
        data: {'token': trimmed, 'access_token': trimmed},
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final status = response.data is Map<String, dynamic>
            ? GitHubConnectionStatus.fromJson(
                response.data as Map<String, dynamic>,
              )
            : const GitHubConnectionStatus(connected: true);
        state = state.copyWith(
          githubStatus: status.connected
              ? status
              : const GitHubConnectionStatus(connected: true),
          isConnectingGitHub: false,
        );
        await fetchGitHubStatus();
        return null;
      }
      state = state.copyWith(isConnectingGitHub: false);
      return 'Failed to connect GitHub token.';
    } catch (e) {
      state = state.copyWith(isConnectingGitHub: false);
      return ApiClient.getErrorMessage(e);
    }
  }

  /// GET /api/v1/github/repos
  Future<List<GitHubRepoModel>> fetchGitHubRepos() async {
    if (_isDemo) {
      return state.githubRepos;
    }
    state = state.copyWith(isLoadingRepos: true, clearReposError: true);
    try {
      final response = await _apiClient.get(ApiConstants.githubRepos);
      if (response.statusCode == 200) {
        final rawList = _extractList(response.data, ['repos', 'repositories', 'items']);
        final repos = rawList
            .whereType<Map<String, dynamic>>()
            .map(GitHubRepoModel.fromJson)
            .toList();
        state = state.copyWith(
          githubRepos: repos,
          isLoadingRepos: false,
          clearReposError: true,
        );
        return repos;
      }
      state = state.copyWith(
        isLoadingRepos: false,
        reposError: 'Failed to load GitHub repositories.',
      );
      return state.githubRepos;
    } catch (e) {
      state = state.copyWith(
        isLoadingRepos: false,
        reposError: ApiClient.getErrorMessage(e),
      );
      return state.githubRepos;
    }
  }

  /// DELETE /api/v1/github
  Future<String?> disconnectGitHub() async {
    if (!_isDemo) {
      try {
        final response = await _apiClient.delete(ApiConstants.githubDisconnect);
        if (response.statusCode != 200 && response.statusCode != 204) {
          return 'Failed to disconnect GitHub.';
        }
      } catch (e) {
        return ApiClient.getErrorMessage(e);
      }
    }
    state = state.copyWith(
      githubStatus: const GitHubConnectionStatus(connected: false),
      githubRepos: const [],
    );
    return null;
  }
}

final projectsProvider =
    StateNotifierProvider<ProjectsNotifier, ProjectsState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final isDemo = ref.watch(demoModeProvider);
  final token = ref.watch(authProvider.select((s) => s.token));
  return ProjectsNotifier(
    apiClient,
    isDemo: isDemo,
    isAuthenticated: token != null && token.isNotEmpty,
  );
});

final filteredProjectsProvider = Provider<List<ProjectModel>>((ref) {
  final projects = ref.watch(projectsProvider.select((s) => s.projects));
  final filter = ref.watch(projectsFilterProvider);

  switch (filter) {
    case 'Static':
      return projects
          .where((p) => p.framework == ProjectFramework.staticSite)
          .toList();
    case 'React':
      return projects
          .where((p) => p.framework == ProjectFramework.react)
          .toList();
    case 'Next.js':
      return projects
          .where((p) => p.framework == ProjectFramework.nextjs)
          .toList();
    case 'Live':
      return projects.where((p) => p.status == DeploymentStatus.live).toList();
    case 'Building':
      return projects.where((p) => p.status.isActive).toList();
    default:
      return projects;
  }
});
