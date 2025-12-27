import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  // 🔗 BACKEND BASE URL
  static const String baseUrl =
      "https://alline-ascosporic-alishia.ngrok-free.dev/api";

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // =========================
  // 🔐 LOGIN
  // =========================
  static Future<void> login(String email, String password) async {
    final response = await _dio.post(
      '/Users/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    final token = response.data['token'];
    await _storage.write(key: 'token', value: token);
  }

  // =========================
  // 📝 REGISTER
  // =========================
  static Future<void> register(
    String userName,
    String email,
    String password,
  ) async {
    await _dio.post(
      '/Users/register',
      data: {
        'userName': userName,
        'email': email,
        'password': password,
      },
    );
  }

  // =========================
  // 🔑 TOKEN GET
  // =========================
  static Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }

  // =========================
  // 🚪 LOGOUT
  // =========================
  static Future<void> logout() async {
    await _storage.delete(key: 'token');
  }

  // =========================
  // ✅ LOGIN VAR MI? (İLK KODDAN EKLENDİ)
  // =========================
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }
}
