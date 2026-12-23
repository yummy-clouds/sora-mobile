import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/project_model.dart';

final projectsFilterProvider = StateProvider<String>((ref) => 'All');

class ProjectsNotifier extends StateNotifier<List<ProjectModel>> {
  ProjectsNotifier() : super(_initialProjects);

  static const List<ProjectModel> _initialProjects = [
    ProjectModel(
      id: 'proj-1',
      name: 'algo-visualizer',
      repoName: 'alexrivera/algo-visualizer',
      branch: 'main',
      framework: ProjectFramework.nextjs,
      buildCommand: 'next build',
      outputDir: 'out',
      liveUrl: 'https://algo-visualizer.sora.app',
      status: DeploymentStatus.live,
      lastDeployedLabel: '18m ago',
      buildDuration: '34s',
      commitMessage: 'feat: add A* heuristic playback scrubber',
      commitHash: 'a4f91c2',
      monthlyVisits: 4820,
      envCount: 2,
      previewColors: [Color(0xFF321D12), Color(0xFFA35627)],
      buildLogs: [
        DeploymentLog(timestamp: '10:02:11', message: 'Cloning alexrivera/algo-visualizer (main)...'),
        DeploymentLog(timestamp: '10:02:14', message: 'Detected Next.js with output: "export"'),
        DeploymentLog(timestamp: '10:02:21', message: 'Installing dependencies (npm ci)...'),
        DeploymentLog(timestamp: '10:02:38', message: 'Running next build (static export)...'),
        DeploymentLog(timestamp: '10:02:44', message: 'Generated 14 static HTML routes in /out', level: 'success'),
        DeploymentLog(timestamp: '10:02:45', message: 'Deployed to global edge CDN ✓', level: 'success'),
      ],
    ),
    ProjectModel(
      id: 'proj-2',
      name: 'dev-portfolio',
      repoName: 'alexrivera/dev-portfolio',
      branch: 'main',
      framework: ProjectFramework.react,
      buildCommand: 'npm run build',
      outputDir: 'dist',
      liveUrl: 'https://alexrivera.sora.app',
      status: DeploymentStatus.live,
      lastDeployedLabel: '2d ago',
      buildDuration: '19s',
      commitMessage: 'style: update hero typography & dark cards',
      commitHash: '7bc320e',
      monthlyVisits: 12450,
      envCount: 1,
      previewColors: [Color(0xFFA35627), Color(0xFFDCA16D)],
      buildLogs: [
        DeploymentLog(timestamp: '08:15:02', message: 'Cloning alexrivera/dev-portfolio (main)...'),
        DeploymentLog(timestamp: '08:15:06', message: 'Detected React (Vite SPA)'),
        DeploymentLog(timestamp: '08:15:18', message: 'vite build finished in 4.1s (dist/)', level: 'success'),
        DeploymentLog(timestamp: '08:15:21', message: 'Live at https://alexrivera.sora.app ✓', level: 'success'),
      ],
    ),
    ProjectModel(
      id: 'proj-3',
      name: 'markdown-studio',
      repoName: 'alexrivera/markdown-studio',
      branch: 'release/v2',
      framework: ProjectFramework.react,
      buildCommand: 'npm run build',
      outputDir: 'dist',
      liveUrl: 'https://markdown-studio.sora.app',
      status: DeploymentStatus.building,
      lastDeployedLabel: 'Just now',
      buildDuration: 'Running...',
      commitMessage: 'perf: lazy load syntax highlighter bundles',
      commitHash: 'e9d104b',
      monthlyVisits: 960,
      envCount: 0,
      previewColors: [Color(0xFF473022), Color(0xFF8A7769)],
      buildLogs: [
        DeploymentLog(timestamp: '10:15:40', message: 'Queued build for release/v2...'),
        DeploymentLog(timestamp: '10:15:42', message: 'Installing npm packages...'),
        DeploymentLog(timestamp: '10:15:54', message: 'Bundling static assets (React SPA)...', level: 'warn'),
      ],
    ),
    ProjectModel(
      id: 'proj-4',
      name: 'resume-web',
      repoName: 'alexrivera/resume-web',
      branch: 'feat/print-css',
      framework: ProjectFramework.nextjs,
      buildCommand: 'next build',
      outputDir: 'out',
      liveUrl: 'https://resume-web.sora.app',
      status: DeploymentStatus.failed,
      lastDeployedLabel: '5h ago',
      buildDuration: '27s',
      commitMessage: 'feat: add downloadable PDF layout',
      commitHash: '4d82ab1',
      monthlyVisits: 310,
      envCount: 1,
      previewColors: [Color(0xFF7A241E), Color(0xFFB83B32)],
      buildLogs: [
        DeploymentLog(timestamp: '05:11:02', message: 'Cloning alexrivera/resume-web...'),
        DeploymentLog(timestamp: '05:11:18', message: 'Running next build...'),
        DeploymentLog(
          timestamp: '05:11:29',
          message: 'Error: API route /api/pdf is incompatible with static export',
          level: 'error',
        ),
        DeploymentLog(
          timestamp: '05:11:29',
          message: 'Tip: Sora Projects supports static React & Next.js pages only.',
          level: 'warn',
        ),
      ],
    ),
  ];

  ProjectModel deployProject({
    required String name,
    required String repoName,
    required String branch,
    required ProjectFramework framework,
    required String buildCommand,
    required String outputDir,
    int envCount = 0,
  }) {
    final slug = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-]'), '-');
    final project = ProjectModel(
      id: 'proj-${DateTime.now().millisecondsSinceEpoch}',
      name: slug.isEmpty ? 'new-static-site' : slug,
      repoName: repoName.trim().isEmpty ? 'alexrivera/$slug' : repoName.trim(),
      branch: branch.trim().isEmpty ? 'main' : branch.trim(),
      framework: framework,
      buildCommand: buildCommand.trim(),
      outputDir: outputDir.trim(),
      liveUrl: 'https://${slug.isEmpty ? 'new-static-site' : slug}.sora.app',
      status: DeploymentStatus.building,
      lastDeployedLabel: 'Just now',
      buildDuration: 'In progress',
      commitMessage: 'chore: initial static deployment via Sora',
      commitHash: '1a2b3c4',
      envCount: envCount,
      previewColors: framework == ProjectFramework.react
          ? const [Color(0xFFA35627), Color(0xFFDCA16D)]
          : const [Color(0xFF321D12), Color(0xFF873F1D)],
      buildLogs: [
        DeploymentLog(
          timestamp: 'now',
          message: 'Initialized ${framework == ProjectFramework.react ? "React Static SPA" : "Next.js Static Export"} pipeline',
        ),
        DeploymentLog(
          timestamp: 'now',
          message: 'Output directory configured: /$outputDir',
          level: 'info',
        ),
        DeploymentLog(
          timestamp: 'now',
          message: 'Building static bundle with "$buildCommand"...',
          level: 'warn',
        ),
      ],
    );
    state = [project, ...state];
    return project;
  }

  void redeployProject(String id) {
    state = state.map((project) {
      if (project.id != id) return project;
      return project.copyWith(
        status: DeploymentStatus.live,
        lastDeployedLabel: 'Just now',
        buildDuration: '21s',
        buildLogs: [
          ...project.buildLogs,
          const DeploymentLog(
            timestamp: 'now',
            message: 'Manual redeploy triggered — static bundle published ✓',
            level: 'success',
          ),
        ],
      );
    }).toList();
  }

  void markProjectLive(String id) {
    state = state.map((project) {
      if (project.id != id) return project;
      return project.copyWith(
        status: DeploymentStatus.live,
        lastDeployedLabel: 'Just now',
        buildDuration: '24s',
        buildLogs: [
          ...project.buildLogs,
          const DeploymentLog(
            timestamp: 'now',
            message: 'Static files uploaded to edge CDN ✓',
            level: 'success',
          ),
        ],
      );
    }).toList();
  }

  void deleteProject(String id) {
    state = state.where((p) => p.id != id).toList();
  }
}

final projectsProvider =
    StateNotifierProvider<ProjectsNotifier, List<ProjectModel>>((ref) {
  return ProjectsNotifier();
});

final filteredProjectsProvider = Provider<List<ProjectModel>>((ref) {
  final projects = ref.watch(projectsProvider);
  final filter = ref.watch(projectsFilterProvider);

  switch (filter) {
    case 'React':
      return projects.where((p) => p.framework == ProjectFramework.react).toList();
    case 'Next.js':
      return projects.where((p) => p.framework == ProjectFramework.nextjs).toList();
    case 'Live':
      return projects.where((p) => p.status == DeploymentStatus.live).toList();
    case 'Building':
      return projects.where((p) => p.status == DeploymentStatus.building).toList();
    default:
      return projects;
  }
});
