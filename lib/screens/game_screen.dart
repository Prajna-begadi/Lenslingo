import 'package:flutter/material.dart';
import 'listen_guess_game.dart';
import 'word_match_game.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);

    return Scaffold(
      backgroundColor: t.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: const [
            Icon(Icons.sports_esports, size: 26),
            SizedBox(width: 10),
            Text("Games"),
          ],
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _gameButton(
              context,
              title: "Word Match Game",
              icon: Icons.translate,
              // Soft Purple Rush Gradient
              gradient: LinearGradient(
                colors: [
                  t.colorScheme.primary.withOpacity(0.6),
                  t.colorScheme.secondary.withOpacity(0.6),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WordMatchGame()),
                );
              },
            ),

            const SizedBox(height: 20),

            _gameButton(
              context,
              title: "Listen & Guess",
              icon: Icons.headphones,
              gradient: LinearGradient(
                colors: [
                  t.colorScheme.secondary.withOpacity(0.6),
                  t.colorScheme.primary.withOpacity(0.6),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ListenGuessGame()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _gameButton(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Gradient gradient,
        required VoidCallback onTap,
      }) {
    final t = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: t.colorScheme.primary.withOpacity(0.25),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 26),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
