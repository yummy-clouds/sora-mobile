import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../components/brutal_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../model/project_model.dart';
import '../providers/projects_provider.dart';

class ProjectDetailScreen extends ConsumerWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);
    final project = projects.where((p) => p.id == projectId).firstOrNull;

    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Project')),
        body: const Center(child: Text('Project not found')),
      );
    }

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
            tooltip: 'Redeploy',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.read(projectsProvider.notifier).redeployProject(project.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('Triggered redeploy for ${project.name}')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Preview Hero
          Container(
            height: 152,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: project.previewColors,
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
                    BrutalBadge(
                      label:
                          '${project.frameworkLabel} • ${project.staticModeLabel}',
                      backgroundColor: AppTheme.backgroundColor,
                    ),
                    BrutalBadge(
                      label: project.status.name.toUpperCase(),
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
                    Text(
                      project.repoName,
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

          // Live URL copy card
          BrutalCard(
            child: ListTile(
              leading: const Icon(Icons.public, color: AppTheme.primaryColor),
              title: Text(
                project.liveUrl,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryColor,
                ),
              ),
              subtitle: const Text('Production static edge URL'),
              trailing: IconButton(
                icon: const Icon(Icons.copy, size: 18),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: project.liveUrl));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('URL copied to clipboard')),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Build Metadata Grid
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
                _InfoRow(label: 'Build Command', value: project.buildCommand),
                _InfoRow(
                    label: 'Output Directory', value: '/${project.outputDir}'),
                _InfoRow(label: 'Build Duration', value: project.buildDuration),
                _InfoRow(
                    label: 'Last Deployed', value: project.lastDeployedLabel),
                _InfoRow(
                    label: 'Env Variables',
                    value: '${project.envCount} configured'),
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
                      const Row(
                        children: [
                          Icon(Icons.terminal,
                              color: AppTheme.secondaryColor, size: 16),
                          SizedBox(width: 8),
                          Text(
                            'Build Logs',
                            style: TextStyle(
                              color: AppTheme.backgroundColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                      if (project.status == DeploymentStatus.building)
                        TextButton(
                          onPressed: () {
                            ref
                                .read(projectsProvider.notifier)
                                .markProjectLive(project.id);
                          },
                          child: const Text(
                            'Simulate Finish',
                            style: TextStyle(
                              color: AppTheme.limeAccent,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: project.buildLogs.map((log) {
                      final color = switch (log.level) {
                        'success' => AppTheme.limeAccent,
                        'warn' => AppTheme.secondaryColor,
                        'error' => const Color(0xFFFF8F87),
                        _ => AppTheme.backgroundColor,
                      };
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '[${log.timestamp}] ${log.message}',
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
          const SizedBox(height: 20),

          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusButton),
              boxShadow: AppTheme.shadow,
            ),
            child: ElevatedButton.icon(
              onPressed: () {
                ref.read(projectsProvider.notifier).redeployProject(project.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('${project.name} redeployed successfully')),
                );
              },
              icon: const Icon(Icons.rocket_launch_rounded),
              label: const Text('Trigger New Deployment'),
            ),
          ),
        ],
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
