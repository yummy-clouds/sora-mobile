import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../projects/providers/projects_provider.dart';
import '../models/connection_model.dart';
import '../providers/connections_provider.dart';
import '../providers/profile_provider.dart';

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

  Widget _buildNetworkCard(BuildContext context, WidgetRef ref) {
    final network = ref.watch(networkProvider);
    final notifier = ref.read(networkProvider.notifier);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Network',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Friends, pending invites & mutual connections',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                IconButton(
                  tooltip: 'Refresh network',
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  onPressed: () => notifier.refreshAll(),
                ),
              ],
            ),
            if (network.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              if (network.receivedRequests.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Invitations (${network.receivedRequests.length})',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                ...network.receivedRequests.map(
                  (req) => _NetworkTile(
                    conn: req,
                    onTap: () => context.push('/profile/${req.user.username}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Decline',
                          icon: const Icon(Icons.close, color: AppTheme.errorColor),
                          onPressed: () async {
                            final err = await notifier.rejectConnection(req.id);
                            if (context.mounted && err != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(err)),
                              );
                            }
                          },
                        ),
                        IconButton(
                          tooltip: 'Accept',
                          icon: const Icon(Icons.check_circle, color: AppTheme.successColor),
                          onPressed: () async {
                            final err = await notifier.acceptConnection(req.id);
                            if (context.mounted) {
                              ref.invalidate(myProfileProvider);
                              if (err != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(err)),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (network.sentRequests.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Sent Requests (${network.sentRequests.length})',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                ...network.sentRequests.map(
                  (req) => _NetworkTile(
                    conn: req,
                    onTap: () => context.push('/profile/${req.user.username}'),
                    trailing: TextButton(
                      onPressed: () => notifier.deleteConnection(req.id),
                      child: const Text('Withdraw'),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                'Connections (${network.connections.length})',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              if (network.connections.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No connections yet. Search developers and tap Connect on their profile.',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
                  ),
                )
              else
                ...network.connections.map(
                  (conn) => _NetworkTile(
                    conn: conn,
                    onTap: () => context.push('/profile/${conn.user.username}'),
                    trailing: IconButton(
                      tooltip: 'Remove connection',
                      icon: const Icon(Icons.person_remove_outlined, size: 19),
                      onPressed: () async {
                        final err = await notifier.deleteConnection(conn.id);
                        if (context.mounted) {
                          ref.invalidate(myProfileProvider);
                          if (err != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(err)),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ),
            ],
          ],
        ),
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

  Future<void> _connectGitHubDialog(BuildContext context, WidgetRef ref) async {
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
              'Enter a Personal Access Token (repo scope) or use the OAuth URL from the server.',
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
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? 'GitHub connected!')),
      );
    }
  }

  Widget _buildGitHubCard(BuildContext context, WidgetRef ref) {
    final projectsState = ref.watch(projectsProvider);
    final gh = projectsState.githubStatus;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'GitHub',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const Text(
              'Import repos and deploy static HTML, React & Next.js sites',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF24292E).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.code_rounded,
                    color: Color(0xFF24292E),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'GitHub',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (gh.connected)
                            const Icon(
                              Icons.verified,
                              size: 15,
                              color: AppTheme.successColor,
                            ),
                        ],
                      ),
                      Text(
                        gh.connected
                            ? (gh.username.isNotEmpty
                                ? '@${gh.username} • ${projectsState.githubRepos.length} repos'
                                : 'Connected')
                            : 'Not connected yet',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (gh.connected)
                  TextButton(
                    onPressed: () async {
                      final err = await ref
                          .read(projectsProvider.notifier)
                          .disconnectGitHub();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(err ?? 'GitHub disconnected')),
                        );
                      }
                    },
                    child: const Text(
                      'Disconnect',
                      style: TextStyle(color: AppTheme.errorColor),
                    ),
                  )
                else
                  FilledButton(
                    onPressed: projectsState.isConnectingGitHub
                        ? null
                        : () => _connectGitHubDialog(context, ref),
                    child: const Text('Connect'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(connectionsProvider);
    final networkCount =
        ref.watch(networkProvider.select((s) => s.connections.length));
    final ghConnected =
        ref.watch(projectsProvider.select((s) => s.githubStatus.connected));
    final connectedCount =
        all.where((c) => c.id != 'github' && c.isConnected).length +
            (ghConnected ? 1 : 0);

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
                        '$networkCount friends • $connectedCount/${all.length} accounts',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Manage LinkedIn-style connections and linked developer platforms.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildNetworkCard(context, ref),
          const SizedBox(height: 12),
          _buildGitHubCard(context, ref),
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

class _NetworkTile extends StatelessWidget {
  final NetworkConnectionModel conn;
  final VoidCallback onTap;
  final Widget trailing;

  const _NetworkTile({
    required this.conn,
    required this.onTap,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = conn.user.resolvedAvatarUrl;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: AppTheme.primarySoft,
        backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
        child: avatar.isEmpty
            ? Text(
                conn.user.displayName.isNotEmpty
                    ? conn.user.displayName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              )
            : null,
      ),
      title: Text(
        conn.user.displayName,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      subtitle: Text(
        '@${conn.user.username}',
        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
      ),
      trailing: trailing,
    );
  }
}
