import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Must be top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background message: ${message.messageId}');
}

class FCMService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Initialize FCM ──────────────────────────────────────────
  Future<void> initialize() async {
    // Register background handler
    FirebaseMessaging.onBackgroundMessage(
        firebaseMessagingBackgroundHandler);

    // Request permission (iOS + Android 13+)
    await _requestPermission();

    // Get and save FCM token
    await _saveToken();

    // Token refresh listener
    _messaging.onTokenRefresh.listen((newToken) async {
      await _updateToken(newToken);
    });

    // Foreground message handler
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
          'Foreground message: ${message.notification?.title}');
    });

    // App opened from notification (background)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Notification opened: ${message.data}');
    });

    // App opened from terminated state
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('Initial message: ${initialMessage.data}');
    }
  }

  // ── Request Permission ──────────────────────────────────────
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    debugPrint('FCM permission: ${settings.authorizationStatus}');
  }

  // ── Save Token to Firestore ─────────────────────────────────
  Future<void> _saveToken() async {
    final token = await _messaging.getToken();
    if (token != null) {
      debugPrint('FCM Token: $token');
      // Store in shared prefs or Firestore if needed
    }
  }

  Future<void> saveTokenForUser(String userId) async {
    final token = await _messaging.getToken();
    if (token != null) {
      await _db.collection('users').doc(userId).update({
        'fcmToken': token,
        'tokenUpdatedAt': Timestamp.now(),
      });
    }
  }

  Future<void> _updateToken(String token) async {
    debugPrint('FCM Token refreshed: $token');
  }

  // ── Subscribe to topic ──────────────────────────────────────
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    debugPrint('Subscribed to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    debugPrint('Unsubscribed from topic: $topic');
  }

  // ── Subscribe donor to blood type topic ────────────────────
  // e.g. topic: "blood_type_A_positive"
  Future<void> subscribeDonorToBloodTypeTopic(String bloodType) async {
    final topic = _bloodTypeToTopic(bloodType);
    await subscribeToTopic(topic);
  }

  Future<void> unsubscribeDonorFromBloodTypeTopic(
      String bloodType) async {
    final topic = _bloodTypeToTopic(bloodType);
    await unsubscribeFromTopic(topic);
  }

  String _bloodTypeToTopic(String bloodType) {
    return 'blood_${bloodType.replaceAll('+', '_pos').replaceAll('-', '_neg')}';
  }

  // ── Get Token ───────────────────────────────────────────────
  Future<String?> getToken() async {
    return await _messaging.getToken();
  }
}