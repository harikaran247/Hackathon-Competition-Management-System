import 'package:flutter/material.dart';
import '../../services/prefs_service.dart';
import '../../theme/app_theme.dart';
import 'about_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = true;
  bool _pushNotifications = true;
  bool _emailAlerts = false;

  @override
  void initState() {
    super.initState();
    _darkMode = PrefsService.isDarkMode;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: AppTheme.textPrimary),
                    ),
                    const Text(
                      'Settings',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    const Text('Preference Settings',
                        style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                            letterSpacing: 1)),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: const Text('Dark Mode Theme',
                                style: TextStyle(
                                    color: AppTheme.textPrimary, fontSize: 14)),
                            subtitle: const Text('Use dynamic dark appearance',
                                style: TextStyle(
                                    color: AppTheme.textSecondary, fontSize: 11)),
                            value: _darkMode,
                            activeColor: AppTheme.primaryPurple,
                            onChanged: (val) async {
                              await PrefsService.setDarkMode(val);
                              setState(() => _darkMode = val);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Theme preference saved. Restart app to apply.'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            title: const Text('Push Notifications',
                                style: TextStyle(
                                    color: AppTheme.textPrimary, fontSize: 14)),
                            subtitle: const Text('Receive real-time system alerts',
                                style: TextStyle(
                                    color: AppTheme.textSecondary, fontSize: 11)),
                            value: _pushNotifications,
                            activeColor: AppTheme.primaryPurple,
                            onChanged: (val) {
                              setState(() => _pushNotifications = val);
                            },
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            title: const Text('Email Communications',
                                style: TextStyle(
                                    color: AppTheme.textPrimary, fontSize: 14)),
                            subtitle: const Text('Get event reminders by email',
                                style: TextStyle(
                                    color: AppTheme.textSecondary, fontSize: 11)),
                            value: _emailAlerts,
                            activeColor: AppTheme.primaryPurple,
                            onChanged: (val) {
                              setState(() => _emailAlerts = val);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('System Info',
                        style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                            letterSpacing: 1)),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.info_outline_rounded,
                                color: AppTheme.primaryPurple),
                            title: const Text('About HackHub',
                                style: TextStyle(
                                    color: AppTheme.textPrimary, fontSize: 14)),
                            trailing: const Icon(Icons.chevron_right_rounded,
                                color: AppTheme.textSecondary),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AboutScreen()),
                              );
                            },
                          ),
                          const Divider(height: 1),
                          const ListTile(
                            leading: Icon(Icons.shield_outlined,
                                color: AppTheme.primaryPurple),
                            title: Text('Privacy Policy',
                                style: TextStyle(
                                    color: AppTheme.textPrimary, fontSize: 14)),
                            trailing: Icon(Icons.chevron_right_rounded,
                                color: AppTheme.textSecondary),
                          ),
                          const Divider(height: 1),
                          const ListTile(
                            leading: Icon(Icons.terminal_rounded,
                                color: AppTheme.primaryPurple),
                            title: Text('Version',
                                style: TextStyle(
                                    color: AppTheme.textPrimary, fontSize: 14)),
                            trailing: Text('1.0.0',
                                style: TextStyle(
                                    color: AppTheme.textSecondary, fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
