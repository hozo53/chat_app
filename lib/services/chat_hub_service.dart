
import 'package:signalr_netcore/signalr_client.dart';
import '../features/auth/auth_service.dart';

// navigatorKey BURADAN GELİYOR

class ChatHubService {
  static HubConnection? _connection;

  // =========================
  // 🔌 HUB BAĞLANTISI
  // =========================
  static Future<void> connect({
    required Function(dynamic message) onMessage,
  }) async {
    final token = await AuthService.getToken();

    if (token == null) {
      throw Exception("TOKEN YOK - HUB");
    }

    if (_connection != null) return; // 🔴 TEKRAR BAĞLANMASIN

    _connection = HubConnectionBuilder()
        .withUrl(
          "${AuthService.baseUrl.replaceAll('/api', '')}/hubs/chat",
          options: HttpConnectionOptions(
            accessTokenFactory: () async => token,
          ),
        )
        .withAutomaticReconnect()
        .build();

    _connection!.on("ReceiveMessage", (args) {
      if (args != null && args.isNotEmpty) {
        // ✅ MEVCUT AKIŞ (AYNEN)
        onMessage(args.first);

        // ❌ SnackBar / bildirim / UI olayı TAMAMEN KALDIRILDI
        // ❌ navigatorKey, context, ScaffoldMessenger YOK
      }
    });

    await _connection!.start();
    print("✅ SignalR BAĞLANDI");
  }

  // =========================
  // 👥 CONVERSATION'A GİR
  // =========================
  static Future<void> joinConversation(int conversationId) async {
    if (_connection == null) return;

    await _connection!.invoke(
      "JoinConversation",
      args: [conversationId.toString()],
    );

    print("👥 Conversation join edildi: $conversationId");
  }

  // =========================
  // 🚪 CONVERSATION'DAN ÇIK
  // =========================
  static Future<void> leaveConversation(int conversationId) async {
    if (_connection == null) return;

    await _connection!.invoke(
      "LeaveConversation",
      args: [conversationId.toString()],
    );

    print("🚪 Conversation leave edildi: $conversationId");
  }

  // =========================
  // ❌ HUB KAPAT
  // =========================
  static Future<void> disconnect() async {
    if (_connection != null) {
      await _connection!.stop();
      _connection = null;
      print("❌ SignalR KAPANDI");
    }
  }
}
