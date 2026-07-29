import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/app_store_service.dart';
import 'legal/about_app_screen.dart';
import 'legal/privacy_policy_screen.dart';
import 'legal/terms_of_use_screen.dart';
import 'package:upgrader/upgrader.dart';

import 'state_selection_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _contactUs(BuildContext context) async {
    final emailUri = Uri(
      scheme: 'mailto',
      path: 'serhatamerica.sc@gmail.com',
      queryParameters: {
        'subject': 'US Citizenship Test App Support',
        'body': '''
Hello,

I need help with the US Citizenship Test app.

My message:

''',
      },
    );

    final launched = await launchUrl(
      emailUri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No email application is available on this device.',
          ),
        ),
      );
    }
  }
  Future<void> _checkForUpdates(BuildContext context) async {
    final upgrader = Upgrader.sharedInstance;

    try {
      // Refresh information from the App Store or Google Play.
      await upgrader.initialize();
      await upgrader.updateVersionInfo();

      if (!context.mounted) return;

      if (upgrader.isUpdateAvailable()) {
        final storeVersion =
            upgrader.currentAppStoreVersion ?? 'the latest version';

        showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              icon: const Icon(
                Icons.system_update,
                size: 42,
              ),
              title: const Text('Update Available'),
              content: Text(
                'Version $storeVersion is available. '
                    'Would you like to update the app now?',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Later'),
                ),
                FilledButton(
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    await upgrader.sendUserToAppStore();
                  },
                  child: const Text('Update Now'),
                ),
              ],
            );
          },
        );
      } else {
        showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              icon: const Icon(
                Icons.check_circle_outline,
                size: 42,
              ),
              title: const Text("You're Up to Date"),
              content: const Text(
                'You already have the latest version of the app.',
              ),
              actions: [
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to check for updates. Please check your internet connection.',
          ),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 12),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "General",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text("Language"),
                  subtitle: const Text("Coming soon"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text("Change State"),
                  subtitle: const Text(
                    "Update your state-specific answers",
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final changedState = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StateSelectionScreen(
                          isChangingState: true,
                        ),
                      ),
                    );

                    if (changedState != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'State changed to $changedState',
                          ),
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.dark_mode_outlined),
                  title: const Text("Theme"),
                  subtitle: const Text("Coming soon"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.volume_up_outlined),
                  title: const Text("Speech"),
                  subtitle: const Text("Coming soon"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.system_update_outlined),
                  title: const Text("Check for Updates"),
                  subtitle: const Text(
                    "Check for the latest app version",
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await _checkForUpdates(context);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Support",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.star_rate_outlined),
                  title: const Text("Rate App"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await AppStoreService.openReviewPage();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: const Text("Share App"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await AppStoreService.shareApp();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: const Text("Contact Us"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    _contactUs(context);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Legal",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.privacy_tip_outlined,
                  ),
                  title: const Text("Privacy Policy"),
                  trailing: const Icon(
                    Icons.chevron_right,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                        const PrivacyPolicyScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.description_outlined,
                  ),
                  title: const Text("Terms of Use"),
                  trailing: const Icon(
                    Icons.chevron_right,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                        const TermsOfUseScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text("About"),
                  trailing: const Icon(
                    Icons.chevron_right,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                        const AboutAppScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          const Center(
            child: Column(
              children: [
                Text(
                  "US Citizenship Prep Master",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "Version 1.0.0",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}