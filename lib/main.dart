import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'hub/hub_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MindArcadeApp());
}

class MindArcadeApp extends StatelessWidget {
  const MindArcadeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MindArcade',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF08090F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE8D5B7),
          surface: Color(0xFF0F1018),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      home: const HubScreen(),
    );
  }
}
