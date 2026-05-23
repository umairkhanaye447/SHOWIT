import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/core/services/chat_service.dart';
import 'package:showit/data/models/chat_models.dart';

class ChatConversationController extends GetxController {
  final String chatId;
  final int currentUserId;
  final int otherUserId;
  final String currentUserName;
  final String currentUserPhoto;
  final String otherUserName;
  final String otherUserPhoto;

  final messageController = TextEditingController();
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final ChatService _chatService = ChatService();

  late final StreamSubscription<List<ChatMessage>> _messagesSubscription;

  ChatConversationController({
    required this.chatId,
    required this.currentUserId,
    required this.otherUserId,
    required this.currentUserName,
    required this.currentUserPhoto,
    required this.otherUserName,
    required this.otherUserPhoto,
  });

  @override
  void onInit() {
    super.onInit();
    _messagesSubscription = _chatService.watchMessages(chatId).listen(
      (event) {
        messages.value = event;
      },
      onError: (e) {
        debugPrint('Error watching messages: $e');
      },
    );
    markConversationSeen();
  }

  Future<void> markConversationSeen() async {
    try {
      await _chatService.markConversationRead(chatId, currentUserId);
    } catch (e) {
      debugPrint('Failed to mark conversation seen: $e');
    }
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    try {
      await _chatService.sendMessage(
        senderId: currentUserId,
        recipientId: otherUserId,
        senderName: currentUserName,
        recipientName: otherUserName,
        senderPhoto: currentUserPhoto,
        recipientPhoto: otherUserPhoto,
        text: text,
      ).timeout(const Duration(seconds: 5));

      messageController.clear();
    } catch (e) {
      Get.snackbar(
        "Message Failed",
        "Firestore is disabled or permission denied. Check your Firebase console.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      debugPrint('Failed to send message: $e');
    }
  }

  @override
  void onClose() {
    _messagesSubscription.cancel();
    messageController.dispose();
    super.onClose();
  }
}
