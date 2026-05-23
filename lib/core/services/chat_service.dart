import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:showit/data/models/chat_models.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static String chatIdFor(int userA, int userB) {
    final sorted = [userA, userB]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  Future<void> ensureUserProfile({
    required int userId,
    required String name,
    String? email,
    String? photoUrl,
    String? fcmToken,
  }) async {
    final userRef = _firestore.collection('users').doc(userId.toString());
    await userRef.set({
      'name': name,
      if (email != null) 'email': email,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (fcmToken != null) 'fcmToken': fcmToken,
      'isOnline': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<ChatConversation>> watchConversations(int currentUserId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: currentUserId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => _conversationFromDoc(doc, currentUserId))
              .toList();
        });
  }

  ChatConversation _conversationFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    int currentUserId,
  ) {
    final data = doc.data();
    final participants = List<int>.from(data['participants'] ?? []);
    final otherUserId = participants.firstWhere(
      (id) => id != currentUserId,
      orElse: () => currentUserId,
    );
    final displayNames = Map<String, dynamic>.from(data['displayNames'] ?? {});
    final avatars = Map<String, dynamic>.from(data['avatars'] ?? {});
    final unreadCounts = Map<String, dynamic>.from(data['unreadCounts'] ?? {});
    final lastMessage = data['lastMessage'] as String? ?? '';
    final lastMessageAt =
        (data['lastMessageAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    final time = _relativeTime(lastMessageAt);
    return ChatConversation(
      chatId: doc.id,
      otherUserId: otherUserId,
      otherUserName: displayNames['$otherUserId']?.toString() ?? 'Unknown',
      otherUserAvatar: avatars['$otherUserId']?.toString() ?? '',
      lastMessage: lastMessage,
      time: time,
      unread: (unreadCounts['$currentUserId'] is int)
          ? unreadCounts['$currentUserId'] as int
          : 0,
      isOnline: data['isOnline'] == true,
    );
  }

  Stream<List<ChatMessage>> watchMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => _messageFromDoc(doc)).toList();
        });
  }

  ChatMessage _messageFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final timestamp =
        (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
    return ChatMessage(
      id: doc.id,
      senderId: data['senderId'] as int? ?? 0,
      recipientId: data['recipientId'] as int? ?? 0,
      text: data['text'] as String? ?? '',
      timestamp: timestamp,
      seen: data['seen'] as bool? ?? false,
    );
  }

  Future<void> markConversationRead(String chatId, int currentUserId) async {
    final chatRef = _firestore.collection('chats').doc(chatId);
    final messageQuery = await chatRef
        .collection('messages')
        .where('recipientId', isEqualTo: currentUserId)
        .where('seen', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (final doc in messageQuery.docs) {
      batch.update(doc.reference, {'seen': true});
    }
    batch.set(chatRef, {
      'unreadCounts.$currentUserId': 0,
    }, SetOptions(merge: true));
    await batch.commit();
  }

  Future<void> sendMessage({
    required int senderId,
    required int recipientId,
    required String senderName,
    required String recipientName,
    String? senderPhoto,
    String? recipientPhoto,
    required String text,
  }) async {
    final chatId = chatIdFor(senderId, recipientId);
    final chatRef = _firestore.collection('chats').doc(chatId);

    final batch = _firestore.batch();

    batch.set(chatRef, {
      'participants': [senderId, recipientId],
      'displayNames': {
        '$senderId': senderName,
        '$recipientId': recipientName,
      },
      'avatars': {
        '$senderId': senderPhoto ?? '',
        '$recipientId': recipientPhoto ?? '',
      },
      'lastMessage': text,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastSenderId': senderId,
      'unreadCounts': {
        '$recipientId': FieldValue.increment(1),
        '$senderId': 0,
      },
    }, SetOptions(merge: true));

    final msgRef = chatRef.collection('messages').doc();
    batch.set(msgRef, {
      'senderId': senderId,
      'recipientId': recipientId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'seen': false,
    });

    await batch.commit();
  }

  String _relativeTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    if (difference.inMinutes < 1) return 'Now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m';
    if (difference.inHours < 24) return '${difference.inHours}h';
    return '${difference.inDays}d';
  }
}
