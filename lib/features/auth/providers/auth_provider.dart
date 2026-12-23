import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../models/auth_state.dart';
import '../models/user_model.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return ApiClient(tokenStorage: tokenStorage);
});

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  AuthNotifier(this._apiClient, this._tokenStorage)
      : super(AuthState.initial()) {
    checkAuthSession();
  }

  Future<void> checkAuthSession() async {
    state = AuthState.loading();
    try {
      final token = await _tokenStorage.getToken();
      if (token == null || token.isEmpty) {
        state = AuthState.unauthenticated();
        return;
      }

      final response = await _apiClient.get(ApiConstants.me);
      if (response.statusCode == 200) {
        final user = UserModel.fromJson(response.data as Map<String, dynamic>);
        state = AuthState.authenticated(user, token);
      } else {
        await _tokenStorage.clearSession();
        state = AuthState.unauthenticated();
      }
    } catch (_) {
      await _tokenStorage.clearSession();
      state = AuthState.unauthenticated();
    }
  }

  Future<bool> login(String email, String password) async {
    state = AuthState.loading();
    try {
      final response = await _apiClient.post(
        ApiConstants.login,
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final token = data['token'] as String;
        final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

        await _tokenStorage.saveSession(
          token: token,
          userId: user.id,
          email: user.email,
          username: user.profile?.username ?? '',
        );

        state = AuthState.authenticated(user, token);
        return true;
      } else {
        final msg = response.data['error'] ?? 'Login failed';
        state = AuthState.error(msg.toString());
        return false;
      }
    } catch (e) {
      final msg = ApiClient.getErrorMessage(e);
      state = AuthState.error(msg);
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    state = AuthState.loading();
    try {
      final response = await _apiClient.post(
        ApiConstants.register,
        data: {
          'email': email.trim(),
          'password': password,
          'username': username.trim(),
          'full_name': fullName.trim(),
        },
      );

      if (response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        final token = data['token'] as String;
        final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

        await _tokenStorage.saveSession(
          token: token,
          userId: user.id,
          email: user.email,
          username: user.profile?.username ?? '',
        );

        state = AuthState.authenticated(user, token);
        return true;
      } else {
        final msg = response.data['error'] ?? 'Registration failed';
        state = AuthState.error(msg.toString());
        return false;
      }
    } catch (e) {
      final msg = ApiClient.getErrorMessage(e);
      state = AuthState.error(msg);
      return false;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearSession();
    state = AuthState.unauthenticated();
  }
}

/// Allows previewing all app UI screens with mock data without a live backend.
final demoModeProvider = StateProvider<bool>((ref) => false);

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  return AuthNotifier(apiClient, tokenStorage);
});
