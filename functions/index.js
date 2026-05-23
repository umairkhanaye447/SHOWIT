const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

exports.sendMessageNotification = functions.firestore
  .document('chats/{chatId}/messages/{messageId}')
  .onCreate(async (snap, context) => {
    const data = snap.data();
    if (!data) return null;

    const recipientId = String(data.recipientId);
    if (!recipientId) return null;

    const userDoc = await admin.firestore().collection('users').doc(recipientId).get();
    const user = userDoc.data();
    const tokens = [];

    if (user) {
      if (Array.isArray(user.fcmTokens)) {
        tokens.push(...user.fcmTokens);
      } else if (user.fcmToken) {
        tokens.push(user.fcmToken);
      }
    }

    if (tokens.length === 0) return null;

    const senderId = String(data.senderId);
    const senderDoc = await admin.firestore().collection('users').doc(senderId).get();
    const sender = senderDoc.data() || {};
    const senderName = sender.name || 'New message';

    const payload = {
      notification: {
        title: senderName,
        body: data.text || 'You have a new message',
      },
      data: {
        chatId: context.params.chatId,
        senderId: senderId,
        senderName: senderName,
        senderPhoto: sender.photoUrl || '',
        text: data.text || '',
      },
    };

    try {
      const response = await admin.messaging().sendToDevice(tokens, payload);
      return response;
    } catch (err) {
      console.error('Error sending FCM:', err);
      return null;
    }
  });
