import 'dart:developer';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:showit/firebase_options.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:showit/data/models/chat_models.dart';
import 'package:showit/presentation/modules/chat/chat_conversation_view.dart';

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  log('Background FCM message: ${message.messageId}');
}

class MessagingService {
  static const _storage = FlutterSecureStorage();
  static final _firestore = FirebaseFirestore.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        log('FCM permission denied');
      }

      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );

      FirebaseMessaging.onMessage.listen((message) {
        _showLocalNotification(message);
      });

      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        _handleNotificationData(message.data);
      });

      // Handle terminated state when app is opened via notification
      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationData(initialMessage.data);
      }

      // Initialize local notifications
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      final initSettings = InitializationSettings(android: androidSettings);
      await _localNotifications.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (response) {
          if (response.payload != null) {
            try {
              final data = jsonDecode(response.payload!);
              _handleNotificationData(Map<String, dynamic>.from(data));
            } catch (_) {}
          }
        },
      );

      await registerCurrentUserToken();
    } catch (error, stack) {
      log('MessagingService.initialize failed: $error');
      log('$stack');
    }
  }

  static Future<void> registerCurrentUserToken() async {
    final currentUserId = await _storage.read(key: 'user_id');
    if (currentUserId == null || currentUserId.isEmpty) return;
    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken == null) return;

    final userName = await _storage.read(key: 'user_name');
    final userPhoto = await _storage.read(key: 'user_photo');

    try {
      await _firestore.collection('users').doc(currentUserId).set({
        'fcmToken': fcmToken,
        'name': userName ?? '',
        'photoUrl': userPhoto ?? '',
        'isOnline': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error, stack) {
      log('Unable to register FCM token to Firestore: $error');
      log('$stack');
    }
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;
    final title = notification?.title ?? data['senderName'] ?? 'New message';
    final body = notification?.body ?? data['text'] ?? 'You have a new message';

    const androidDetails = AndroidNotificationDetails(
      'chat_channel',
      'Chat Messages',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );
    final platform = NotificationDetails(android: androidDetails);

    try {
      await _localNotifications.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        notificationDetails: platform,
        payload: jsonEncode(data),
      );
    } catch (e, s) {
      log('Failed to show local notification: $e');
      log('$s');
    }
  }

  static Future<void> _handleNotificationData(Map<String, dynamic> data) async {
    try {
      final currentUserIdStr = await _storage.read(key: 'user_id');
      if (currentUserIdStr == null) return;
      final currentUserId = int.tryParse(currentUserIdStr);
      if (currentUserId == null) return;

      final currentUserName = await _storage.read(key: 'user_name') ?? '';
      final currentUserPhoto = await _storage.read(key: 'user_photo') ?? '';

      final chatId = data['chatId']?.toString() ?? '';
      final senderId = int.tryParse(data['senderId']?.toString() ?? '') ?? 0;
      final senderName = data['senderName']?.toString() ?? 'Unknown';
      final senderPhoto = data['senderPhoto']?.toString() ?? '';

      if (chatId.isEmpty) return;

      final conversation = ChatConversation(
        chatId: chatId,
        otherUserId: senderId,
        otherUserName: senderName,
        otherUserAvatar: senderPhoto,
        lastMessage: data['text']?.toString() ?? '',
        time: '',
        unread: 0,
        isOnline: false,
      );

      Get.to(
        () => ChatConversationView(
          chat: conversation,
          currentUserId: currentUserId,
          currentUserName: currentUserName,
          currentUserPhoto: currentUserPhoto,
        ),
      );
    } catch (e, s) {
      log('Failed to handle notification data: $e');
      log('$s');
    }
  }
}
