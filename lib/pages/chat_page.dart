import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../services/message_service.dart';
import '../../services/chat_hub_service.dart';

class ChatPage extends StatefulWidget {
  final int userId;
  final String userName;

  const ChatPage({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final List<MessageModel> _messages = [];
  bool _loading = true;

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  int? _conversationId;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _connectToHub();
    await _loadMessages();
    _jumpToBottom();
  }

  // =========================
  // 🔥 SIGNALR
  // =========================
  Future<void> _connectToHub() async {
    await ChatHubService.connect(
      onMessage: (data) async {
        ScaffoldMessenger.of(context).clearSnackBars();

        final message = MessageModel.fromJson(data);

        setState(() {
          _messages.add(message);
        });

        _jumpToBottom();

        if (message.senderId == widget.userId) {
          await MessageService.markAsRead(message.id);
        }
      },
    );
  }

  // =========================
  // 📥 MESAJLARI YÜKLE
  // =========================
  Future<void> _loadMessages() async {
    try {
      final messages = await MessageService.getMessages(widget.userId);

      setState(() {
        _messages
          ..clear()
          ..addAll(messages);

        if (messages.isNotEmpty) {
          _conversationId = messages.first.conversationId;
        }
      });

      if (_conversationId != null) {
        await ChatHubService.joinConversation(_conversationId!);
      }

      _jumpToBottom();
      await MessageService.markConversationAsRead(widget.userId);
    } catch (e) {
      debugPrint("MESAJLAR ALINAMADI: $e");
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // =========================
  // 📤 MESAJ GÖNDER
  // =========================
  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    try {
      await MessageService.sendMessage(
        receiverId: widget.userId,
        text: text,
      );

      _textController.clear();
      _jumpToBottom();

      if (_conversationId == null) {
        await _loadMessages();
      }
    } catch (e) {
      debugPrint("MESAJ GÖNDERİLEMEDİ: $e");
    }
  }

  // =========================
  // ⏬ WHATSAPP SCROLL
  // =========================
  void _jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(
          _scrollController.position.maxScrollExtent,
        );
      }
    });
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return "$h:$m";
  }

  @override
  void dispose() {
    ChatHubService.disconnect();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 🎨 TEMA RENKLERİ
    final bgColor =
        isDark ? const Color(0xFF121212) : const Color(0xFFF4F5F7);
    final appBarColor =
        isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor =
        isDark ? Colors.white : Colors.black87;
    final bubbleMe =
        isDark ? const Color(0xFF2E7D32) : const Color(0xFFDCF8C6);
    final bubbleOther =
        isDark ? const Color(0xFF1F1F1F) : Colors.white;
    final inputBg =
        isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final inputFill =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F2F4);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: appBarColor,
        surfaceTintColor: appBarColor,
        title: Text(
          widget.userName,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        iconTheme: IconThemeData(color: textColor),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isMe = msg.senderId != widget.userId;

                      return Align(
                        alignment:
                            isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * 0.78,
                          ),
                          decoration: BoxDecoration(
                            color: isMe ? bubbleMe : bubbleOther,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: isMe
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Text(
                                msg.text,
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.35,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _formatTime(msg.createdAt),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.white54
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                  if (isMe) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      msg.isRead
                                          ? Icons.done_all
                                          : Icons.done,
                                      size: 15,
                                      color: msg.isRead
                                          ? Colors.blue
                                          : (isDark
                                              ? Colors.white54
                                              : Colors.grey),
                                    ),
                                  ]
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // ✍️ INPUT
          SafeArea(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              color: inputBg,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: "Mesaj yaz…",
                        hintStyle: TextStyle(
                          color: isDark
                              ? Colors.white54
                              : Colors.grey.shade500,
                        ),
                        filled: true,
                        fillColor: inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.green,
                    child: IconButton(
                      icon:
                          const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
