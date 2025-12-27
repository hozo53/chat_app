import 'package:dio/dio.dart';
import '../features/auth/auth_service.dart';
import '../models/conversation_model.dart';

class ConversationService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AuthService.baseUrl,
    ),
  );

  static Future<List<ConversationModel>> getMyConversations() async {
    final token = await AuthService.getToken();
    if (token == null) throw Exception("TOKEN YOK");

    final response = await _dio.get(
      '/Conversations',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );

    return (response.data as List)
        .map((e) => ConversationModel.fromJson(e))
        .toList();
  }
}
