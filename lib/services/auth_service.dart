import '../models/user.dart';
import '../models/auth_tokens.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthResult {
  final User user;
  final AuthTokens tokens;

  AuthResult({required this.user, required this.tokens});
}

class AuthService {
  final _api = ApiService();
  final _storage = StorageService();

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post('/auth/login', body: {
      'email': email,
      'password': password,
    });

    final user = User.fromJson(data['user']);
    final tokens = AuthTokens.fromJson(data);

    await _storage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );

    return AuthResult(user: user, tokens: tokens);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _api.post('/auth/register', body: {
      'name': name,
      'email': email,
      'password': password,
    });

    final user = User.fromJson(data['user']);
    final tokens = AuthTokens.fromJson(data);

    await _storage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );

    return AuthResult(user: user, tokens: tokens);
  }

  Future<AuthResult> googleSignIn({required String idToken}) async {
    final data = await _api.post('/auth/google/mobile', body: {
      'idToken': idToken,
    });

    final user = User.fromJson(data['user']);
    final tokens = AuthTokens.fromJson(data);

    await _storage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );

    return AuthResult(user: user, tokens: tokens);
  }

  Future<User> getMe() async {
    final data = await _api.get('/auth/me');
    return User.fromJson(data['user']);
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } catch (_) {
      // Ignore errors during logout
    }
    await _storage.clearTokens();
  }
}
