import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSelectionScreen extends StatefulWidget {
  const AppSelectionScreen({super.key});

  @override
  State<AppSelectionScreen> createState() => _AppSelectionScreenState();
}

class _AppSelectionScreenState extends State<AppSelectionScreen> {
  List<AppInfo> installedApps = [];
  List<String> blockedPackages = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    await loadApps();
    await loadBlockedApps();
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> loadApps() async {
    try {
      final apps = await InstalledApps.getInstalledApps(
        excludeSystemApps: false,
        excludeNonLaunchableApps: false,
        withIcon: true,
      );

      apps.sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));

      if (mounted) setState(() => installedApps = apps);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading apps: $e')),
      );
    }
  }

  Future<void> loadBlockedApps() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString("flutter.blocked_apps") ?? "[]";

    final List list = jsonDecode(stored);

    if (mounted) {
      setState(() => blockedPackages = List<String>.from(list));
    }
  }

  Future<void> toggleBlockedApp(String packageName, bool block) async {
    setState(() {
      block
          ? blockedPackages.add(packageName)
          : blockedPackages.remove(packageName);
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("flutter.blocked_apps", jsonEncode(blockedPackages));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(block
            ? 'Blocked ${packageName.split('.').last}'
            : 'Unblocked app'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Apps to Block'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadData,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : installedApps.isEmpty
              ? const Center(child: Text('No apps found'))
              : ListView.builder(
                  itemCount: installedApps.length,
                  itemBuilder: (context, index) {
                    final app = installedApps[index];
                    final pkg = app.packageName!;
                    final isBlocked = blockedPackages.contains(pkg);

                    return Card(
                      margin:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: (app.icon != null && app.icon!.isNotEmpty)
                            ? Image.memory(app.icon!, width: 48, height: 48)
                            : const Icon(Icons.apps, size: 48),
                        title: Text(app.name ?? 'Unknown App'),
                        subtitle: Text(pkg, style: const TextStyle(fontSize: 12)),
                        trailing: Checkbox(
                          value: isBlocked,
                          onChanged: (value) async {
                            if (value == true) {
                              final ok = await _showConfirmDialog(app.name!);
                              if (!ok) return;
                            }
                            toggleBlockedApp(pkg, value ?? false);
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Future<bool> _showConfirmDialog(String appName) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Block App'),
            content: Text('Block $appName?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Block'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
