import 'dart:ui';
import 'package:flutter/material.dart';

class GlassNavBar extends StatelessWidget {
  final int index;
  final Function(int) onTap;

  const GlassNavBar({super.key, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: 78,
          decoration: BoxDecoration(
            color: (isDark ? Colors.white12 : Colors.black12).withOpacity(0.12),
            border: Border(
              top: BorderSide(
                color: isDark ? Colors.white24 : Colors.black26,
                width: 1,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              navItem(Icons.home_rounded, "Home", 0, theme),
              navItem(Icons.smart_toy_rounded, "Chatbot", 1, theme),
              navItem(Icons.sports_esports_rounded, "Games", 2, theme),
              navItem(Icons.person_rounded, "Profile", 3, theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String label, int i, ThemeData theme) {
    final isActive = index == i;
    final activeColor = theme.colorScheme.primary;

    return GestureDetector(
      onTap: () => onTap(i),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: isActive ? 30 : 25,
            color: isActive ? activeColor : theme.unselectedWidgetColor,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: isActive ? 13 : 11,
              color: isActive ? activeColor : theme.unselectedWidgetColor,
            ),
          ),
        ],
      ),
    );
  }
}
