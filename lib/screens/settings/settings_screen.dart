// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/medicine_provider.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/email_otp_config_dialog.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/sms_gateway_config_dialog.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<MedicineProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(theme, 'Preferences'),
                const SizedBox(height: AppConstants.paddingS),
                CustomCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      // Notification toggle
                      SwitchListTile(
                        secondary: const Icon(Icons.notifications_outlined),
                        title: const Text('Enable Reminders'),
                        subtitle: Text(
                          provider.reminderWarning ??
                              'Get notified when it is time for medicine',
                        ),
                        value: provider.notificationsEnabled,
                        onChanged: (value) {
                          provider.setNotificationsEnabled(value);
                        },
                      ),
                      if (provider.notificationsEnabled) ...[
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: const Icon(Icons.volume_up_outlined),
                          title: const Text('Reminder Sound'),
                          subtitle: Text(provider.reminderSound),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showSoundDialog(context, provider),
                        ),
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: Icon(
                            provider.exactAlarmsAllowed
                                ? Icons.alarm_outlined
                                : Icons.warning_amber_rounded,
                            color: provider.exactAlarmsAllowed
                                ? theme.colorScheme.primary
                                : theme.colorScheme.error,
                          ),
                          title: const Text('Exact Alarm Permission'),
                          subtitle: Text(
                            provider.exactAlarmsAllowed
                                ? 'Allowed — alarms ring on the exact minute'
                                : 'Tap to enable "Alarms & reminders" in phone settings',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => provider.openExactAlarmSettings(),
                        ),
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: const Icon(Icons.alarm_on_outlined),
                          title: const Text('Test Medicine Alarm'),
                          subtitle: const Text('Ring full-screen phone alarm & vibration now'),
                          trailing: const Icon(Icons.play_arrow_outlined),
                          onTap: () async {
                            final error = await provider.sendTestNotification();
                            if (!context.mounted || error == null) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error)),
                            );
                          },
                        ),
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: const Icon(Icons.mark_email_read_outlined),
                          title: const Text('Email OTP Sender (Gmail)'),
                          subtitle: const Text('Configure sender Gmail & App Password'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            final saved = await showDialog<bool>(
                              context: context,
                              builder: (_) => const EmailOtpConfigDialog(),
                            );
                            if (saved == true && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Gmail SMTP OTP settings saved.'),
                                ),
                              );
                            }
                          },
                        ),
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: const Icon(Icons.sms_outlined),
                          title: const Text('SMS OTP Gateway'),
                          subtitle: const Text('Fast2SMS, MSG91, Twilio, or PHP API'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            final saved = await showDialog<bool>(
                              context: context,
                              builder: (_) => const SmsGatewayConfigDialog(),
                            );
                            if (saved == true && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('SMS OTP gateway settings saved.'),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: Icon(Icons.logout, color: theme.colorScheme.error),
                        title: Text('Logout', style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          provider.currentUserName != null &&
                                  provider.currentUserEmail != null
                              ? '${provider.currentUserName} (${provider.currentUserEmail})'
                              : (provider.currentUserEmail ?? 'Sign out of your account'),
                        ),
                        onTap: () => _logout(context, provider),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.paddingL),

                _buildSectionHeader(theme, 'Appearance'),
                const SizedBox(height: AppConstants.paddingS),
                CustomCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      RadioListTile<ThemeMode>(
                        secondary: const Text('☀', style: TextStyle(fontSize: 18)),
                        title: const Text('Light'),
                        value: ThemeMode.light,
                        groupValue: provider.themeMode,
                        activeColor: theme.colorScheme.primary,
                        onChanged: (ThemeMode? val) {
                          if (val != null) provider.setThemeMode(val);
                        },
                      ),
                      const Divider(height: 1, indent: 56),
                      RadioListTile<ThemeMode>(
                        secondary: const Text('🌙', style: TextStyle(fontSize: 18)),
                        title: const Text('Dark'),
                        value: ThemeMode.dark,
                        groupValue: provider.themeMode,
                        activeColor: theme.colorScheme.primary,
                        onChanged: (ThemeMode? val) {
                          if (val != null) provider.setThemeMode(val);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.paddingL),

                _buildSectionHeader(theme, 'About'),
                const SizedBox(height: AppConstants.paddingS),
                CustomCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(Icons.info_outline),
                        title: Text('Version'),
                        trailing: Text('1.0.0 (Build 1)'),
                      ),
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined),
                        title: const Text('Privacy Policy'),
                        subtitle: const Text('Local-first and privacy-focused'),
                        trailing: const Icon(Icons.security, size: 18),
                        onTap: () {
                          _showPrivacyDialog(context);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.paddingL),

                _buildSectionHeader(theme, 'Danger Zone', isDanger: true),
                const SizedBox(height: AppConstants.paddingS),
                CustomCard(
                  padding: EdgeInsets.zero,
                  borderColor: theme.colorScheme.error.withOpacity(0.3),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.history_outlined, color: theme.colorScheme.error),
                        title: Text('Clear History', style: TextStyle(color: theme.colorScheme.error)),
                        subtitle: const Text('Delete all taken/skipped records'),
                        onTap: () => _showDestructiveDialog(
                          context: context,
                          title: 'Clear History?',
                          content: 'This will delete all past medicine intake records. Your active medicines will not be deleted. This action cannot be undone.',
                          confirmText: 'Clear',
                          onConfirm: () async {
                            await provider.clearHistory();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('History cleared successfully.')),
                              );
                            }
                          },
                        ),
                      ),
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: Icon(Icons.delete_forever_outlined, color: theme.colorScheme.error),
                        title: Text('Reset All Data', style: TextStyle(color: theme.colorScheme.error)),
                        subtitle: const Text('Permanently delete all medicines and logs'),
                        onTap: () => _showDestructiveDialog(
                          context: context,
                          title: 'Reset Application Data?',
                          content: 'This will delete all medicines, active reminders, and intake logs. The app will revert to a fresh install state.',
                          confirmText: 'Reset Everything',
                          onConfirm: () async {
                            await provider.clearAllData();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Application reset successfully.')),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title, {bool isDanger = false}) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: isDanger ? theme.colorScheme.error : theme.colorScheme.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }



  void _showSoundDialog(BuildContext context, MedicineProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Reminder Sound'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['Default', 'Soft Chime', 'Alert Beep', 'Silent'].map((sound) {
              return RadioListTile<String>(
                title: Text(sound),
                value: sound,
                groupValue: provider.reminderSound,
                onChanged: (value) {
                  if (value != null) {
                    provider.setReminderSound(value);
                    Navigator.pop(context);
                  }
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Privacy & Security'),
          content: const Text(
            'Medicine Reminder is built with privacy in mind.\n\n'
            '• All data is stored locally on your device in a secure SQLite database.\n'
            '• There are no servers, cloud syncs, or third-party tracking services.\n'
            '• Your medical information never leaves your phone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showDestructiveDialog({
    required BuildContext context,
    required String title,
    required String content,
    required String confirmText,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              onPressed: () {
                onConfirm();
                Navigator.pop(context);
              },
              child: Text(confirmText),
            ),
          ],
        );
      },
    );
  }

  void _logout(BuildContext context, MedicineProvider provider) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () async {
                final navigator = Navigator.of(context);
                navigator.pop(); // Close dialog
                await provider.logout();
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}
