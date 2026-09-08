import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/app_store_service.dart';
import 'legal/about_app_screen.dart';
import 'legal/privacy_policy_screen.dart';
import 'legal/terms_of_use_screen.dart';
import 'state_selection_screen.dart';
import 'settings/speech_settings_screen.dart';
import '../services/favorites_service.dart';
import '../services/statistics_service.dart';
import '../services/study_progress_service.dart';
import '../services/ad_consent_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedState = 'Select State';

  @override
  void initState() {
    super.initState();
    _loadSelectedState();
  }

  Future<void> _resetStudyProgress() async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.restart_alt_rounded,
            size: 44,
            color: Colors.orange,
          ),
          title: const Text(
            'Reset Study Progress?',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'This will remove all saved study progress. '
                'Your favorites, statistics, state, and speech settings will not be changed.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (shouldReset != true) return;

    await StudyProgressService.resetStudyProgress();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Study progress has been reset.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _resetStatistics() async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.bar_chart_rounded,
            size: 44,
            color: Colors.indigo,
          ),
          title: const Text(
            'Reset Statistics?',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'This will permanently remove all saved test scores '
                'and statistics.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (shouldReset != true) return;

    await StatisticsService.resetStatistics();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Statistics have been reset.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  Future<void> _loadSelectedState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedState = prefs.getString('selected_state');

    if (!mounted) return;

    setState(() {
      _selectedState = savedState ?? 'Select State';
    });
  }

  Future<void> _changeState() async {
    final changedState = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const StateSelectionScreen(
          isChangingState: true,
        ),
      ),
    );

    if (changedState == null || !mounted) return;

    setState(() {
      _selectedState = changedState;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'State changed to $changedState',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _contactUs() async {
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

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No email application is available on this device.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _checkForUpdates() async {
    final upgrader = Upgrader.sharedInstance;

    try {
      await upgrader.initialize();
      await upgrader.updateVersionInfo();

      if (!mounted) return;

      if (upgrader.isUpdateAvailable()) {
        final storeVersion =
            upgrader.currentAppStoreVersion ?? 'the latest version';

        await showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              icon: const Icon(
                Icons.system_update_rounded,
                size: 44,
                color: Colors.blue,
              ),
              title: const Text(
                'Update Available',
                textAlign: TextAlign.center,
              ),
              content: Text(
                'Version $storeVersion is available. '
                    'Would you like to update the app now?',
                textAlign: TextAlign.center,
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
        await showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                size: 44,
                color: Colors.green,
              ),
              title: const Text(
                "You're Up to Date",
                textAlign: TextAlign.center,
              ),
              content: const Text(
                'You already have the latest version of the app.',
                textAlign: TextAlign.center,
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
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to check for updates. '
                'Please check your internet connection.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _sectionTitle(
      BuildContext context,
      String title,
      ) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: 8,
      ),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: Theme.of(context)
              .colorScheme
              .primary,
        ),
      ),
    );
  }

  Widget _settingsCard({
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      elevation: 1.5,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: children,
      ),
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      indent: 78,
      endIndent: 16,
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool showArrow = true,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 7,
      ),
      leading: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 25,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Text(
          subtitle,
          style: TextStyle(
            fontSize: 13.5,
            color: Colors.grey.shade600,
          ),
        ),
      ),
      trailing: showArrow
          ? const Icon(
        Icons.chevron_right_rounded,
      )
          : null,
      onTap: onTap,
    );
  }

  void _showComingSoon(
      String featureName,
      ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$featureName is coming soon.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _resetFavorites() async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.favorite_outline_rounded,
            size: 44,
            color: Colors.pink,
          ),
          title: const Text(
            'Reset Favorites?',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'This will remove all questions from your favorites. '
                'This action cannot be undone.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (shouldReset != true) return;

    await FavoritesService.clearFavorites();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'All favorites have been removed.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor =
    Theme.of(context).brightness == Brightness.dark
        ? Theme.of(context).colorScheme.surface
        : const Color(0xFFF5F7FB);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(
            top: 12,
            bottom: 40,
          ),
          children: [
            _sectionTitle(
              context,
              'General',
            ),

            _settingsCard(
              children: [
                _settingsTile(
                  icon: Icons.location_on_outlined,
                  iconColor: Colors.red,
                  title: 'State',
                  subtitle: _selectedState,
                  onTap: _changeState,
                ),

                _divider(),

                _settingsTile(
                  icon: Icons.language_rounded,
                  iconColor: Colors.blue,
                  title: 'Language',
                  subtitle: 'English • Coming soon',
                  onTap: () {
                    _showComingSoon('Language selection');
                  },
                ),

                _divider(),

                _settingsTile(
                  icon: Icons.volume_up_outlined,
                  iconColor: Colors.deepPurple,
                  title: 'Speech',
                  subtitle: 'Voice speed, pitch, and test speech',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                        const SpeechSettingsScreen(),
                      ),
                    );
                  },
                ),

                _divider(),

                _settingsTile(
                  icon: Icons.system_update_outlined,
                  iconColor: Colors.green,
                  title: 'Check for Updates',
                  subtitle: 'Check for the latest app version',
                  onTap: _checkForUpdates,
                ),
              ],
            ),

            const SizedBox(height: 24),

            _sectionTitle(
              context,
              'Study',
            ),

            _settingsCard(
              children: [
                _settingsTile(
                  icon: Icons.restart_alt_rounded,
                  iconColor: Colors.orange,
                  title: 'Reset Study Progress',
                  subtitle: 'Clear your study progress',
                  onTap: _resetStudyProgress,
                ),

                _divider(),

                _settingsTile(
                  icon: Icons.bar_chart_rounded,
                  iconColor: Colors.indigo,
                  title: 'Reset Statistics',
                  subtitle: 'Clear test scores and statistics',
                  onTap: _resetStatistics,
                ),

                _divider(),

                _settingsTile(
                  icon: Icons.favorite_outline_rounded,
                  iconColor: Colors.pink,
                  title: 'Reset Favorites',
                  subtitle: 'Remove all favorite questions',
                  onTap: _resetFavorites,
                ),
              ],
            ),

            const SizedBox(height: 24),

            _sectionTitle(
              context,
              'Support',
            ),

            _settingsCard(
              children: [
                _settingsTile(
                  icon: Icons.star_outline_rounded,
                  iconColor: Colors.amber.shade700,
                  title: 'Rate App',
                  subtitle: 'Support us with a review',
                  onTap: () async {
                    await AppStoreService.openReviewPage();
                  },
                ),

                _divider(),

                _settingsTile(
                  icon: Icons.share_outlined,
                  iconColor: Colors.teal,
                  title: 'Share App',
                  subtitle: 'Share with friends and family',
                  onTap: () async {
                    await AppStoreService.shareApp();
                  },
                ),

                _divider(),

                _settingsTile(
                  icon: Icons.mail_outline_rounded,
                  iconColor: Colors.cyan.shade700,
                  title: 'Contact Us',
                  subtitle: 'Questions, help, or feedback',
                  onTap: _contactUs,
                ),
              ],
            ),

            const SizedBox(height: 24),

            _sectionTitle(
              context,
              'Legal',
            ),

            _settingsCard(
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable:
                  AdConsentService.instance.privacyOptionsRequired,
                  builder: (context, required, child) {
                if (!required) {
                return const SizedBox.shrink();
                }

                return Column(
                children: [
                _settingsTile(
                icon: Icons.shield_outlined,
                iconColor: Colors.green,
                title: 'Privacy Options',
                subtitle: 'Manage your advertising privacy choices',
                onTap: () async {
                await AdConsentService.instance
                    .showPrivacyOptions();
                },
                ),

                _divider(),
                ],
                );
                },
                ),
                _settingsTile(
                  icon: Icons.privacy_tip_outlined,
                  iconColor: Colors.blueGrey,
                  title: 'Privacy Policy',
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

                _divider(),

                _settingsTile(
                  icon: Icons.description_outlined,
                  iconColor: Colors.brown,
                  title: 'Terms of Use',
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

                _divider(),

                _settingsTile(
                  icon: Icons.info_outline_rounded,
                  iconColor: Colors.grey.shade700,
                  title: 'About App',
                  subtitle: 'App information and version',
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

            const SizedBox(height: 32),

            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.account_balance_rounded,
                    size: 32,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'US Citizenship Prep Master',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}