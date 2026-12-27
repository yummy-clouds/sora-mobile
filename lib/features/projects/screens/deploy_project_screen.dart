import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../components/brutal_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../model/project_model.dart';
import '../providers/projects_provider.dart';

class DeployProjectScreen extends ConsumerStatefulWidget {
  const DeployProjectScreen({super.key});

  @override
  ConsumerState<DeployProjectScreen> createState() =>
      _DeployProjectScreenState();
}

class _DeployProjectScreenState extends ConsumerState<DeployProjectScreen> {
  final _nameController = TextEditingController();
  final _repoController = TextEditingController();
  final _branchController = TextEditingController(text: 'main');
  final _rootDirController = TextEditingController();
  final _buildCmdController = TextEditingController();
  final _outputDirController = TextEditingController();

  ProjectFramework _framework = ProjectFramework.auto;
  GitHubRepoModel? _selectedRepo;
  final List<Map<String, String>> _envVars = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final notifier = ref.read(projectsProvider.notifier);
      await notifier.fetchCloudProvider();
      await notifier.fetchGitHubStatus();
      if (mounted && ref.read(projectsProvider).githubStatus.connected) {
        await notifier.fetchGitHubRepos();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _repoController.dispose();
    _branchController.dispose();
    _rootDirController.dispose();
    _buildCmdController.dispose();
    _outputDirController.dispose();
    super.dispose();
  }

  void _selectRepo(GitHubRepoModel repo) {
    setState(() {
      _selectedRepo = repo;
      _repoController.text =
          repo.cloneUrl.isNotEmpty ? repo.cloneUrl : repo.fullName;
      _nameController.text = repo.name;
      _branchController.text = repo.defaultBranch;
    });
  }

  void _selectFramework(ProjectFramework framework) {
    setState(() {
      _framework = framework;
      _buildCmdController.text = framework.defaultBuildCommand;
      _outputDirController.text = framework.defaultOutputDir;
    });
  }

  Future<void> _connectGitHubDialog() async {
    final tokenCtrl = TextEditingController();
    final token = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Connect GitHub'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter a GitHub Personal Access Token (repo scope) to list and deploy repositories.',
              style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: tokenCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Personal Access Token',
                hintText: 'ghp_...',
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () async {
                  final (url, err) = await ref
                      .read(projectsProvider.notifier)
                      .getGitHubAuthUrl();
                  if (url != null && url.isNotEmpty) {
                    await Clipboard.setData(ClipboardData(text: url));
                  }
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(
                        content: Text(
                          err ?? 'GitHub OAuth URL copied to clipboard',
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.open_in_new_rounded, size: 15),
                label: const Text('Copy OAuth URL'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, tokenCtrl.text.trim()),
            child: const Text('Connect'),
          ),
        ],
      ),
    );
    tokenCtrl.dispose();
    if (token == null || token.isEmpty) return;

    final err = await ref
        .read(projectsProvider.notifier)
        .connectGitHubWithToken(token);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? 'GitHub connected!')),
    );
  }

  void _addEnvDialog() {
    final keyCtrl = TextEditingController();
    final valCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Environment Variable'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: keyCtrl,
              decoration: const InputDecoration(
                labelText: 'Key',
                hintText: 'VITE_API_URL',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: valCtrl,
              decoration: const InputDecoration(
                labelText: 'Value',
                hintText: 'https://...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final k = keyCtrl.text.trim();
              if (k.isNotEmpty) {
                setState(() {
                  _envVars.add({'key': k, 'value': valCtrl.text.trim()});
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _deploy() async {
    final name = _nameController.text.trim();
    final repoInput = _repoController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a project name')),
      );
      return;
    }
    if (repoInput.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select or enter a GitHub repository')),
      );
      return;
    }

    String repoUrl = '';
    String repoFullName = _selectedRepo?.fullName ?? '';
    if (repoInput.startsWith('http://') || repoInput.startsWith('https://')) {
      repoUrl = repoInput;
      if (repoFullName.isEmpty) {
        final match = RegExp(r'github\.com[:/]([^/]+/[^/]+?)(?:\.git)?/?$')
            .firstMatch(repoInput);
        if (match != null) {
          repoFullName = match.group(1)!;
        }
      }
    } else {
      repoFullName = repoInput;
      repoUrl = 'https://github.com/$repoInput';
    }

    final envMap = <String, String>{};
    for (final row in _envVars) {
      final k = row['key']?.trim() ?? '';
      if (k.isNotEmpty) envMap[k] = row['value'] ?? '';
    }

    setState(() => _isSubmitting = true);
    final notifier = ref.read(projectsProvider.notifier);

    final (project, createErr) = await notifier.createProject(
      name: name,
      repoUrl: repoUrl,
      repoFullName: repoFullName,
      branch: _branchController.text.trim(),
      framework: _framework,
      buildCommand: _buildCmdController.text.trim(),
      outputDir: _outputDirController.text.trim(),
      rootDir: _rootDirController.text.trim(),
      envVars: envMap,
    );

    if (!mounted) return;
    if (createErr != null || project == null) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(createErr ?? 'Could not create project.')),
      );
      return;
    }

    final (_, deployErr) = await notifier.triggerDeployment(
      project.id,
      branch: _branchController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deployErr ?? 'Deployment started for ${project.name}!',
        ),
      ),
    );
    context.pushReplacement('/projects/${project.id}');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectsProvider);
    final providerInfo = state.cloudProvider;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deploy Site'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: ColoredBox(
            color: AppTheme.borderColor,
            child: SizedBox(width: double.infinity, height: 2),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Dynamic Cloud Provider Info Banner
            BrutalCard(
              color: AppTheme.secondarySoft,
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.cloud_outlined,
                    size: 18,
                    color: AppTheme.foregroundColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      providerInfo != null
                          ? 'Active backend: ${providerInfo.displayName}. Static HTML/CSS/JS uploads directly to storage; React & Next.js build on an ephemeral VM and sync to bucket storage.'
                          : 'Static HTML/CSS/JS uploads directly to storage; React & Next.js build on an ephemeral VM configured by the server (CLOUD_PROVIDER).',
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Step 1: GitHub Connection & Repository
            BrutalCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '1. Source Repository',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (state.githubStatus.connected)
                        TextButton.icon(
                          onPressed: state.isLoadingRepos
                              ? null
                              : () => ref
                                  .read(projectsProvider.notifier)
                                  .fetchGitHubRepos(),
                          icon: const Icon(Icons.refresh_rounded, size: 15),
                          label: const Text('Refresh'),
                        )
                      else
                        TextButton.icon(
                          onPressed: state.isConnectingGitHub
                              ? null
                              : _connectGitHubDialog,
                          icon: const Icon(Icons.link_rounded, size: 15),
                          label: const Text('Connect GitHub'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (state.isLoadingRepos)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: LinearProgressIndicator(),
                    )
                  else if (state.reposError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        state.reposError!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.errorColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else if (state.githubRepos.isNotEmpty) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: state.githubRepos.map((repo) {
                        final selected = _selectedRepo?.id == repo.id;
                        return ChoiceChip(
                          label: Text(repo.name),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) => _selectRepo(repo),
                          selectedColor: AppTheme.secondaryColor,
                          backgroundColor: AppTheme.whiteColor,
                          labelStyle: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.foregroundColor,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _repoController,
                    onChanged: (_) => setState(() => _selectedRepo = null),
                    decoration: const InputDecoration(
                      labelText: 'GitHub Repository (owner/repo or URL) *',
                      hintText: 'https://github.com/owner/repo',
                      prefixIcon: Icon(Icons.code_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Project Name *',
                            hintText: 'my-portfolio',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _branchController,
                          decoration: const InputDecoration(
                            labelText: 'Branch',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Step 2: Framework Preset (Auto / Static / React / Next.js)
            BrutalCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2. Framework Preset',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.48,
                    children: [
                      _FrameworkCard(
                        title: 'Auto-detect',
                        subtitle: 'Server inspects repo',
                        badge: 'auto',
                        icon: Icons.auto_fix_high_rounded,
                        accent: AppTheme.primaryColor,
                        selected: _framework == ProjectFramework.auto,
                        onTap: () => _selectFramework(ProjectFramework.auto),
                      ),
                      _FrameworkCard(
                        title: 'Static HTML',
                        subtitle: 'Direct bucket upload',
                        badge: 'direct',
                        icon: Icons.html_rounded,
                        accent: AppTheme.successColor,
                        selected: _framework == ProjectFramework.staticSite,
                        onTap: () =>
                            _selectFramework(ProjectFramework.staticSite),
                      ),
                      _FrameworkCard(
                        title: 'React',
                        subtitle: 'SPA via ephemeral VM',
                        badge: 'dist/',
                        icon: Icons.blur_circular_rounded,
                        accent: AppTheme.primaryColor,
                        selected: _framework == ProjectFramework.react,
                        onTap: () => _selectFramework(ProjectFramework.react),
                      ),
                      _FrameworkCard(
                        title: 'Next.js',
                        subtitle: 'Static export via VM',
                        badge: 'out/',
                        icon: Icons.layers_rounded,
                        accent: AppTheme.foregroundColor,
                        selected: _framework == ProjectFramework.nextjs,
                        onTap: () => _selectFramework(ProjectFramework.nextjs),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Step 3: Build Settings
            BrutalCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '3. Build Configuration (Optional)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _rootDirController,
                    decoration: const InputDecoration(
                      labelText: 'Root Directory',
                      hintText: 'Leave empty for repository root',
                      prefixIcon: Icon(Icons.folder_open_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _buildCmdController,
                    decoration: const InputDecoration(
                      labelText: 'Build Command',
                      hintText: 'e.g. npm run build (blank for auto/static)',
                      prefixIcon: Icon(Icons.terminal),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _outputDirController,
                    decoration: const InputDecoration(
                      labelText: 'Static Output Directory',
                      hintText: 'e.g. dist, out, or .',
                      prefixIcon: Icon(Icons.output_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Environment Variables',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _addEnvDialog,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  if (_envVars.isEmpty)
                    const Text(
                      'No environment variables configured.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    )
                  else
                    ..._envVars.asMap().entries.map((entry) {
                      final i = entry.key;
                      final env = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.whiteColor,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusInput),
                          border: Border.all(
                            color: AppTheme.borderColor,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${env['key']} = ${env['value']}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () =>
                                  setState(() => _envVars.removeAt(i)),
                            ),
                          ],
                        ),
                      );
                    }),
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
                onPressed: _isSubmitting ? null : _deploy,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppTheme.whiteColor,
                        ),
                      )
                    : const Icon(Icons.rocket_launch_rounded),
                label: Text(
                  _isSubmitting
                      ? 'Creating & Deploying...'
                      : 'Create & Deploy ${_framework.label}',
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _FrameworkCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  const _FrameworkCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: selected ? AppTheme.secondaryColor : AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusInput),
          border: Border.all(
            color: AppTheme.borderColor,
            width: selected ? 2.5 : 1.5,
          ),
          boxShadow: selected ? AppTheme.shadowSm : const [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: accent, size: 22),
                BrutalBadge(
                  label: badge,
                  backgroundColor: AppTheme.backgroundColor,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
