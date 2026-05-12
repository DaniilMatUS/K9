import '../models/user.dart';
import 'api_service.dart';

class AuthResult {
  final User user;
  final String token;

  const AuthResult({required this.user, required this.token});
}

class AuthService {
  final ApiService api;
  AuthService(this.api);

  Future<AuthResult> login(String email, String password) async {
    final json = await api.post('/auth/login', {'email': email, 'password': password});
    return AuthResult(user: User.fromJson(json['user']), token: json['token']);
  }

  Future<AuthResult> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    final json = await api.post('/auth/register', {
      'email': email,
      'password': password,
      'fullName': fullName,
      'role': role,
    });
    return AuthResult(user: User.fromJson(json['user']), token: json['token']);
  }

  Future<User> me() async {
    final json = await api.get('/auth/me');
    return User.fromJson(json['user']);
  }
}
