# showit

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

Push notifications
------------------

This repo includes an example Firebase Cloud Function at `functions/index.js` that sends an FCM notification when a new message document is created under `chats/{chatId}/messages/{messageId}`. The Flutter app registers the device FCM token in Firestore and shows a local notification when messages arrive in foreground.

Quick steps:

1. Deploy functions: see `functions/README.md`.
2. Ensure Firebase Cloud Messaging is enabled and your Android/iOS config is set.
3. Run the app; it will register the FCM token to `users/{userId}` on init.
4. The function will send a notification payload with `chatId`, `senderId`, `senderName`, and `text` so tapping the notification opens the chat in-app.
