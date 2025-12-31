import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/theme_controller.dart';
import '../../storage/local_storage.dart';
import 'translation_history_screen.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();

    // Ask username only on first open
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final name = await LocalStorage.getUsername();
      if (name == null || name.trim().isEmpty) {
        _askUsername();
      }
    });
  }

  void _askUsername() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Enter your name"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "Your name",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await LocalStorage.saveUsername(controller.text.trim());
                setState(() {});
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            CircleAvatar(
              radius: 50,
              backgroundColor: t.colorScheme.primary.withOpacity(0.25),
              child: Icon(
                Icons.person,
                size: 60,
                color: t.colorScheme.primary,
              ),
            ),

            const SizedBox(height: 20),

            // Username (DYNAMIC, STORED LOCALLY)
            FutureBuilder<String?>(
              future: LocalStorage.getUsername(),
              builder: (context, snapshot) {
                final name = snapshot.data ?? "User";
                return Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            Divider(
              color: Colors.white.withOpacity(0.2),
              thickness: 1,
            ),

            const SizedBox(height: 10),

            // THEME TOGGLER (UNCHANGED UI)
            Container(
              decoration: BoxDecoration(
                color: t.colorScheme.surface.withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: Icon(
                  theme.isDark ? Icons.dark_mode : Icons.light_mode,
                  color: t.colorScheme.primary,
                ),
                title: const Text(
                  "App Theme",
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  theme.isDark ? "Dark Mode" : "Light Mode",
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                trailing: Switch(
                  value: theme.isDark,
                  activeColor: t.colorScheme.primary,
                  onChanged: (_) => theme.toggleTheme(),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Divider(
              color: Colors.white.withOpacity(0.2),
              thickness: 1,
            ),

            const SizedBox(height: 10),

            // PRIVACY TOGGLE (SAVE HISTORY)
            Container(
              decoration: BoxDecoration(
                color: t.colorScheme.surface.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: FutureBuilder<bool>(
                future: LocalStorage.getSaveHistory(),
                builder: (context, snapshot) {
                  final enabled = snapshot.data ?? true;
                  return ListTile(
                    leading:
                    Icon(Icons.lock, color: t.colorScheme.secondary),
                    title: const Text(
                      "Privacy Settings",
                      style: TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      enabled
                          ? "Saving translation history"
                          : "History saving disabled",
                      style: const TextStyle(
                          fontSize: 12, color: Colors.white70),
                    ),
                    trailing: Switch(
                      value: enabled,
                      activeColor: t.colorScheme.primary,
                      onChanged: (val) async {
                        await LocalStorage.setSaveHistory(val);
                        setState(() {});
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            // TRANSLATION HISTORY
            Container(
              decoration: BoxDecoration(
                color: t.colorScheme.surface.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: Icon(Icons.history,
                    color: Colors.amberAccent.shade200),
                title: const Text(
                  "Translation History",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const TranslationHistoryScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
