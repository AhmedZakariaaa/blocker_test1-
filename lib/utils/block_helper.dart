import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> saveBlockedApps() async {
  final prefs = await SharedPreferences.getInstance();
  prefs.setString(
    "flutter.blocked_apps",
    jsonEncode([
      "com.instagram.android",
      "com.zhiliaoapp.musically",
      "org.telegram.messanger"
    ]),
  );
  print("🔥 Blocked apps saved.");
}
