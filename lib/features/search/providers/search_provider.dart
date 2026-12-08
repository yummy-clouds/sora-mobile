import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../auth/providers/auth_provider.dart';
import '../../profile/models/profile_model.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchUsersProvider = FutureProvider<List<ProfileModel>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final apiClient = ref.watch(apiClientProvider);

  final response = await apiClient.get(
    ApiConstants.userSearch,
    queryParameters: {'q': query},
  );

  if (response.statusCode == 200) {
    final data = response.data as Map<String, dynamic>;
    final usersRaw = data['users'] as List<dynamic>? ?? [];
    return usersRaw
        .map((u) => ProfileModel.fromJson(u as Map<String, dynamic>))
        .toList();
  }
  return [];
});
