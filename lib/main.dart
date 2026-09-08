import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:upgrader/upgrader.dart';

import 'screens/state_selection_screen.dart';
import 'services/ad_consent_service.dart';
import 'services/app_prompt_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const AmericanCitizenshipTestApp());
}

class AmericanCitizenshipTestApp extends StatefulWidget {
  const AmericanCitizenshipTestApp({
    super.key,
  });

  @override
  State<AmericanCitizenshipTestApp> createState() =>
      _AmericanCitizenshipTestAppState();
}

class _AmericanCitizenshipTestAppState
    extends State<AmericanCitizenshipTestApp> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback(
          (_) async {
        // Start UMP consent + AdMob initialization.
        AdConsentService.instance.initialize();

        // Wait before showing review/share prompts
        // so they do not appear immediately at startup.
        await Future<void>.delayed(
          const Duration(seconds: 6),
        );

        if (!mounted) {
          return;
        }

        await AppPromptService.checkReviewPrompt();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'US Citizenship Test',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: UpgradeAlert(
        upgrader: Upgrader(
          durationUntilAlertAgain:
          const Duration(days: 3),
        ),
        showIgnore: false,
        showLater: true,
        child: const StateSelectionScreen(),
      ),
    );
  }
}