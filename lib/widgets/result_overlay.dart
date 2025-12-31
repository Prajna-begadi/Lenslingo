// lib/widgets/result_overlay.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class ResultOverlay extends StatelessWidget {
  final String translated;
  final VoidCallback onClose;
  final VoidCallback onSpeak;

  const ResultOverlay({
    super.key,
    required this.translated,
    required this.onClose,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(translated,
                style: const TextStyle(fontSize: 18, color: Colors.white)),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                    icon: const Icon(Icons.volume_up, color: Colors.white),
                    onPressed: onSpeak),
                IconButton(
                    icon: const Icon(Icons.copy, color: Colors.white),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: translated));
                    }),
                IconButton(
                    icon: const Icon(Icons.share, color: Colors.white),
                    onPressed: () => Share.share(translated)),
                IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: onClose),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
