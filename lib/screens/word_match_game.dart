// ------------------------------------------------------------
// WORD MATCH GAME — Soft Purple Rush (S2 Theme)
// ------------------------------------------------------------

import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class WordMatchGame extends StatefulWidget {
  const WordMatchGame({super.key});

  @override
  State<WordMatchGame> createState() => _WordMatchGameState();
}

class _WordMatchGameState extends State<WordMatchGame>
    with TickerProviderStateMixin {
  final int totalRounds = 10;
  final int optionsCount = 4;

  final List<String> englishBank = [
    "Apple","Milk","Book","Cat","Water","House","Car","Sun","Moon","Tree","Door",
    "Chair","Table","Bread","Rice","Bird","Dog","Flower","Pen","Phone","School",
    "Hospital","Market","City","Friend","Teacher","Computer","Window","Road",
    "River","Mountain","Clock","Bag","Shoe","Clothes","Bed","Lamp","Bottle","Key",
    "Egg","Knife","Plate","Fork","Hat","Kitchen","Garden","Smile","Music","Train",
    "Airport","Family","Rain","Cloud","Star","Light","Fire","Snow","Island","Beach",
    "Forest","Doctor","Chef","Student","Bridge"
  ];

  final Map<String, String> languages = {
    'English': 'en',
    'Hindi': 'hi',
    'Kannada': 'kn',
    'Tamil': 'ta',
    'Telugu': 'te',
    'Malayalam': 'ml',
    'Bengali': 'bn',
    'Gujarati': 'gu',
    'Marathi': 'mr',
    'Nepali': 'ne',
    'Chinese': 'zh-cn',
    'Japanese': 'ja',
    'Spanish': 'es',
    'German': 'de',
  };

  String selectedLanguageDisplay = 'Hindi';
  String selectedLanguageCode = 'hi';

  bool isLoadingRound = false;
  int currentRound = 0;
  int score = 0;

  String currentEnglish = "";
  List<String> currentOptions = [];
  String correctTranslation = "";

  late AnimationController glowCtrl;
  late Animation<double> glowAnim;
  bool showGlow = false;

  // 🔹 NEW: shake animation (wrong answer)
  late AnimationController shakeCtrl;
  late Animation<double> shakeAnim;

  // 🔹 NEW: confetti (right answer)
  late ConfettiController confettiCtrl;

  final AudioPlayer _ap = AudioPlayer();
  bool soundEnabled = true;

  late SharedPreferences _prefs;
  bool prefsLoaded = false;

  List<LeaderboardEntry> leaderboard = [];
  final Random rng = Random();

  @override
  void initState() {
    super.initState();

    glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    glowAnim = Tween<double>(begin: 0.0, end: 20.0).animate(
      CurvedAnimation(parent: glowCtrl, curve: Curves.easeOut),
    );

    shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -12), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -12, end: 12), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 12, end: -8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: 0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: shakeCtrl,
      curve: Curves.easeOut,
    ));

    confettiCtrl = ConfettiController(
      duration: const Duration(milliseconds: 700),
    );

    _initPrefs();
  }

  @override
  void dispose() {
    glowCtrl.dispose();
    shakeCtrl.dispose();
    confettiCtrl.dispose();
    _ap.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // PREFS LOADING
  // ------------------------------------------------------------
  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();

    final stored = _prefs.getStringList("leaderboard");
    if (stored != null) {
      leaderboard = stored
          .map((e) => LeaderboardEntry.fromMap(json.decode(e)))
          .toList();
    }

    prefsLoaded = true;
    setState(() {});
  }

  Future<void> _saveLeaderboard() async {
    await _prefs.setStringList(
      "leaderboard",
      leaderboard.map((e) => json.encode(e.toMap())).toList(),
    );
  }

  // ------------------------------------------------------------
  // TRANSLATION
  // ------------------------------------------------------------
  Future<String?> translateText(String text, String lang) async {
    try {
      final url = Uri.parse(
        "https://translate.googleapis.com/translate_a/single"
            "?client=gtx&sl=auto&tl=$lang&dt=t&q=${Uri.encodeComponent(text)}",
      );

      final res = await http.get(url);
      if (res.statusCode != 200) return null;

      final data = json.decode(res.body) as List;
      final buffer = StringBuffer();

      for (final seg in data[0]) {
        buffer.write(seg[0]);
      }

      return buffer.toString();
    } catch (_) {
      return null;
    }
  }

  // ------------------------------------------------------------
  // GAME FLOW
  // ------------------------------------------------------------
  void resetGame() {
    setState(() {
      currentRound = 0;
      score = 0;
      currentOptions.clear();
    });
  }

  Future<void> startNextRound() async {
    if (currentRound >= totalRounds) {
      _onFinish();
      return;
    }

    setState(() => isLoadingRound = true);

    currentEnglish = englishBank[rng.nextInt(englishBank.length)];
    final correct =
    await translateText(currentEnglish, selectedLanguageCode);

    if (correct == null) {
      setState(() => isLoadingRound = false);
      return;
    }

    correctTranslation = correct.trim();

    final Set<String> distractors = {};
    final pool = List<String>.from(englishBank)..remove(currentEnglish);
    pool.shuffle();

    int idx = 0;
    while (distractors.length < optionsCount - 1 && idx < pool.length) {
      final t = await translateText(pool[idx++], selectedLanguageCode);
      if (t != null && t.trim() != correctTranslation) {
        distractors.add(t.trim());
      }
    }

    final options = [correctTranslation, ...distractors.toList()];
    options.shuffle();

    setState(() {
      currentOptions = options;
      currentRound++;
      isLoadingRound = false;
    });
  }

  void chooseOption(String selected) async {
    if (selected == correctTranslation) {
      score++;
      if (soundEnabled) _ap.play(AssetSource('sounds/correct.mp3'));
      _triggerGlow();
      confettiCtrl.play(); // 🎉 RIGHT
    } else {
      if (soundEnabled) _ap.play(AssetSource('sounds/wrong.mp3'));
      shakeCtrl.forward(from: 0); // ❌ WRONG
    }

    await Future.delayed(const Duration(milliseconds: 350));
    startNextRound();
  }

  void _triggerGlow() {
    setState(() => showGlow = true);
    glowCtrl.forward(from: 0).then((_) {
      Future.delayed(const Duration(milliseconds: 250), () {
        setState(() => showGlow = false);
      });
    });
  }

  // ------------------------------------------------------------
  // FINISH SCREEN
  // ------------------------------------------------------------
  void _onFinish() {
    leaderboard.add(
      LeaderboardEntry(
        score: score,
        date: DateTime.now().toIso8601String(),
        language: selectedLanguageDisplay,
      ),
    );

    leaderboard.sort((a, b) => b.score.compareTo(a.score));

    if (leaderboard.length > 10) {
      leaderboard = leaderboard.sublist(0, 10);
    }

    _saveLeaderboard();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor:
        Theme.of(context).colorScheme.surface.withOpacity(0.9),
        title: const Text("Game Over",
            style: TextStyle(color: Colors.white)),
        content: Text(
          "Your score: $score / $totalRounds",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK",
                style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              resetGame();
              startNextRound();
            },
            child: const Text("Play Again",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);

    return Scaffold(
      backgroundColor: t.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Word Match Game"),
        backgroundColor: Colors.transparent,
      ),
      body: prefsLoaded ? _buildBody(t) : _buildLoading(),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(color: Colors.white),
    );
  }

  Widget _buildBody(ThemeData t) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        AnimatedBuilder(
          animation: shakeAnim,
          builder: (_, child) => Transform.translate(
            offset: Offset(shakeAnim.value, 0),
            child: child,
          ),
          child: _originalContent(t),
        ),

        ConfettiWidget(
          confettiController: confettiCtrl,
          blastDirectionality: BlastDirectionality.explosive,
          numberOfParticles: 30,
          gravity: 0.3,
          colors: const [
            Colors.purple,
            Colors.pink,
            Colors.orange,
            Colors.yellow,
            Colors.white,
          ],
        ),
      ],
    );
  }

  // 🔹 ORIGINAL CONTENT (UNCHANGED)
  Widget _originalContent(ThemeData t) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [

          // EVERYTHING BELOW IS EXACTLY YOUR ORIGINAL UI
          // (language dropdown, start, speaker, progress, card)

          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedLanguageDisplay,
                  dropdownColor: t.colorScheme.surface,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: t.colorScheme.surface.withOpacity(0.4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: languages.keys
                      .map((lang) => DropdownMenuItem(
                    value: lang,
                    child: Text(lang,
                        style: const TextStyle(color: Colors.white)),
                  ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        selectedLanguageDisplay = v;
                        selectedLanguageCode = languages[v]!;
                      });
                    }
                  },
                ),
              ),

              const SizedBox(width: 10),

              ElevatedButton(
                onPressed: () {
                  resetGame();
                  startNextRound();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: t.colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                ),
                child: const Text("Start"),
              ),

              const SizedBox(width: 10),

              GestureDetector(
                onTap: () {
                  setState(() => soundEnabled = !soundEnabled);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: soundEnabled ? Colors.green : Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    soundEnabled ? Icons.volume_up : Icons.volume_off,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            "Round $currentRound / $totalRounds",
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),

          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: currentRound / totalRounds,
            color: t.colorScheme.primary,
            backgroundColor: Colors.white12,
            minHeight: 8,
          ),

          const SizedBox(height: 20),

          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.colorScheme.surface.withOpacity(0.45),
              borderRadius: BorderRadius.circular(16),
              boxShadow: showGlow
                  ? [
                BoxShadow(
                  color: t.colorScheme.primary,
                  blurRadius: glowAnim.value,
                  spreadRadius: glowAnim.value / 2,
                )
              ]
                  : [],
            ),
            child: isLoadingRound
                ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
                : currentOptions.isEmpty
                ? const Text(
              "Press Start to begin",
              style: TextStyle(color: Colors.white70),
            )
                : Column(
              children: [
                Text(
                  "Translate to $selectedLanguageDisplay",
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Text(
                  currentEnglish,
                  style: const TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                ...currentOptions.map((opt) => _optionButton(opt)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _optionButton(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ElevatedButton(
        onPressed: () => chooseOption(text),
        style: ElevatedButton.styleFrom(
          backgroundColor:
          Theme.of(context).colorScheme.surface.withOpacity(0.6),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.35)),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// MODEL
// ------------------------------------------------------------
class LeaderboardEntry {
  final int score;
  final String date;
  final String language;

  LeaderboardEntry({
    required this.score,
    required this.date,
    required this.language,
  });

  Map<String, dynamic> toMap() => {
    "score": score,
    "date": date,
    "language": language,
  };

  static LeaderboardEntry fromMap(Map m) {
    return LeaderboardEntry(
      score: m["score"] ?? 0,
      date: m["date"] ?? "",
      language: m["language"] ?? "",
    );
  }
}
