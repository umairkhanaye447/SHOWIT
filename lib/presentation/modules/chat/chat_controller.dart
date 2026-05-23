import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:showit/core/services/chat_service.dart';
import 'package:showit/data/models/chat_models.dart';
import 'package:showit/presentation/modules/chat/chat_conversation_view.dart';

class ChatUser {
  final String name;
  final String message;
  final String time;
  final String imageUrl;
  final int unread;
  final bool isOnline;
  final bool isSeen;

  ChatUser({
    required this.name,
    required this.message,
    required this.time,
    required this.imageUrl,
    this.unread = 0,
    this.isOnline = false,
    this.isSeen = true,
  });
}

class ChatController extends GetxController {
  final ChatService _chatService = ChatService();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  var search = ''.obs;
  var users = <ChatUser>[
    ChatUser(
      name: "Ali Khan",
      message: "Let’s build something crazy 🚀",
      time: "2m",
      imageUrl: "https://i.pravatar.cc/150?img=1",
      unread: 2,
      isOnline: true,
      isSeen: false,
    ),
    ChatUser(
      name: "Sarah",
      message: "See you tomorrow ❤️",
      time: "10m",
      imageUrl: "https://i.pravatar.cc/150?img=2",
      isOnline: true,
    ),
    ChatUser(
      name: "John",
      message: "Sent you the design.",
      time: "1h",
      imageUrl: "https://i.pravatar.cc/150?img=3",
      unread: 1,
      isOnline: false,
      isSeen: false,
    ),
  ].obs;
  var conversations = <ChatConversation>[].obs;
  int? _currentUserId;
  String _currentUserName = '';
  String _currentUserPhoto = '';

  StreamSubscription<List<ChatConversation>>? _conversationSubscription;

  @override
  void onInit() {
    super.onInit();
    _initializeCurrentUser();
  }

  @override
  void onClose() {
    _conversationSubscription?.cancel();
    super.onClose();
  }

  Future<bool> _ensureCurrentUserLoaded() async {
    if (_currentUserId != null) return true;

    final storedUserId = await _secureStorage.read(key: 'user_id');
    final storedUserName = await _secureStorage.read(key: 'user_name');
    final storedUserPhoto = await _secureStorage.read(key: 'user_photo');

    if (storedUserId == null) return false;
    _currentUserId = int.tryParse(storedUserId);
    _currentUserName = storedUserName ?? '';
    _currentUserPhoto = storedUserPhoto ?? '';

    if (_currentUserId == null) return false;

    _conversationSubscription?.cancel();
    _conversationSubscription = _chatService
        .watchConversations(_currentUserId!)
        .listen(
          (items) => conversations.value = items,
          onError: (e) => debugPrint('Error watching conversations: $e'),
        );

    return true;
  }

  Future<void> _initializeCurrentUser() async {
    await _ensureCurrentUserLoaded();
  }

  List<ChatConversation> get filtered {
    if (search.value.isEmpty) return conversations;
    return conversations
        .where(
          (chat) => chat.otherUserName.toLowerCase().contains(
            search.value.toLowerCase(),
          ),
        )
        .toList();
  }

  Future<void> openChat(ChatConversation chat) async {
    if (_currentUserId == null) return;
    await Get.to(
      () => ChatConversationView(
        chat: chat,
        currentUserId: _currentUserId!,
        currentUserName: _currentUserName,
        currentUserPhoto: _currentUserPhoto,
      ),
    );
  }

  Future<void> startChatWithUser({
    required int otherUserId,
    required String otherUserName,
    String otherUserAvatar = '',
  }) async {
    if (!await _ensureCurrentUserLoaded()) {
      Get.snackbar(
        'Chat unavailable',
        'Unable to load your account data. Please try again.',
      );
      return;
    }

    final chatId = ChatService.chatIdFor(_currentUserId!, otherUserId);
    final conversation = ChatConversation(
      chatId: chatId,
      otherUserId: otherUserId,
      otherUserName: otherUserName,
      otherUserAvatar: otherUserAvatar,
      lastMessage: '',
      time: '',
      unread: 0,
      isOnline: false,
    );

    await Get.to(
      () => ChatConversationView(
        chat: conversation,
        currentUserId: _currentUserId!,
        currentUserName: _currentUserName,
        currentUserPhoto: _currentUserPhoto,
      ),
    );
  }
}
