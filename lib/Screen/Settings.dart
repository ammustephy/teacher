
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:teacher/Screen/Notification.dart';
import 'package:teacher/Service/ThemeProvider.dart';

import 'Profile.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: ListView(
          children: [
            // ----------------- First Container -----------------
            _buildSettingsContainer(
              context,
              title: "Notifications",
              children: [
                _buildSettingsItem(
                  context,
                  Icons.phone_android,
                  'Push Notifications',
                      () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => NotificationSettingsScreen())),
                ),
                _buildSettingsItem(
                  context,
                  Icons.email,
                  'Email Notifications',
                      () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => NotificationSettingsScreen())),
                ),
                _buildSettingsItem(
                  context,
                  Icons.volume_down,
                  'Sound Notifications',
                      () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => NotificationSettingsScreen())),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ----------------- Second Container -----------------
            _buildSettingsContainer(
              context,
              title: "Account",
              children: [
                _buildSettingsItem(
                  context,
                  Icons.person,
                  'Profile Settings',
                      () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ProfileScreen())),
                ),
                _buildSettingsItem(
                  context,
                  Icons.lock,
                  'Change Password',
                      () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => NotificationSettingsScreen())),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _buildSettingsContainer(
              context,
              title: "Appearance & Behavior",
              children: [
                _buildSettingsItem(
                  context,
                  Icons.dark_mode_outlined,
                  'Dark Mode',
                      () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ProfileScreen())),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildSettingsContainer(
              context,
              title: "Security & Privacy",
              children: [
                _buildSettingsItem(
                  context,
                  Icons.security,
                  'Biometric Authentication',
                      () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ProfileScreen())),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _buildSettingsContainer(
              context,
              title: "Support",
              children: [
                _buildSettingsItem(
                  context,
                  Icons.question_mark,
                  'Help & Support',
                      () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ProfileScreen())),
                ),
                _buildSettingsItem(
                  context,
                  Icons.info,
                  'About',
                      () => showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('About'),
                      content: const Text(
                        'Teacher App v1.0.0\nDeveloped for educational purposes.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ----------------- Third Container -----------------
            // _buildSettingsContainer(
            //   context,
            //   title: "Preferences",
            //   children: [
            //     _buildSettingsItem(
            //       context,
            //       Icons.palette,
            //       'Theme',
            //           () => themeProvider.toggleTheme(),
            //     ),
            //     _buildSettingsItem(
            //       context,
            //       Icons.language,
            //       'Language',
            //           () {},
            //     ),
            //   ],
            // ),
          ],
        ),
      ),
    );
  }

  // Reusable container builder
  Widget _buildSettingsContainer(BuildContext context,
      {required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 3,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  // Your existing settings list tile builder
  Widget _buildSettingsItem(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue.shade800),
      title: Text(title),
      onTap: onTap,
    );
  }
}
