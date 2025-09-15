import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode;
  ThemeProvider(this._isDarkMode);

  bool get isDarkMode => _isDarkMode;

  void toggleTheme(bool value) {
    if (_isDarkMode != value) {
      _isDarkMode = value;
      notifyListeners();
    }
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String timeAgo;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    this.isRead = false,
  });
}
class NotificationProvider extends ChangeNotifier {
  List<NotificationItem> _notifications = List.generate(
      10,
          (index) => NotificationItem(
        id: index.toString(),
        title: 'Notification ${index + 1}',
        message: 'This is notification message ${index + 1}',
        timeAgo: '${index + 1}h ago',
        isRead: false,
      ));

  List<NotificationItem> get notifications => _notifications;

  void markAllRead() {
    for (var notif in _notifications) {
      notif.isRead = true;
    }
    notifyListeners();
  }

  void markRead(String id) {
    final notif = _notifications.firstWhere((n) => n.id == id, orElse: () => null as NotificationItem);
    if (notif != null && !notif.isRead) {
      notif.isRead = true;
      notifyListeners();
    }
  }
}