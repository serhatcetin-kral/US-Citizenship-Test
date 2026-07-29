import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:upgrader/upgrader.dart';

import 'screens/state_selection_screen.dart';
import 'services/app_prompt_service.dart';
import 'package:flutter/foundation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MobileAds.instance.initialize();

  if (kDebugMode) {
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        testDeviceIds: [
          '6d810b74ed1179c04e9a72a595dde1f4',
        ],
      ),
    );
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const AmericanCitizenshipTestApp());
}

class AmericanCitizenshipTestApp extends StatefulWidget {
  const AmericanCitizenshipTestApp({super.key});

  @override
  State<AmericanCitizenshipTestApp> createState() =>
      _AmericanCitizenshipTestAppState();
}

class _AmericanCitizenshipTestAppState
    extends State<AmericanCitizenshipTestApp> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(
        const Duration(seconds: 6),
      );

      await AppPromptService.checkReviewPrompt();
    });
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
          durationUntilAlertAgain: const Duration(days: 3),
        ),
        showIgnore: false,
        showLater: true,
        child: const StateSelectionScreen(),
      ),
    );
  }
}