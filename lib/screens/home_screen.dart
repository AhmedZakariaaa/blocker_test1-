import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../services/usage_service.dart';
import 'overlay_block_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final UsageService _usage = UsageService();

  /// 🔥 You MUST place the function here inside the class
  Future<void> saveBlockedApps() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
      "flutter.blocked_apps",
      jsonEncode([
        "com.instagram.android",
        "com.zhiliaoapp.musically",
      ]),
    );
    print("🔥 Blocked apps saved.");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Focus MVP - Home')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('MVP Home — Tracked apps: TikTok, Instagram'),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const OverlayBlockScreen(
                      packageName: 'test.package',
                    ),
                  ),
                );
              },
              child: const Text('Show Block Screen (manual)'),
            ),

            const SizedBox(height: 20),

            /// 🔥 Button calling the function
            ElevatedButton(
              onPressed: () async {
                await saveBlockedApps();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Blocked apps saved!")),
                );
              },
              child: const Text('Save Blocked Apps'),
            ),
          ],
        ),
      ),
    );
  }
}
