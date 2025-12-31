import 'package:flutter/material.dart';
import '../widgets/glass_nav_bar.dart';


// Screens
import 'home_screen.dart';
import 'chatbot_screen.dart';
import 'word_match_game.dart';
import 'listen_guess_game.dart';
import 'profile_screen.dart'; // ✅ Your correct ProfileScreen

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int index = 0;

  // PAGES FOR NAVIGATION
  late final List<Widget> pages = [
    const HomeScreen(),        // 0
    const ChatbotScreen(),     // 1
    const GamesMenuScreen(),   // 2
    const ProfileScreen(),     // 3 ← now linked to real profile
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[index],

      bottomNavigationBar: GlassNavBar(
        index: index,
        onTap: (i) => setState(() => index = i),
      ),
    );
  }
}

// ------------------------------------------------------
// GAMES MENU SCREEN
// ------------------------------------------------------
class GamesMenuScreen extends StatelessWidget {
  const GamesMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("🎮 Games"),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Word Match Game
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WordMatchGame(),
                    ),
                  );
                },
                child: const Text("🔤 Word Match Game"),
              ),
            ),

            const SizedBox(height: 20),

            // Listen & Guess Game
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ListenGuessGame(),
                    ),
                  );
                },
                child: const Text("🎧 Listen & Guess Game"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
