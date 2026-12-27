import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../components/brutal_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../model/project_model.dart';
import '../providers/projects_provider.dart';

class ProjectDetailScreen extends ConsumerStatefulWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  ConsumerState<ProjectDetailScreen> createState() =>
      _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends ConsumerState<ProjectDetailScreen> {
  Timer? _pollTimer;
  String? _selectedDeploymentId;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final notifier = ref.read(projectsProvider.notifier);
    await Future.wait([
      notifier.fetchProjectById(widget.projectId),
      notifier.fetchDeployments(widget.projectId),
    ]);
    if (!mounted) return;
    setState(() => _loading = false);
    _syncPolling();
  }

  void _syncPolling() {
    final deployments =
        ref.read(projectsProvider).deploymentsByProject[widget.projectId] ??
            const [];
    final active = deployments.where((d) => d.status.isActive).firstOrNull;
    if (active == null) {
      _pollTimer?.cancel();
      _pollTimer = null;
      return;
    }
    _pollTimer ??= Timer.periodic(const Duration(seconds: 3), (_) async {
      final dep = await ref
          .read(projectsProvider.notifier)
          .fetchDeploymentById(active.id, projectId: widget.projectId);
      if (!mounted) return;
      if (dep != null && !dep.status.isActive) {
        _pollTimer?.cancel();
        _pollTimer = null;
        ref.read(projectsProvider.notifier).fetchProjectById(widget.projectId);
      }
    });
  }

  Future<void> _triggerDeploy(ProjectModel project) async {
    setState(() => _busy = true);
    final (dep, err) = await ref
        .read(projectsProvider.notifier)
        .triggerDeployment(project.id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (dep != null) _selectedDeploymentId = dep.id;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? 'Triggered deployment for ${project.name}')),
    );
    _syncPolling();
  }

  Future<void> _cancelDeployment(DeploymentModel deployment) async {
    setState(() => _busy = true);
    final err = await ref
        .read(projectsProvider.notifier)
        .cancelDeployment(deployment.id, projectId: widget.projectId);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? 'Deployment cancellation requested')),
    );
    _syncPolling();
  }

  Future<void> _deleteProject(ProjectModel project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete project?'),
        content: Text(
          'This removes "${project.name}" and its deployment history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final err =
        await ref.read(projectsProvider.notifier).deleteProject(project.id);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Project deleted')),
    );
    context.pop();
  }

  List<Color> _heroColors(ProjectFramework framework) {
    return switch (framework) {
      ProjectFramework.react => const [Color(0xFF3D4BE0), Color(0xFF4CC9F0)],
      ProjectFramework.nextjs => const [Color(0xFF16161D), Color(0xFF3D4BE0)],
      ProjectFramework.staticSite => const [Color(0xFF18794E), Color(0xFF34A853)],
      ProjectFramework.auto => const [Color(0xFF5C5B66), Color(0xFF16161D)],
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectsProvider);
    final project =
        state.projects.where((p) => p.id == widget.projectId).firstOrNull;
    final deployments = state.deploymentsByProject[widget.projectId] ?? const [];

    DeploymentModel? selectedDeployment;
    if (_selectedDeploymentId != null) {
      selectedDeployment =
          deployments.where((d) => d.id == _selectedDeploymentId).firstOrNull;
    }
    selectedDeployment ??=
        deployments.firstOrNull ?? project?.latestDeployment;

    if (_loading && project == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Project')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Project')),
        body: const Center(child: Text('Project not found')),
      );
    }

    final liveUrl = project.resolvedLiveUrl;
    final logLines = selectedDeployment?.logLines ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(project.name),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: ColoredBox(
            color: AppTheme.borderColor,
            child: SizedBox(width: double.infinity, height: 2),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Deploy',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _busy ? null : () => _triggerDeploy(project),
          ),
          IconButton(
            tooltip: 'Delete Project',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _busy ? null : () => _deleteProject(project),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Hero Banner
            Container(
              height: 152,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _heroColors(project.framework),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                border: Border.all(
                  color: AppTheme.borderColor,
                  width: AppTheme.borderWidthThick,
                ),
                boxShadow: AppTheme.shadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: BrutalBadge(
                          label:
                              '${project.frameworkLabel} • ${project.staticModeLabel}',
                          backgroundColor: AppTheme.backgroundColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      BrutalBadge(
                        label: (selectedDeployment?.status ?? project.status)
                            .label,
                        backgroundColor: AppTheme.secondaryColor,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.whiteColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (project.displayRepo.isNotEmpty)
                        Text(
                          project.displayRepo,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.backgroundColor,
                            fontSize: 12.5,
                            fontFamily: 'monospace',
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Live URL Card (only if backend returned a URL)
            if (liveUrl.isNotEmpty) ...[
              BrutalCard(
                child: ListTile(
                  leading:
                      const Icon(Icons.public, color: AppTheme.primaryColor),
                  title: Text(
                    liveUrl,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  subtitle: Text(
                    project.cloudProvider.isNotEmpty
                        ? 'Served via ${project.cloudProvider.toUpperCase()}'
                        : 'Live deployment URL',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: liveUrl));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Live URL copied to clipboard'),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Configuration Card
            BrutalCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Deployment Configuration',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(label: 'Branch', value: project.branch),
                  _InfoRow(
                    label: 'Cloud Provider',
                    value: project.cloudProvider.isNotEmpty
                        ? project.cloudProvider.toUpperCase()
                        : (state.cloudProvider?.shortBadge ?? '—'),
                  ),
                  _InfoRow(
                    label: 'Deploy Mode',
                    value: selectedDeployment != null &&
                            selectedDeployment.deployMode != DeployMode.unknown
                        ? selectedDeployment.deployMode.label
                        : project.staticModeLabel,
                  ),
                  _InfoRow(
                    label: 'Build Command',
                    value: project.buildCommand.isNotEmpty
                        ? project.buildCommand
                        : 'Auto / None',
                  ),
                  _InfoRow(
                    label: 'Output Directory',
                    value: project.outputDir.isNotEmpty
                        ? project.outputDir
                        : 'Auto',
                  ),
                  if (project.rootDir.isNotEmpty)
                    _InfoRow(label: 'Root Directory', value: project.rootDir),
                  _InfoRow(
                    label: 'Env Variables',
                    value: '${project.envVars.length} configured',
                  ),
                  if (selectedDeployment?.instanceId.isNotEmpty == true)
                    _InfoRow(
                      label: 'Builder VM',
                      value: selectedDeployment!.instanceId,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Build Logs Terminal
            Container(
              decoration: AppTheme.brutalBox(
                color: AppTheme.codeSurface,
                radius: AppTheme.radiusCard,
                borderWidth: AppTheme.borderWidth,
                boxShadow: AppTheme.shadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.terminal,
                              color: AppTheme.secondaryColor,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              selectedDeployment != null
                                  ? 'Build Logs (${selectedDeployment.durationLabel})'
                                  : 'Build Logs',
                              style: const TextStyle(
                                color: AppTheme.backgroundColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                        if (selectedDeployment != null &&
                            selectedDeployment.status.isActive)
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => _cancelDeployment(selectedDeployment!),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                color: Color(0xFFFF8F87),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppTheme.textSecondary),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: selectedDeployment?.errorMessage.isNotEmpty == true
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'ERROR: ${selectedDeployment!.errorMessage}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11.5,
                                color: Color(0xFFFF8F87),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: logLines.isEmpty
                        ? Text(
                            selectedDeployment == null
                                ? 'No deployments yet. Trigger one below.'
                                : (selectedDeployment.status.isActive
                                    ? 'Waiting for builder logs...'
                                    : 'No log output recorded for this deployment.'),
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11.5,
                              color: AppTheme.backgroundColor,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: logLines.map((log) {
                              final color = switch (log.level) {
                                'success' => AppTheme.limeAccent,
                                'warn' => AppTheme.secondaryColor,
                                'error' => const Color(0xFFFF8F87),
                                _ => AppTheme.backgroundColor,
                              };
                              final prefix = log.timestamp.isNotEmpty
                                  ? '[${log.timestamp}] '
                                  : '';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 5),
                                child: Text(
                                  '$prefix${log.message}',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11.5,
                                    color: color,
                                    height: 1.4,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ],
              ),
            ),

            // Deployment History
            if (deployments.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Deployment History',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              ...deployments.map((dep) {
                final isSelected = selectedDeployment?.id == dep.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: BrutalCard(
                    color: isSelected
                        ? AppTheme.secondarySoft
                        : AppTheme.surfaceColor,
                    onTap: () => setState(() => _selectedDeploymentId = dep.id),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${dep.status.label} • ${dep.branch.isNotEmpty ? dep.branch : project.branch}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                ),
                              ),
                              Text(
                                '${dep.triggeredAgoLabel} • ${dep.durationLabel}${dep.deployMode != DeployMode.unknown ? " • ${dep.deployMode.label}" : ""}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (dep.shortCommit.isNotEmpty)
                          BrutalBadge(
                            label: dep.shortCommit,
                            backgroundColor: AppTheme.whiteColor,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 18),

            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radiusButton),
                boxShadow: AppTheme.shadow,
              ),
              child: ElevatedButton.icon(
                onPressed: _busy ? null : () => _triggerDeploy(project),
                icon: const Icon(Icons.rocket_launch_rounded),
                label: Text(_busy ? 'Working...' : 'Trigger New Deployment'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
                color: AppTheme.foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
