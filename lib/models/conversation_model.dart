class ConversationModel {
  final int conversationId;
  final int otherUserId;
  final String otherUserName;
  final String? otherUserPhoto;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool canMessage;

  ConversationModel({
    required this.conversationId,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserPhoto,
    this.lastMessage,
    this.lastMessageAt,
    required this.unreadCount,
    required this.canMessage,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      conversationId: json['conversationId'] ?? 0,
      otherUserId: json['otherUserId'] ?? 0,
      otherUserName: json['otherUserName'] ?? "",
      otherUserPhoto: json['otherUserPhoto'],
      lastMessage: json['lastMessage'],
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.tryParse(json['lastMessageAt'])
          : null,
      unreadCount: json['unreadCount'] ?? 0,
      canMessage: json['canMessage'] ?? true,
    );
  }
}
