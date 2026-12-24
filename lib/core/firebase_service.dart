import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_options.dart';

/// Optional Firebase integration. The app remains usable before configuration.
class FirebaseService extends ChangeNotifier {
  FirebaseService._();
  static final instance = FirebaseService._();
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();
  static const _topic = 'math_sprint_updates';
  static const _pushKey = 'firebase_push_enabled';
  bool ready = false;
  bool pushEnabled = false;
  User? user;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  RemoteMessage? _pendingMessage;

  bool get supportsPush =>
      ready &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize() async {
    if (ready) return;
    try {
      final options = DefaultFirebaseOptions.currentPlatform;
      await Firebase.initializeApp(options: options);
      ready = true;
      user = FirebaseAuth.instance.currentUser;
      _authSubscription =
          FirebaseAuth.instance.authStateChanges().listen((value) {
        user = value;
        notifyListeners();
      });
      if (supportsPush) {
        final prefs = await SharedPreferences.getInstance();
        pushEnabled = prefs.getBool(_pushKey) ?? false;
        _messageSubscription = FirebaseMessaging.onMessage.listen((message) {
          if (pushEnabled) _showMessage(message);
        });
        _openedSubscription =
            FirebaseMessaging.onMessageOpenedApp.listen(_showMessage);
        final initial = await FirebaseMessaging.instance.getInitialMessage();
        if (initial != null) _showMessage(initial);
        if (pushEnabled) {
          try {
            final settings =
                await FirebaseMessaging.instance.getNotificationSettings();
            if (settings.authorizationStatus ==
                    AuthorizationStatus.authorized ||
                settings.authorizationStatus ==
                    AuthorizationStatus.provisional) {
              await FirebaseMessaging.instance.subscribeToTopic(_topic);
            }
          } catch (e) {
            debugPrint('Push subscription unavailable: $e');
          }
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Firebase initialization unavailable: $e');
    }
  }

  void _showMessage(RemoteMessage message) {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();
    final content =
        [title, body].whereType<String>().where((s) => s.isNotEmpty).join('\n');
    if (content.isEmpty) return;
    _pendingMessage = message;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pendingMessage != message) return;
      final messenger = messengerKey.currentState;
      if (messenger == null) return;
      _pendingMessage = null;
      messenger.showSnackBar(SnackBar(content: Text(content)));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void showPendingMessage() {
    final message = _pendingMessage;
    if (message != null) _showMessage(message);
  }

  Future<bool> setPushEnabled(bool enabled) async {
    if (!supportsPush) return false;
    final messaging = FirebaseMessaging.instance;
    final prefs = await SharedPreferences.getInstance();
    if (enabled) {
      final permission = await messaging.requestPermission();
      if (permission.authorizationStatus != AuthorizationStatus.authorized &&
          permission.authorizationStatus != AuthorizationStatus.provisional) {
        return false;
      }
      await messaging.subscribeToTopic(_topic);
    } else {
      await messaging.unsubscribeFromTopic(_topic);
    }
    await prefs.setBool(_pushKey, enabled);
    pushEnabled = enabled;
    notifyListeners();
    return true;
  }

  Future<void> signOut() => FirebaseAuth.instance.signOut();

  @override
  void dispose() {
    _authSubscription?.cancel();
    _messageSubscription?.cancel();
    _openedSubscription?.cancel();
    super.dispose();
  }
}
