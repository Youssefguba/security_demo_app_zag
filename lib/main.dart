import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/notes_service.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/add_note_screen.dart';
import 'screens/profile_screen.dart';

// TODO (SECURITY - M7): Build without obfuscation enabled.
//      Before release run: flutter build apk --obfuscate --split-debug-info=./debug-info
// WHY: Without obfuscation, the compiled binary contains the original class names, method names,
//      and field names from your Dart code. A reverse engineer can run a decompiler on your APK
//      and immediately read readable symbols like "AuthService", "savePassword", "kApiKey".
//      Obfuscation renames these to meaningless identifiers (a, b, c) making the code significantly
//      harder to analyse. The --split-debug-info flag saves a mapping file so your own crash
//      reports (e.g. from Firebase Crashlytics) can still be de-obfuscated, while the public APK
//      stays opaque to outsiders.

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          // TODO (SECURITY - M5): This disables ALL certificate validation.
          //      This is the most dangerous line in this file. Remove entirely in production.
          //      Never ship an app with badCertificateCallback returning true.
          // WHY: This single lambda overrides the entire TLS handshake and accepts every certificate
          //      unconditionally — expired, self-signed, issued for a completely different domain,
          //      or forged by a man-in-the-middle. It is the equivalent of removing the lock from
          //      your front door. It is common in development to avoid certificate setup, but it is
          //      trivially forgotten and shipped in production builds. The correct fix for development
          //      is to install a proper cert (e.g. mkcert) rather than disabling validation globally.
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  // TODO (SECURITY - M5): Remove this line entirely.
  // WHY: This line installs MyHttpOverrides as the global override for every HttpClient created
  //      anywhere in the app — including by third-party packages. One line disables TLS for the
  //      entire application. Removing the class and this line restores the default behaviour,
  //      where the OS validates certificates normally using the system trust store.
  HttpOverrides.global = MyHttpOverrides();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => NotesService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SecureVault',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue)),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
        '/add-note': (_) => const AddNoteScreen(),
        '/profile': (_) => const ProfileScreen(),
      },
    );
  }
}
