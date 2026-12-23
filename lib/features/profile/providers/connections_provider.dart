import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/connection_model.dart';

class ConnectionsNotifier extends StateNotifier<List<ConnectionItem>> {
  ConnectionsNotifier() : super(_initialConnections);

  static const List<ConnectionItem> _initialConnections = [
    ConnectionItem(
      id: 'github',
      name: 'GitHub',
      handle: '@alexrivera',
      subtitle: 'Repos, contributions & static deploy source',
      category: ConnectionCategory.github,
      accentColor: Color(0xFF24292E),
      icon: Icons.code_rounded,
      isConnected: true,
      statLabel: '38 repos • 1,240 commits',
    ),
    ConnectionItem(
      id: 'leetcode',
      name: 'LeetCode',
      handle: 'alex_rivera',
      subtitle: 'DSA streak & contest rating',
      category: ConnectionCategory.coding,
      accentColor: Color(0xFFFFA116),
      icon: Icons.psychology_outlined,
      isConnected: true,
      statLabel: '412 solved • 1842 rating',
    ),
    ConnectionItem(
      id: 'codeforces',
      name: 'Codeforces',
      handle: 'arivera_cf',
      subtitle: 'Rated rounds & rank history',
      category: ConnectionCategory.coding,
      accentColor: Color(0xFF1F8ACB),
      icon: Icons.bar_chart_rounded,
      isConnected: true,
      statLabel: 'Specialist • 1495',
    ),
    ConnectionItem(
      id: 'codechef',
      name: 'CodeChef',
      handle: 'alex_cc',
      subtitle: 'Starters & star rating',
      category: ConnectionCategory.coding,
      accentColor: Color(0xFF7C4D3B),
      icon: Icons.star_outline_rounded,
      isConnected: false,
      statLabel: 'Not linked yet',
    ),
    ConnectionItem(
      id: 'linkedin',
      name: 'LinkedIn',
      handle: 'in/alex-rivera-dev',
      subtitle: 'Experience, network & recruiter reach',
      category: ConnectionCategory.linkedin,
      accentColor: Color(0xFF0077B5),
      icon: Icons.business_center_outlined,
      isConnected: true,
      statLabel: 'Profile synced',
    ),
    ConnectionItem(
      id: 'email',
      name: 'Email',
      handle: 'alex.rivera@sora.dev',
      subtitle: 'Verified identity, contest alerts & AI drafts',
      category: ConnectionCategory.email,
      accentColor: Color(0xFF4F46E5),
      icon: Icons.alternate_email_rounded,
      isConnected: true,
      statLabel: 'Verified primary',
    ),
  ];

  void toggleConnection(String id) {
    state = state.map((item) {
      if (item.id != id) return item;
      return item.copyWith(isConnected: !item.isConnected);
    }).toList();
  }

  void updateHandle(String id, String handle) {
    state = state.map((item) {
      if (item.id != id) return item;
      return item.copyWith(handle: handle.trim(), isConnected: true);
    }).toList();
  }
}

final connectionsProvider =
    StateNotifierProvider<ConnectionsNotifier, List<ConnectionItem>>((ref) {
  return ConnectionsNotifier();
});
