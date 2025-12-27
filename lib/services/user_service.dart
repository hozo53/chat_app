import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../features/auth/auth_service.dart';

class UserService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AuthService.baseUrl,
    ),
  );

  static Future<List<UserModel>> getUsers() async {
    final token = await AuthService.getToken();

    // 🔍 DEBUG (geçici)
    print("USER SERVICE TOKEN => $token");

    final response = await _dio.get(
      '/Users',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );

    // 🔍 DEBUG (geçici)
    print("USERS RESPONSE => ${response.data}");

    return (response.data as List)
        .map((e) => UserModel.fromJson(e))
        .toList();
  }
}
