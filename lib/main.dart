import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'welcome_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBV4wn8zTdy0XXhCmQ2iaDWSzM2yakpmSQ",
        appId: "1:519367544677:web:2d5b3dec8a9564841d1b8c",
        messagingSenderId: "519367544677",
        projectId: "atmoscore-2f427",
        databaseURL:
            "https://atmoscore-2f427-default-rtdb.asia-southeast1.firebasedatabase.app/",
      ),
    );
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }
  runApp(const AtmosScannerApp());
}

class AtmosScannerApp extends StatefulWidget {
  const AtmosScannerApp({super.key});

  @override
  State<AtmosScannerApp> createState() => _AtmosScannerAppState();
}

class _AtmosScannerAppState extends State<AtmosScannerApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void toggleTheme() {
    setState(() {
      _themeMode = (_themeMode == ThemeMode.light)
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ATMOS CORE',
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.lightBlueAccent,
        brightness: Brightness.light,
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.lightBlueAccent,
        brightness: Brightness.dark,
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: WelcomePage(onThemeToggle: toggleTheme),
    );
  }
}
