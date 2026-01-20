import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  AnalyticsRouteObserver getRouteObserver() =>
      AnalyticsRouteObserver(analytics: _analytics);

  Future<void> logScreenView(String? screenName) async {
    if (screenName != null) {
      debugPrint('Logging screen view: $screenName');
      await _analytics.logScreenView(screenName: screenName);
    }
  }

  Future<void> logEvent(String name, Map<String, Object> parameters) async {
    debugPrint('Logging event: $name with parameters: $parameters');
    await _analytics.logEvent(name: name, parameters: parameters);
  }

  Future<void> logClick(String buttonName) async {
    debugPrint('Logging click: $buttonName');
    await logEvent('button_click', {'button_name': buttonName});
  }
}

class AnalyticsRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  final FirebaseAnalytics analytics;

  AnalyticsRouteObserver({required this.analytics});

  void _sendScreenView(PageRoute<dynamic> route) {
    final String? screenName = route.settings.name;
    if (screenName != null) {
      analytics.logScreenView(screenName: screenName);
      debugPrint('MANUAL - Logging screen view: $screenName');
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) {
      _sendScreenView(route);
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute is PageRoute) {
      _sendScreenView(newRoute);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute is PageRoute && route is PageRoute) {
      _sendScreenView(previousRoute);
    }
  }
}
