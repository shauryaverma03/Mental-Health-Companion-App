import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:saathi/pages/splash_auth_gate.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() => launchApp();

Future<void> launchApp({Future<void> Function()? configureAuth}) async {
  if (!kDebugMode &&
      (const bool.fromEnvironment('LOCAL_SIMULATOR_MODE') ||
          const bool.fromEnvironment('ALLOW_LOCAL_BACKEND'))) {
    throw StateError('Local development settings cannot be used in a release.');
  }
  WidgetsFlutterBinding.ensureInitialized();

  // Optional: catch Flutter framework errors and print them
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };

  var firebaseInitialized = false;
  try {
    // Native Firebase initialization may already have created the default app.
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    // If we get past the check (or if we just initialized), mark as true
    firebaseInitialized = true;
  } catch (e, stack) {
    // Specifically ignore the duplicate app error if it somehow slips through
    if (e.toString().contains('duplicate-app')) {
      debugPrint(
          'Firebase already initialized (Hot Restart detected). Continuing...');
      firebaseInitialized = true;
    } else {
      debugPrint('Firebase initialization error: $e');
      debugPrintStack(stackTrace: stack);
      firebaseInitialized = false;
    }
  }

  if (firebaseInitialized && configureAuth != null) {
    await configureAuth();
  }
  runApp(MyApp(firebaseInitialized: firebaseInitialized));
}

class MyApp extends StatelessWidget {
  final bool firebaseInitialized;

  const MyApp({Key? key, required this.firebaseInitialized}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Saathi',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.transparent,
        fontFamily: 'Poppins',
      ),
      debugShowCheckedModeBanner: false,

      // Wrap every route with a full-screen gradient
      builder: (BuildContext context, Widget? child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF9ED8F6), // top — soft sky blue
                Color(0xFFE8F8FC), // mid — very light sky tint
                Colors.white, // bottom — white
              ],
              stops: [0.0, 0.6, 1.0],
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },

      // If Firebase failed to initialize show a clear friendly screen, otherwise
      // continue to the SplashAuthGate.
      home: firebaseInitialized
          ? const SplashAuthGate()
          : const _FirebaseErrorScreen(),
    );
  }
}

class _FirebaseErrorScreen extends StatelessWidget {
  const _FirebaseErrorScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: Card(
          elevation: 6,
          margin: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                SizedBox(height: 12),
                Text(
                  'Unable to initialize Firebase',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Check your GoogleService-Info.plist and firebase_options.dart configuration, then restart the app.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
