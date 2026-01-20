import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:student/constants/theme.dart';
import 'package:student/services/Session/session_manager.dart';

class ThemeProvider with ChangeNotifier {
  static final ThemeProvider _instance = ThemeProvider._internal();
  static ThemeProvider get instance => _instance;
  ThemeProvider._internal();

  String _themeMode = 'auto'; // Default theme
  String get themeMode => _themeMode;

  ThemeMode get materialThemeMode {
    switch (_themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'auto':
      default:
        return ThemeMode.system;
    }
  }

  Brightness get actualBrightness {
    if (_themeMode == 'auto') {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness;
    } else {
      return _themeMode == 'light' ? Brightness.light : Brightness.dark;
    }
  }

  Future<void> initialize() async {
    _themeMode = await SessionManager.instance.getThemeMode();
    AppColors.updateColors(actualBrightness);
    _updateStatusBar();
    WidgetsBinding.instance.platformDispatcher.onPlatformBrightnessChanged =
        () {
      if (_themeMode == 'auto') {
        AppColors.updateColors(actualBrightness);
        _updateStatusBar();
        notifyListeners();
      }
    };
    notifyListeners();
  }

  void setThemeMode(String mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    SessionManager.instance.setThemeMode(mode);
    AppColors.updateColors(actualBrightness);
    _updateStatusBar();
    notifyListeners();
  }

  void _updateStatusBar() {
    final isDark = actualBrightness == Brightness.dark;
    // Enable edge-to-edge; keep icons readable based on brightness.
    // Use edgeToEdge mode (Flutter 3.13+) if available; fallback to immersive with overlays showing.
    try {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } catch (_) {
      // Fallback for older Flutter versions
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
          overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom]);
    }
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
    ));
  }
}
