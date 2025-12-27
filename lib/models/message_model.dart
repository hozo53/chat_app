class MessageModel {
  final int id;
  final int conversationId;
  final int senderId;
  final int receiverId;
  final String text;
  final String messageType;
  final DateTime createdAt;

  // ✅ EKLENDİ
  final bool isRead;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.messageType,
    required this.createdAt,
    required this.isRead, // ✅
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      conversationId: json['conversationId'],
      senderId: json['senderId'],
      receiverId: json['receiverId'],
      text: json['text'] ?? "",
      messageType: json['messageType'],
      createdAt: DateTime.parse(json['createdAt']),
      isRead: json['isRead'] ?? false, // ✅
    );
  }
}
