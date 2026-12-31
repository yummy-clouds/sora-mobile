import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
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

class NetworkState {
  final List<NetworkConnectionModel> connections;
  final List<NetworkConnectionModel> receivedRequests;
  final List<NetworkConnectionModel> sentRequests;
  final bool isLoading;
  final String? error;

  const NetworkState({
    this.connections = const [],
    this.receivedRequests = const [],
    this.sentRequests = const [],
    this.isLoading = false,
    this.error,
  });

  NetworkState copyWith({
    List<NetworkConnectionModel>? connections,
    List<NetworkConnectionModel>? receivedRequests,
    List<NetworkConnectionModel>? sentRequests,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return NetworkState(
      connections: connections ?? this.connections,
      receivedRequests: receivedRequests ?? this.receivedRequests,
      sentRequests: sentRequests ?? this.sentRequests,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class NetworkNotifier extends StateNotifier<NetworkState> {
  final ApiClient _apiClient;
  final bool _isDemo;

  NetworkNotifier(this._apiClient, {this._isDemo = false})
      : super(const NetworkState()) {
    refreshAll();
  }

  Future<void> refreshAll() async {
    if (_isDemo) {
      state = state.copyWith(isLoading: false, clearError: true);
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait([
        _apiClient.get(ApiConstants.connections),
        _apiClient.get(
          ApiConstants.connectionRequests,
          queryParameters: {'type': 'received'},
        ),
        _apiClient.get(
          ApiConstants.connectionRequests,
          queryParameters: {'type': 'sent'},
        ),
      ]);

      List<NetworkConnectionModel> parseList(dynamic data, String key) {
        if (data is Map<String, dynamic> && data[key] is List) {
          return (data[key] as List)
              .whereType<Map<String, dynamic>>()
              .map(NetworkConnectionModel.fromJson)
              .toList();
        }
        return [];
      }

      state = state.copyWith(
        connections: parseList(results[0].data, 'connections'),
        receivedRequests: parseList(results[1].data, 'requests'),
        sentRequests: parseList(results[2].data, 'requests'),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ApiClient.getErrorMessage(e),
      );
    }
  }

  Future<(bool, String?)> followUser(String username) async {
    if (_isDemo) return (true, null);
    try {
      final res = await _apiClient.post(ApiConstants.profileFollow(username));
      return (res.statusCode == 200, null);
    } catch (e) {
      return (false, ApiClient.getErrorMessage(e));
    }
  }

  Future<(bool, String?)> unfollowUser(String username) async {
    if (_isDemo) return (true, null);
    try {
      final res = await _apiClient.delete(ApiConstants.profileFollow(username));
      return (res.statusCode == 200, null);
    } catch (e) {
      return (false, ApiClient.getErrorMessage(e));
    }
  }

  Future<(NetworkConnectionModel?, String?)> sendConnectionRequest(String username) async {
    if (_isDemo) return (null, null);
    try {
      final res = await _apiClient.post(ApiConstants.profileConnect(username));
      if (res.statusCode == 200 || res.statusCode == 201) {
        final model = NetworkConnectionModel.fromJson(res.data as Map<String, dynamic>);
        await refreshAll();
        return (model, null);
      }
      return (null, 'Failed to send connection request.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  Future<String?> removeConnectionByUsername(String username) async {
    if (_isDemo) return null;
    try {
      await _apiClient.delete(ApiConstants.profileConnect(username));
      await refreshAll();
      return null;
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }

  Future<String?> acceptConnection(String connectionId) async {
    if (_isDemo) return null;
    try {
      await _apiClient.post(ApiConstants.connectionAccept(connectionId));
      await refreshAll();
      return null;
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }

  Future<String?> rejectConnection(String connectionId) async {
    if (_isDemo) return null;
    try {
      await _apiClient.post(ApiConstants.connectionReject(connectionId));
      await refreshAll();
      return null;
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }

  Future<String?> deleteConnection(String connectionId) async {
    if (_isDemo) return null;
    try {
      await _apiClient.delete(ApiConstants.connectionById(connectionId));
      await refreshAll();
      return null;
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }
}

final networkProvider = StateNotifierProvider<NetworkNotifier, NetworkState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final isDemo = ref.watch(demoModeProvider);
  return NetworkNotifier(apiClient, isDemo: isDemo);
});

final followersProvider =
    FutureProvider.family<List<UserSummaryModel>, String>((ref, username) async {
  final isDemo = ref.watch(demoModeProvider);
  if (isDemo) return const [];
  final apiClient = ref.watch(apiClientProvider);
  final res = await apiClient.get(ApiConstants.profileFollowers(username));
  if (res.data is Map<String, dynamic> && res.data['followers'] is List) {
    return (res.data['followers'] as List)
        .whereType<Map<String, dynamic>>()
        .map(UserSummaryModel.fromJson)
        .toList();
  }
  return const [];
});

final followingProvider =
    FutureProvider.family<List<UserSummaryModel>, String>((ref, username) async {
  final isDemo = ref.watch(demoModeProvider);
  if (isDemo) return const [];
  final apiClient = ref.watch(apiClientProvider);
  final res = await apiClient.get(ApiConstants.profileFollowing(username));
  if (res.data is Map<String, dynamic> && res.data['following'] is List) {
    return (res.data['following'] as List)
        .whereType<Map<String, dynamic>>()
        .map(UserSummaryModel.fromJson)
        .toList();
  }
  return const [];
});
