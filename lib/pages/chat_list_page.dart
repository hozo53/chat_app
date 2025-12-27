import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conversation_model.dart';
import '../services/conversation_service.dart';
import '../features/auth/auth_service.dart';
import '../theme/theme_controller.dart';
import 'chat_page.dart';
import 'new_chat_page.dart';
import '../features/auth/login_page.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  late Future<List<ConversationModel>> _conversations;

  @override
  void initState() {
    super.initState();
    _conversations = ConversationService.getMyConversations();
  }

  Future<void> _refresh() async {
    setState(() {
      _conversations = ConversationService.getMyConversations();
    });
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return "";
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return "$h:$m";
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        context.watch<ThemeController>().themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        surfaceTintColor:
            isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          "Sohbetler",
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black87,
        ),

        // ✅ TEK 3 NOKTA MENÜ (DARK MODE EKLİ)
        actions: [
          PopupMenuButton<_MenuAction>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) async {
              switch (value) {
                case _MenuAction.refresh:
                  _refresh();
                  break;

                case _MenuAction.newChat:
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NewChatPage(),
                    ),
                  );
                  break;

                case _MenuAction.toggleTheme:
                  context.read<ThemeController>().toggleTheme();
                  break;

                case _MenuAction.logout:
                  await AuthService.logout();
                  if (!context.mounted) return;

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginPage(),
                    ),
                    (route) => false,
                  );
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: _MenuAction.refresh,
                child: Text("Yenile"),
              ),
              const PopupMenuItem(
                value: _MenuAction.newChat,
                child: Text("Yeni Mesaj"),
              ),
              PopupMenuItem(
                value: _MenuAction.toggleTheme,
                child: Text(isDark ? "Light Mod" : "Dark Mod"),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: _MenuAction.logout,
                child: Text(
                  "Çıkış",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder<List<ConversationModel>>(
        future: _conversations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Hata: ${snapshot.error}"));
          }

          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return Center(
              child: Text(
                "Henüz sohbet yok.\nMesaj atınca burada görünecek.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color:
                    isDark ? Colors.grey.shade800 : Colors.grey.shade300,
              ),
              itemBuilder: (context, index) {
                final c = items[index];

                return InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatPage(
                          userId: c.otherUserId,
                          userName: c.otherUserName,
                        ),
                      ),
                    );
                    _refresh();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: Colors.green.shade400,
                          child: Text(
                            c.otherUserName.isNotEmpty
                                ? c.otherUserName[0].toUpperCase()
                                : "?",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.otherUserName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                c.lastMessage ?? "Yeni sohbet",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey.shade700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _formatTime(c.lastMessageAt),
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.white54
                                    : Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (c.unreadCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  c.unreadCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ✅ Menü enum (güvenli & temiz)
enum _MenuAction {
  refresh,
  newChat,
  toggleTheme, 
  logout,
}
