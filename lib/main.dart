import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:airman_mobile_app/brick/repository.dart';

import 'pages/login_page.dart';
import 'pages/home_page.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    await Repository.configure(databaseFactoryFfi);
  } else {
    await Repository.configure(databaseFactory);
  }

  await Repository().initialize();

  runApp(const FlightLogbookApp());
}

class FlightLogbookApp extends StatelessWidget {
  const FlightLogbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E1A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF1E90FF),
          surface: Color(0xFF141824),
        ),
        fontFamily: 'Roboto',
        sliderTheme: const SliderThemeData(
          activeTrackColor: Colors.white12,
        ),
      ),
      home: const _AuthGate(),
    );
  }
}

// Decides: show Login or Home based on auth state
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session != null) {
          return const HomePage();
        }
        return const LoginPage();
      },
    );
  }
}
