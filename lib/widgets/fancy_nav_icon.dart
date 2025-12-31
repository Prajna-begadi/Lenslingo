import 'package:flutter/material.dart';

class FancyNavIcon extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final Color glowColor;

  const FancyNavIcon({
    super.key,
    required this.icon,
    required this.isActive,
    required this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: EdgeInsets.all(isActive ? 6 : 2),
      child: Icon(
        icon,
        size: isActive ? 34 : 26,
        color: isActive ? glowColor : Colors.white70,
        shadows: isActive
            ? [
          Shadow(color: glowColor, blurRadius: 25),
          Shadow(color: glowColor.withOpacity(0.5), blurRadius: 40),
        ]
            : [],
      ),
    );
  }
}
