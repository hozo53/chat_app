import 'package:dio/dio.dart';
import '../features/auth/auth_service.dart';
import '../models/message_model.dart';

class MessageService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AuthService.baseUrl,
    ),
  );

  // =========================
  // 📤 MESAJ GÖNDER
  // =========================
  static Future<void> sendMessage({
    required int receiverId,
    required String text,
  }) async {
    final token = await AuthService.getToken();

    if (token == null) {
      throw Exception("TOKEN YOK");
    }

    await _dio.post(
      '/Messages',
      data: {
        'receiverId': receiverId,
        'text': text,
      },
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  // =========================
  // 📥 MESAJLARI ÇEK
  // =========================
  static Future<List<MessageModel>> getMessages(int userId) async {
    final token = await AuthService.getToken();

    if (token == null) {
      throw Exception("TOKEN YOK");
    }

    final response = await _dio.get(
      '/Messages/$userId',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );

    return (response.data as List)
        .map((e) => MessageModel.fromJson(e))
        .toList();
  }

  // =========================
  // ✅ TEK MESAJ OKUNDU
  // =========================
  static Future<void> markAsRead(int messageId) async {
    final token = await AuthService.getToken();

    if (token == null) {
      throw Exception("TOKEN YOK");
    }

    await _dio.put(
      '/Messages/read/$messageId',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  // =========================
  // ✅ TÜM SOHBET OKUNDU
  // =========================
  static Future<void> markConversationAsRead(int otherUserId) async {
    final token = await AuthService.getToken();

    if (token == null) {
      throw Exception("TOKEN YOK");
    }

    await _dio.put(
      '/Messages/read-conversation/$otherUserId',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }
}
