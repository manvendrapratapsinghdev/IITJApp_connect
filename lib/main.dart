import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/terms_conditions_screen.dart';
import 'widgets/auth_wrapper.dart';
import 'services/Session/device_token_service.dart';
import 'services/firebase_messaging_service.dart';
import 'services/network_service/simple_cache.dart';
import 'constants/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Status bar configuration is now handled dynamically in ThemeProvider

  // Initialize Firebase with error handling
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');
  } catch (e) {
    if (e.toString().contains('duplicate-app')) {
      print('⚠️ Firebase already initialized, continuing...');
    } else {
      print('❌ Firebase initialization error: $e');
      rethrow;
    }
  }

  // Initialize theme provider only in main
  await ThemeProvider.instance.initialize();

  // Initialize and cleanup cache on app start
  SimpleCache.instance.initializeAndCleanup();

  // Note: Firebase messaging service will be initialized in AuthWrapper
  // after the app and navigator are fully ready

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  MyApp({Key? key}) : super(key: key);

  // Global navigation key for session management
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeProvider _themeProvider = ThemeProvider.instance;

  @override
  void initState() {
    super.initState();
    _themeProvider.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    _themeProvider.removeListener(_onThemeChanged);
    super.dispose();
  }

  void _onThemeChanged() {
    setState(() {});
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AIGyan Connect',
      navigatorKey: MyApp.navigatorKey,
      themeMode: _themeProvider.materialThemeMode,
      home: const AuthWrapper(), // Use AuthWrapper to check authentication
      routes: {
        '/login': (context) => LoginScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/landing': (context) => const LandingScreen(),
        '/privacy-policy': (context) => const PrivacyPolicyScreen(),
        '/terms-conditions': (context) => const TermsConditionsScreen(),
      },
    );
  }
}
