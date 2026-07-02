import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/home_screen.dart';
import 'screens/state_selection_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const AmericanCitizenshipTestApp());
}

class AmericanCitizenshipTestApp extends StatelessWidget {
  const AmericanCitizenshipTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'US Citizenship Test',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),

      //  home: const StateSelectionScreen(),
      home: const StateSelectionScreen(),
    );
  }
}