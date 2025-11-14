import 'package:flutter/foundation.dart';

// NOTE: Firebase dependencies removed from pubspec to avoid web compile
// errors in this workspace. This PushService keeps the same API but does
// not initialize Firebase. Use `markSoldOutLocally` to simulate a sold out
// notification during development.

// Simple push service that initializes Firebase Messaging and exposes a
// ValueNotifier containing the set of sold-out coffee item names.
//
// Expected FCM data message format (data payload):
// { "action": "sold_out", "item": "Latte" }

class PushService {
  // Exposed so UI can listen and react when an item becomes sold out.
  static final ValueNotifier<Set<String>> soldOutItems = ValueNotifier<Set<String>>({});

  /// Initialize Firebase and FCM. Call this early in app startup.
  static Future<void> initialize() async {
    // Firebase not initialized in this environment. Keep a no-op so callers
    // can still await this method during startup without failing.
    if (kDebugMode) print('PushService.initialize() no-op (Firebase disabled)');
    return Future.value();
  }

  // In the Firebase-enabled version this would handle incoming RemoteMessage
  // objects. Since Firebase is disabled here, keep the handler logic in a
  // simpler form that accepts a Map<String, dynamic> for local testing.
  static void _handleMessageData(Map<String, dynamic> data) {
    final action = data['action']?.toString();
    final item = data['item']?.toString();

    if (action == 'sold_out' && item != null && item.isNotEmpty) {
      // Update the sold-out set (produce new object to notify listeners)
      final current = Set<String>.from(soldOutItems.value);
      current.add(item);
      soldOutItems.value = current;
      if (kDebugMode) print('Marked sold out: $item');
    }
  }

  /// For convenience during development you can programmatically mark an
  /// item sold out without sending an FCM message.
  static void markSoldOutLocally(String item) {
    final current = Set<String>.from(soldOutItems.value);
    current.add(item);
    soldOutItems.value = current;
  }

  /// Helper to simulate receiving a data message. Kept for compatibility
  /// with the previous Firebase-enabled implementation.
  static void simulateDataMessage(Map<String, dynamic> data) => _handleMessageData(data);
}
