// listen_guess_game.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class ListenGuessGame extends StatefulWidget {
  const ListenGuessGame({super.key});

  @override
  State<ListenGuessGame> createState() => _ListenGuessGameState();
}

class _ListenGuessGameState extends State<ListenGuessGame> {
  final FlutterTts tts = FlutterTts();
  final Random _rng = Random();

  int score = 0;
  int round = 1;
  late Map<String, dynamic> current;

  final List<Map<String, dynamic>> _bank = [
    {"word":"こんにちは","languageCode":"ja-JP","options":["Japanese","Chinese","Korean","French"],"answer":"Japanese"},
    {"word":"안녕하세요","languageCode":"ko-KR","options":["Korean","Japanese","Thai","Chinese"],"answer":"Korean"},
    {"word":"你好","languageCode":"zh-CN","options":["Chinese","Japanese","Korean","Vietnamese"],"answer":"Chinese"},
    {"word":"नमस्ते","languageCode":"hi-IN","options":["Hindi","Kannada","Tamil","Arabic"],"answer":"Hindi"},
    {"word":"ನಮಸ್ಕಾರ","languageCode":"kn-IN","options":["Kannada","Hindi","Tamil","Telugu"],"answer":"Kannada"},
    {"word":"வணக்கம்","languageCode":"ta-IN","options":["Tamil","Telugu","Malayalam","Hindi"],"answer":"Tamil"},
    {"word":"నమస్తే","languageCode":"te-IN","options":["Telugu","Tamil","Kannada","Malayalam"],"answer":"Telugu"},
    {"word":"Hola","languageCode":"es-ES","options":["Spanish","French","German","English"],"answer":"Spanish"},
    {"word":"Bonjour","languageCode":"fr-FR","options":["French","Spanish","Italian","English"],"answer":"French"},
    {"word":"Hallo","languageCode":"de-DE","options":["German","Dutch","English","Swedish"],"answer":"German"},
    {"word":"مرحبا","languageCode":"ar-SA","options":["Arabic","Persian","Urdu","Hindi"],"answer":"Arabic"},
    {"word":"Здравствуйте","languageCode":"ru-RU","options":["Russian","Polish","Ukrainian","German"],"answer":"Russian"},
    {"word":"Ciao","languageCode":"it-IT","options":["Italian","French","Spanish","Portuguese"],"answer":"Italian"},
  ];

  @override
  void initState() {
    super.initState();
    _loadRound(initial: true);
  }

  Future<void> _loadRound({bool initial = false}) async {
    current = _bank[_rng.nextInt(_bank.length)];

    try {
      await tts.setLanguage(current["languageCode"]);
      await tts.setSpeechRate(0.5);
    } catch (_) {}

    if (!initial) setState(() {});
  }

  Future<void> _speak() async {
    try {
      await tts.speak(current["word"]);
    } catch (_) {}
  }

  void _select(String option) {
    final correct = option == current["answer"];
    if (correct) score++;

    if (round >= 10) {
      _showGameOver();
      return;
    }

    setState(() {
      round++;
    });

    Future.delayed(const Duration(milliseconds: 350), () async {
      await _loadRound();
      setState(() {});
    });
  }

  void _showGameOver() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text("Game Over", style: TextStyle(color: Colors.white)),
        content: Text(
          "Score: $score / 10",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                score = 0;
                round = 1;
              });
              _loadRound();
            },
            child: const Text("Play Again"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);

    return Scaffold(
      backgroundColor: t.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Listen & Guess"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            children: [

              // Round + score + play button
              Row(
                children: [
                  _statCard(context, "Round", "$round / 10"),
                  const SizedBox(width: 12),
                  _statCard(context, "Score", "$score"),
                  const Spacer(),

                  ElevatedButton.icon(
                    icon: const Icon(Icons.play_arrow, size: 20),
                    label: const Text("Play"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                    ),
                    onPressed: _speak,
                  ),
                ],
              ),

              const SizedBox(height: 26),

              // Word card
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: t.colorScheme.surface.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: t.colorScheme.primary.withOpacity(0.18),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Listen and choose the language",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        current["word"],
                        style: TextStyle(
                          fontSize: 28,
                          color: t.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.volume_up),
                        label: const Text("Play word"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: t.colorScheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: _speak,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Options buttons
              Column(
                children: (current["options"] as List).map<Widget>((opt) {
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ElevatedButton(
                      onPressed: () => _select(opt),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        t.colorScheme.surface.withOpacity(0.6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: t.colorScheme.primary.withOpacity(0.35),
                        ),
                      ),
                      child: Text(opt, style: const TextStyle(fontSize: 16)),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(BuildContext context, String label, String value) {
    final t = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: t.colorScheme.surface.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.colorScheme.primary.withOpacity(0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
