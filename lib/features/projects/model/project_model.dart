import 'package:flutter/material.dart';

enum ProjectFramework { react, nextjs }

enum DeploymentStatus { live, building, failed, queued }

class DeploymentLog {
  final String timestamp;
  final String message;
  final String level; // info, success, warn, error

  const DeploymentLog({
    required this.timestamp,
    required this.message,
    this.level = 'info',
  });
}

class ProjectModel {
  final String id;
  final String name;
  final String repoName;
  final String branch;
  final ProjectFramework framework;
  final String buildCommand;
  final String outputDir;
  final String liveUrl;
  final DeploymentStatus status;
  final String lastDeployedLabel;
  final String buildDuration;
  final String commitMessage;
  final String commitHash;
  final int monthlyVisits;
  final int envCount;
  final List<Color> previewColors;
  final List<DeploymentLog> buildLogs;

  const ProjectModel({
    required this.id,
    required this.name,
    required this.repoName,
    required this.branch,
    required this.framework,
    required this.buildCommand,
    required this.outputDir,
    required this.liveUrl,
    required this.status,
    required this.lastDeployedLabel,
    required this.buildDuration,
    required this.commitMessage,
    required this.commitHash,
    this.monthlyVisits = 0,
    this.envCount = 0,
    this.previewColors = const [Color(0xFF4F46E5), Color(0xFF06B6D4)],
    this.buildLogs = const [],
  });

  String get frameworkLabel =>
      framework == ProjectFramework.react ? 'React' : 'Next.js';

  String get staticModeLabel => framework == ProjectFramework.react
      ? 'Static SPA'
      : 'Static Export';

  ProjectModel copyWith({
    DeploymentStatus? status,
    String? lastDeployedLabel,
    String? buildDuration,
    List<DeploymentLog>? buildLogs,
  }) {
    return ProjectModel(
      id: id,
      name: name,
      repoName: repoName,
      branch: branch,
      framework: framework,
      buildCommand: buildCommand,
      outputDir: outputDir,
      liveUrl: liveUrl,
      status: status ?? this.status,
      lastDeployedLabel: lastDeployedLabel ?? this.lastDeployedLabel,
      buildDuration: buildDuration ?? this.buildDuration,
      commitMessage: commitMessage,
      commitHash: commitHash,
      monthlyVisits: monthlyVisits,
      envCount: envCount,
      previewColors: previewColors,
      buildLogs: buildLogs ?? this.buildLogs,
    );
  }
}
