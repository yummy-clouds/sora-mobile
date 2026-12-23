import 'package:flutter/material.dart';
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
  final _nameController = TextEditingController(text: 'sora-landing');
  final _repoController = TextEditingController(text: 'alexrivera/sora-landing');
  final _branchController = TextEditingController(text: 'main');
  final _buildCmdController = TextEditingController(text: 'next build');
  final _outputDirController = TextEditingController(text: 'out');

  ProjectFramework _framework = ProjectFramework.nextjs;
  final List<String> _suggestedRepos = const [
    'alexrivera/sora-landing',
    'alexrivera/quiz-spa',
    'alexrivera/css-playground',
  ];

  final List<Map<String, String>> _envVars = [
    {'key': 'NEXT_PUBLIC_SITE_URL', 'value': 'https://sora-landing.sora.app'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _repoController.dispose();
    _branchController.dispose();
    _buildCmdController.dispose();
    _outputDirController.dispose();
    super.dispose();
  }

  void _selectFramework(ProjectFramework framework) {
    setState(() {
      _framework = framework;
      if (framework == ProjectFramework.react) {
        _buildCmdController.text = 'npm run build';
        _outputDirController.text = 'dist';
      } else {
        _buildCmdController.text = 'next build';
        _outputDirController.text = 'out';
      }
    });
  }

  void _addEnvDialog() {
    final keyCtrl = TextEditingController();
    final valCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Environment Variable'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: keyCtrl,
              decoration:
                  const InputDecoration(labelText: 'Key', hintText: 'VITE_API_URL'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: valCtrl,
              decoration:
                  const InputDecoration(labelText: 'Value', hintText: 'https://...'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (keyCtrl.text.trim().isNotEmpty) {
                setState(() {
                  _envVars.add({
                    'key': keyCtrl.text.trim(),
                    'value': valCtrl.text.trim(),
                  });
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

  void _deploy() {
    final project = ref.read(projectsProvider.notifier).deployProject(
          name: _nameController.text,
          repoName: _repoController.text,
          branch: _branchController.text,
          framework: _framework,
          buildCommand: _buildCmdController.text,
          outputDir: _outputDirController.text,
          envCount: _envVars.length,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text('Deploying ${project.name} (${project.frameworkLabel})...'),
      ),
    );
    context.pushReplacement('/projects/${project.id}');
  }

  @override
  Widget build(BuildContext context) {
    final slug = _nameController.text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-]'), '-');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deploy Static Site'),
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
            // Guardrail Banner
            BrutalCard(
              color: AppTheme.secondarySoft,
              padding: const EdgeInsets.all(12),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      size: 18, color: AppTheme.foregroundColor),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Static web pages only: Sora builds and serves React (SPA) and Next.js (output: "export") sites on the edge CDN. Server-side API routes are not supported.',
                      style: TextStyle(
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

            // Step 1: Repository
            BrutalCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1. Source Repository',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _suggestedRepos.map((repo) {
                      final selected = _repoController.text == repo;
                      return ChoiceChip(
                        label: Text(repo.split('/').last),
                        selected: selected,
                        showCheckmark: false,
                        onSelected: (_) {
                          setState(() {
                            _repoController.text = repo;
                            _nameController.text = repo.split('/').last;
                          });
                        },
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
                  TextField(
                    controller: _repoController,
                    decoration: const InputDecoration(
                      labelText: 'GitHub Repository',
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
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Project Name',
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
                  const SizedBox(height: 8),
                  Text(
                    'Preview URL: https://${slug.isEmpty ? "your-site" : slug}.sora.app',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontFamily: 'monospace',
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Step 2: Framework (React or Next.js only)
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
                  Row(
                    children: [
                      Expanded(
                        child: _FrameworkCard(
                          title: 'React',
                          subtitle: 'Static SPA (Vite / CRA)',
                          badge: 'dist/',
                          icon: Icons.blur_circular_rounded,
                          accent: AppTheme.primaryColor,
                          selected: _framework == ProjectFramework.react,
                          onTap: () => _selectFramework(ProjectFramework.react),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FrameworkCard(
                          title: 'Next.js',
                          subtitle: 'Static Export only',
                          badge: 'out/',
                          icon: Icons.layers_rounded,
                          accent: AppTheme.foregroundColor,
                          selected: _framework == ProjectFramework.nextjs,
                          onTap: () => _selectFramework(ProjectFramework.nextjs),
                        ),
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
                    '3. Build Settings',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _buildCmdController,
                    decoration: const InputDecoration(
                      labelText: 'Build Command',
                      prefixIcon: Icon(Icons.terminal),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _outputDirController,
                    decoration: const InputDecoration(
                      labelText: 'Static Output Directory',
                      prefixIcon: Icon(Icons.folder_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Environment Variables',
                        style: TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w700),
                      ),
                      TextButton.icon(
                        onPressed: _addEnvDialog,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  ..._envVars.asMap().entries.map((entry) {
                    final i = entry.key;
                    final env = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.whiteColor,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusInput),
                        border:
                            Border.all(color: AppTheme.borderColor, width: 1.5),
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
                onPressed: _deploy,
                icon: const Icon(Icons.rocket_launch_rounded),
                label: Text(
                  'Deploy ${_framework == ProjectFramework.react ? "React" : "Next.js"} Static Site',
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
        padding: const EdgeInsets.all(14),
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
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: accent, size: 24),
                BrutalBadge(
                  label: badge,
                  backgroundColor: AppTheme.backgroundColor,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
