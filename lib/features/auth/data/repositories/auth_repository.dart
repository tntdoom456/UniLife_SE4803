import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthResponse {
  final String accessToken;
  final UserModel user;

  AuthResponse({required this.accessToken, required this.user});
}

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.dio.post(
      '/auth/login',
      data: {
        'email': email.trim(),
        'password': password,
      },
    );

    final data = Map<String, dynamic>.from(response.data);
    return AuthResponse(
      accessToken: data['accessToken'] as String,
      user: UserModel.fromJson(Map<String, dynamic>.from(data['user'])),
    );
  }

  Future<AuthResponse> register({
    required String name,
    required String email,
    String? nim,
    required String password,
  }) async {
    final cleanNim = nim?.trim();
    final response = await _apiClient.dio.post(
      '/auth/register',
      data: {
        'name': name.trim(),
        'email': email.trim(),
        if (cleanNim != null && cleanNim.isNotEmpty) 'nim': cleanNim,
        'password': password,
      },
    );

    final data = Map<String, dynamic>.from(response.data);
    return AuthResponse(
      accessToken: data['accessToken'] as String,
      user: UserModel.fromJson(Map<String, dynamic>.from(data['user'])),
    );
  }

  Future<UserModel> getProfile() async {
    final response = await _apiClient.dio.get('/auth/me');
    return UserModel.fromJson(Map<String, dynamic>.from(response.data));
  }
}