import 'package:flutter/material.dart';

class NavigationUtil {
  static void clearStackAndPush(BuildContext context, Widget screen) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => screen),
      (route) => false,
    );
  }
}
