import 'dart:async';
import 'package:flutter/foundation.dart';

class Reminder {
  final String title;
  final String body;
  final DateTime scheduledAt;

  Reminder({required this.title, required this.body, required this.scheduledAt});
}


class ReminderService {
  ReminderService._private();
  static final ReminderService instance = ReminderService._private();

  final ValueNotifier<Reminder?> currentReminder = ValueNotifier<Reminder?>(null);

  Timer? _timer;

  /// Schedule a reminder after [delay]. If a reminder is already scheduled
  /// it will be replaced.
  void schedule({required Duration delay, required String title, required String body}) {
    _timer?.cancel();
    final scheduledAt = DateTime.now().add(delay);
    final reminder = Reminder(title: title, body: body, scheduledAt: scheduledAt);
    _timer = Timer(delay, () {
   
      currentReminder.value = reminder;
      
    });
   
    currentReminder.value = reminder;
    if (kDebugMode) print('Reminder scheduled at $scheduledAt: $title');
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    currentReminder.value = null;
    if (kDebugMode) print('Reminder canceled');
  }
}
