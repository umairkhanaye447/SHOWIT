class ChatConversation {
  final String chatId;
  final int otherUserId;
  final String otherUserName;
  final String otherUserAvatar;
  final String lastMessage;
  final String time;
  final int unread;
  final bool isOnline;

  ChatConversation({
    required this.chatId,
    required this.otherUserId,
    required this.otherUserName,
    required this.otherUserAvatar,
    required this.lastMessage,
    required this.time,
    required this.unread,
    required this.isOnline,
  });
}

class ChatMessage {
  final String id;
  final int senderId;
  final int recipientId;
  final String text;
  final DateTime timestamp;
  final bool seen;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.recipientId,
    required this.text,
    required this.timestamp,
    required this.seen,
  });

  bool get isMine => false;
}
