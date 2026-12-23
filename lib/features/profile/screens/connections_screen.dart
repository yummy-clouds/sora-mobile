import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../models/connection_model.dart';
import '../providers/connections_provider.dart';

class ConnectionsScreen extends ConsumerWidget {
  const ConnectionsScreen({super.key});

  void _editConnectionDialog(
    BuildContext context,
    WidgetRef ref,
    ConnectionItem item,
  ) {
    final controller = TextEditingController(text: item.handle);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Connect ${item.name}'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: item.category == ConnectionCategory.email
                ? 'Email Address'
                : 'Handle / Profile URL',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(connectionsProvider.notifier)
                  .updateHandle(item.id, controller.text);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    WidgetRef ref,
    String title,
    String subtitle,
    List<ConnectionItem> items,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 10),
            ...items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  if (i > 0) const Divider(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: item.accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.icon, color: item.accentColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () => _editConnectionDialog(context, ref, item),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  if (item.isConnected)
                                    const Icon(
                                      Icons.verified,
                                      size: 15,
                                      color: AppTheme.successColor,
                                    ),
                                ],
                              ),
                              Text(
                                item.isConnected ? item.handle : item.subtitle,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Switch(
                        value: item.isConnected,
                        activeThumbColor: AppTheme.primaryColor,
                        onChanged: (_) {
                          ref
                              .read(connectionsProvider.notifier)
                              .toggleConnection(item.id);
                        },
                      ),
                    ],
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(connectionsProvider);
    final connectedCount = all.where((c) => c.isConnected).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connections'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.hub_rounded, color: Colors.white, size: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$connectedCount of ${all.length} connected',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'GitHub, coding platforms, LinkedIn & email power your Sora profile.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildSection(
            context,
            ref,
            'GitHub',
            'Import repos and deploy static React / Next.js projects',
            all.where((c) => c.category == ConnectionCategory.github).toList(),
          ),
          const SizedBox(height: 12),
          _buildSection(
            context,
            ref,
            'Coding Platforms',
            'Sync ratings and track upcoming contests',
            all.where((c) => c.category == ConnectionCategory.coding).toList(),
          ),
          const SizedBox(height: 12),
          _buildSection(
            context,
            ref,
            'LinkedIn',
            'Showcase experience and recruiter links',
            all.where((c) => c.category == ConnectionCategory.linkedin).toList(),
          ),
          const SizedBox(height: 12),
          _buildSection(
            context,
            ref,
            'Email',
            'Verified contact, contest reminders & AI email polish',
            all.where((c) => c.category == ConnectionCategory.email).toList(),
          ),
        ],
      ),
    );
  }
}
