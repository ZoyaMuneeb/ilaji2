import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ilaji/pages/my_profile_page.dart';

import 'pages/splash_screen.dart';
import 'pages/pregnancy_info_page.dart';
import 'pages/before_taking_page.dart';
import 'pages/dosage_page.dart'; // Make sure this path is correct
import 'package:ilaji/pages/home_page.dart';
import 'pages/side_effects_page.dart';
import 'pages/before_taking_page.dart';
import 'pages/interactions_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: "assets/.env");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ilaji App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      //home: BeforeTakingPage(medName: 'Astatin'), // Skip directly to home
      home: const SplashScreen(), // Comment this out
      routes: {
        '/profile': (context) => const MyProfilePage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/pregnancy') {
          final medName = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => PregnancyInfoPage(medName: medName),
          );
        }

        if (settings.name == '/side-effects') {
          final medName = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => SideEffectsPage(medName: medName),
          );
        }

        if (settings.name == '/dosage') {
          final medName = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => DosagePage(medName: medName),
          );
        }
        if (settings.name == '/before-taking') {
          final medName = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => BeforeTakingPage(medName: medName),
          );
        }
        if (settings.name == '/interactions') {
          final medName = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => InteractionsPage(medName: medName),
          );
        }
        return null;
      },
    );

  }
}
