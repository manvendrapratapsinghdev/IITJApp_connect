import 'package:flutter/material.dart';
import '../services/Session/session_manager.dart';
import '../services/firebase_messaging_service.dart';
import '../screens/login_screen.dart';
import '../screens/landing_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> with WidgetsBindingObserver {
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeApp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      debugPrint('📱 App resumed from background');
    } else if (state == AppLifecycleState.paused) {
      debugPrint('📱 App moved to background');
    }
  }

  /// Initialize app and session manager
  Future<void> _initializeApp() async {
    debugPrint('🚀 Initializing app and session manager...');
    bool sessionLoaded = false;
    try {
      // Add a timeout to session initialization to prevent infinite loading
      await SessionManager.instance.initialize().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('⏰ SessionManager initialization timed out!');
          throw Exception('SessionManager initialization timed out');
        },
      );
      sessionLoaded = true;
    } catch (error) {
      debugPrint('❌ Error initializing session manager: $error');
      // Continue with default values instead of failing
      sessionLoaded = false;
    }

    // Get login status with fallback
    try {
      _isLoggedIn = SessionManager.instance.isLogin;
    } catch (error) {
      debugPrint('❌ Error getting login status: $error');
      _isLoggedIn = false; // Default to logged out
    }

    debugPrint('🔍 Session loaded: $sessionLoaded');
    debugPrint('🔑 isLogin: $_isLoggedIn');
    debugPrint('👤 userData: ${SessionManager.instance.userData}');

    try {
      await FirebaseMessagingService.instance.initialize().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint('⏰ Firebase messaging initialization timed out!');
          throw Exception('Firebase messaging initialization timed out');
        },
      );
      debugPrint('✅ Firebase messaging service initialized in AuthWrapper');
    } catch (messagingError) {
      debugPrint(
          '⚠️ Firebase messaging initialization failed: $messagingError');
      // Continue without Firebase messaging rather than failing
    }

    // Always update the state to stop loading
    setState(() {
      _isLoading = false;
    });
    debugPrint('✅ App initialization completed, loading state set to false');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
              SizedBox(height: 16),
              Text(
                'AI Gyan Connect Loading...',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (_isLoggedIn) {
      debugPrint('📱 Navigating to Landing Screen');
      return LandingScreen();
    } else {
      debugPrint('📱 Navigating to Login Screen');
      return LoginScreen();
    }
  }
}
