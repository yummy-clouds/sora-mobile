import 'package:flutter/material.dart';

enum ConnectionCategory { github, coding, linkedin, email }

class ConnectionItem {
  final String id;
  final String name;
  final String handle;
  final String subtitle;
  final ConnectionCategory category;
  final Color accentColor;
  final IconData icon;
  final bool isConnected;
  final String statLabel;

  const ConnectionItem({
    required this.id,
    required this.name,
    required this.handle,
    required this.subtitle,
    required this.category,
    required this.accentColor,
    required this.icon,
    required this.isConnected,
    this.statLabel = '',
  });

  ConnectionItem copyWith({
    bool? isConnected,
    String? handle,
  }) {
    return ConnectionItem(
      id: id,
      name: name,
      handle: handle ?? this.handle,
      subtitle: subtitle,
      category: category,
      accentColor: accentColor,
      icon: icon,
      isConnected: isConnected ?? this.isConnected,
      statLabel: statLabel,
    );
  }
}
