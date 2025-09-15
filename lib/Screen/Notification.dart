
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:teacher/Service/ThemeProvider.dart';

class NotificationScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final notificationProvider = Provider.of<NotificationProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            child: const Text('Read All', style: TextStyle(color: Colors.white)),
            onPressed: () {
              notificationProvider.markAllRead();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All notifications marked as read')));
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notificationProvider.notifications.length,
        itemBuilder: (context, index) {
          final notif = notificationProvider.notifications[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: notif.isRead ? Colors.grey : Colors.blue.shade800,
                child: const Icon(Icons.notifications, color: Colors.white),
              ),
              title: Text(notif.title),
              subtitle: Text(notif.message),
              trailing: Text(notif.timeAgo),
              onTap: () {
                notificationProvider.markRead(notif.id);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NotificationDetailScreen(notification: notif),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// Notification Detail Screen showing summary

class NotificationDetailScreen extends StatelessWidget {
  final NotificationItem notification;

  NotificationDetailScreen({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Summary'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(notification.message, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Text('Received: ${notification.timeAgo}', style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

// NotificationSettingsScreen stub

class NotificationSettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: const Center(child: Text('Notification Settings Page')),
    );
  }
}