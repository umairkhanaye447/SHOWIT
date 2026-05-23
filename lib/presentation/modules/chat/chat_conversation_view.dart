import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/presentation/modules/chat/chat_conversation_controller.dart';
import 'package:showit/data/models/chat_models.dart';

class ChatConversationView extends StatelessWidget {
  final ChatConversation chat;
  final int currentUserId;
  final String currentUserName;
  final String currentUserPhoto;

  const ChatConversationView({
    super.key,
    required this.chat,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUserPhoto,
  });

  @override
  Widget build(BuildContext context) {
    final controllerTag = chat.chatId;
    final controller =
        Get.isRegistered<ChatConversationController>(tag: controllerTag)
        ? Get.find<ChatConversationController>(tag: controllerTag)
        : Get.put(
            ChatConversationController(
              chatId: chat.chatId,
              currentUserId: currentUserId,
              otherUserId: chat.otherUserId,
              currentUserName: currentUserName,
              currentUserPhoto: currentUserPhoto,
              otherUserName: chat.otherUserName,
              otherUserPhoto: chat.otherUserAvatar,
            ),
            tag: controllerTag,
          );

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: chat.otherUserAvatar.isNotEmpty
                  ? NetworkImage(chat.otherUserAvatar)
                  : null,
              child: chat.otherUserAvatar.isEmpty
                  ? const Icon(Icons.person)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.otherUserName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    chat.isOnline ? 'Online' : 'Offline',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade300,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Obx(() {
                final items = controller.messages;
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      'No messages yet. Start the conversation.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  );
                }
                return ListView.separated(
                  reverse: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final message = items[index];
                    final isMine = message.senderId == currentUserId;
                    return Align(
                      alignment: isMine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isMine
                              ? theme.colorScheme.primary
                              : theme.cardColor,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: isMine
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Text(
                              message.text,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isMine
                                    ? Colors.white
                                    : theme.textTheme.bodyLarge?.color,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _formatMessageTime(message.timestamp),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isMine ? Colors.white70 : Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.messageController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Write a message...',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: theme.cardColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: controller.sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMessageTime(DateTime timestamp) {
    final now = DateTime.now();
    if (now.difference(timestamp).inDays >= 1) {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}
