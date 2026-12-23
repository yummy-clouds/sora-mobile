import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../components/brutal_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../model/project_model.dart';
import '../providers/projects_provider.dart';

class ProjectsScreen extends ConsumerWidget {
  const ProjectsScreen({super.key});

  static const List<String> _filters = ['All', 'React', 'Next.js', 'Live', 'Building'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allProjects = ref.watch(projectsProvider);
    final filtered = ref.watch(filteredProjectsProvider);
    final activeFilter = ref.watch(projectsFilterProvider);

    final liveCount =
        allProjects.where((p) => p.status == DeploymentStatus.live).length;
    final buildingCount =
        allProjects.where((p) => p.status == DeploymentStatus.building).length;
    final totalVisits = allProjects.fold<int>(0, (sum, p) => sum + p.monthlyVisits);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Static web deployments hero banner
                  BrutalCard(
                    color: AppTheme.primaryColor,
                    borderWidth: AppTheme.borderWidthThick,
                    shadow: AppTheme.shadow,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Static Deployments',
                                    style: TextStyle(
                                      color: AppTheme.whiteColor,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'React & Next.js static web pages only',
                                    style: TextStyle(
                                      color: AppTheme.backgroundColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const BrutalBadge(
                              label: 'Edge CDN',
                              icon: Icons.bolt,
                              backgroundColor: AppTheme.secondaryColor,
                              foregroundColor: AppTheme.foregroundColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _SummaryMetric(
                                label: 'Sites', value: '${allProjects.length}'),
                            _SummaryMetric(label: 'Live', value: '$liveCount'),
                            _SummaryMetric(
                                label: 'Building', value: '$buildingCount'),
                            _SummaryMetric(
                              label: 'Visits/mo',
                              value: '${(totalVisits / 1000).toStringAsFixed(1)}k',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Filter Chips
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final label = _filters[index];
                        final selected = activeFilter == label;
                        return ChoiceChip(
                          label: Text(label),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) =>
                              ref.read(projectsFilterProvider.notifier).state = label,
                          selectedColor: AppTheme.primaryColor,
                          backgroundColor: AppTheme.surfaceColor,
                          side: const BorderSide(
                            color: AppTheme.borderColor,
                            width: 1.5,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? AppTheme.whiteColor
                                : AppTheme.foregroundColor,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'No deployments in this category.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  return _ProjectCard(project: filtered[index]);
                },
              ),
            ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusButton),
          boxShadow: AppTheme.shadowSm,
        ),
        child: FloatingActionButton.extended(
          onPressed: () => context.push('/deploy-project'),
          icon: const Icon(Icons.rocket_launch_rounded),
          label: const Text('Deploy'),
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusButton),
          border: Border.all(color: AppTheme.borderColor, width: 1.5),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: AppTheme.foregroundColor,
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectCard extends ConsumerWidget {
  final ProjectModel project;

  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BrutalCard(
      shadow: AppTheme.shadow,
      onTap: () => context.push('/projects/${project.id}'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mini browser preview thumbnail
              Container(
                width: 68,
                height: 54,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: project.previewColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusButton),
                  border: Border.all(color: AppTheme.borderColor, width: 2),
                ),
                padding: const EdgeInsets.all(7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(
                        3,
                        (i) => Container(
                          margin: const EdgeInsets.only(right: 3),
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: AppTheme.backgroundColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppTheme.whiteColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 22,
                          height: 3,
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            project.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StatusPill(status: project.status),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      project.liveUrl,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontFamily: 'monospace',
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        BrutalBadge(
                          label: project.frameworkLabel,
                          backgroundColor:
                              project.framework == ProjectFramework.react
                                  ? AppTheme.secondaryColor
                                  : AppTheme.foregroundColor,
                          foregroundColor:
                              project.framework == ProjectFramework.react
                                  ? AppTheme.foregroundColor
                                  : AppTheme.backgroundColor,
                        ),
                        BrutalBadge(
                          label: project.staticModeLabel,
                          backgroundColor: AppTheme.softColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.commit_rounded,
                size: 15,
                color: AppTheme.textSecondary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${project.commitHash} • ${project.commitMessage}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                '${project.branch} • ${project.lastDeployedLabel} • ${project.buildDuration}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => context.push('/projects/${project.id}'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Text('Logs'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      ref
                          .read(projectsProvider.notifier)
                          .redeployProject(project.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Redeployed ${project.name}')),
                      );
                    },
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.refresh, size: 15),
                    label: const Text('Redeploy'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final DeploymentStatus status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color, bg) = switch (status) {
      DeploymentStatus.live => (
          'LIVE',
          AppTheme.successColor,
          AppTheme.successSoft
        ),
      DeploymentStatus.building => (
          'BUILD',
          AppTheme.warningColor,
          AppTheme.warningSoft
        ),
      DeploymentStatus.failed => ('FAIL', AppTheme.errorColor, AppTheme.errorSoft),
      DeploymentStatus.queued => (
          'QUEUE',
          AppTheme.primaryColor,
          AppTheme.secondarySoft
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
        border: Border.all(color: AppTheme.borderColor, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
