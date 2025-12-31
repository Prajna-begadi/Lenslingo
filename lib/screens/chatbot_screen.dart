import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController controller = TextEditingController();

  final FlutterTts tts = FlutterTts();
  final stt.SpeechToText speech = stt.SpeechToText();

  bool isTyping = false;
  bool isListening = false;

  List<Map<String, dynamic>> messages = [];

  // -------------------------------------------
  // SIMPLE FREE AI ENGINE — Google Translate
  // -------------------------------------------
  Future<String> translate(String text, String target) async {
    try {
      final uri = Uri.parse(
          "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=$target&dt=t&q=${Uri.encodeComponent(text)}");

      final res = await http.get(uri);
      final data = json.decode(res.body);

      return data[0][0][0];
    } catch (e) {
      return "Sorry, I couldn't process that.";
    }
  }

  Future<String> detectIntentAndTranslate(String input) async {
    final lower = input.toLowerCase();
    String target = "en";

    if (lower.contains("meaning of")) {
      final after = lower.split("meaning of").last.trim();
      final regex = RegExp(r' in | to ', caseSensitive: false);
      final parts = after.split(regex);

      if (parts.length >= 2) {
        String word = parts[0];
        String lang = parts[1];

        Map<String, String> map = {
          "kannada": "kn",
          "hindi": "hi",
          "tamil": "ta",
          "telugu": "te",
          "spanish": "es",
          "french": "fr",
          "german": "de",
          "japanese": "ja",
          "korean": "ko",
          "arabic": "ar",
          "italian": "it"
        };

        if (map.containsKey(lang.trim())) target = map[lang.trim()]!;
        return await translate(word, target);
      }
    }

    if (lower.contains(" in ")) {
      final regex = RegExp(r' in ', caseSensitive: false);
      final parts = lower.split(regex);

      if (parts.length == 2) {
        String phrase = parts[0];
        String lang = parts[1];

        Map<String, String> map = {
          "kannada": "kn",
          "hindi": "hi",
          "tamil": "ta",
          "telugu": "te",
          "spanish": "es",
          "french": "fr",
          "german": "de",
          "japanese": "ja",
          "korean": "ko"
        };

        if (map.containsKey(lang.trim())) target = map[lang.trim()]!;
        return await translate(phrase, target);
      }
    }

    return await translate(input, "en");
  }

  // ---------------------------------------------
  // Speak output
  // ---------------------------------------------
  Future<void> speak(String text) async {
    await tts.setLanguage("en-IN");
    await tts.setSpeechRate(0.45);
    await tts.speak(text);
  }

  // ---------------------------------------------
  // Send message
  // ---------------------------------------------
  Future<void> sendMessage() async {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({"from": "user", "text": text});
      isTyping = true;
    });

    controller.clear();

    await Future.delayed(const Duration(milliseconds: 400));

    final reply = await detectIntentAndTranslate(text);

    setState(() {
      messages.add({"from": "bot", "text": reply});
      isTyping = false;
    });

    speak(reply);
  }

  // ---------------------------------------------
  // Speech to Text
  // ---------------------------------------------
  Future<void> startListening() async {
    bool available = await speech.initialize();
    if (!available) return;

    setState(() => isListening = true);

    speech.listen(
      localeId: "en_IN",
      onResult: (result) {
        controller.text = result.recognizedWords;
      },
    );
  }

  void stopListening() {
    speech.stop();
    setState(() => isListening = false);
  }

  // ---------------------------------------------
  // ⭐ NEW UI WIDGETS (Soft Purple Rush styling)
  // ---------------------------------------------

  // Glow Mic Button
  Widget micButton() {
    final t = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: isListening
            ? [
          BoxShadow(
            color: t.colorScheme.primary.withOpacity(0.55),
            blurRadius: 20,
            spreadRadius: 5,
          )
        ]
            : [],
      ),
      child: GestureDetector(
        onTap: () {
          if (isListening) stopListening();
          else startListening();
        },
        child: CircleAvatar(
          radius: 30,
          backgroundColor: t.colorScheme.primary.withOpacity(0.75),
          child: Icon(
            isListening ? Icons.mic : Icons.mic_none,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }

  // Sound wave animation
  Widget soundWave() {
    final t = Theme.of(context);

    return AnimatedOpacity(
      opacity: isListening ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (i) {
          return AnimatedContainer(
            duration: Duration(milliseconds: 300 + (i * 180)),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 6,
            height: isListening ? 15 + (i * 8) : 8,
            decoration: BoxDecoration(
              color: t.colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
          );
        }),
      ),
    );
  }

  // Pulse ring
  Widget pulseRing() {
    final t = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: isListening ? 90 : 60,
      height: isListening ? 90 : 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: t.colorScheme.primary.withOpacity(0.4),
          width: 3,
        ),
      ),
    );
  }

  // ---------------------------------------------
  // Chat bubble
  // ---------------------------------------------
  Widget buildBubble(String text, bool isUser) {
    final t = Theme.of(context);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 260),
        decoration: BoxDecoration(
          color: isUser
              ? t.colorScheme.primary.withOpacity(0.85)
              : t.colorScheme.surface.withOpacity(0.35),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? Colors.white : Colors.white.withOpacity(0.9),
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  // Typing indicator
  Widget typingIndicator() {
    return Row(
      children: [
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white12,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: const [
              Text("Typing...", style: TextStyle(color: Colors.white70)),
              SizedBox(width: 6),
              SizedBox(
                width: 20,
                child: LinearProgressIndicator(
                  color: Colors.white70,
                  backgroundColor: Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------
  // UI
  // ---------------------------------------------
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Multilingual Chatbot"),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (var msg in messages)
                  buildBubble(msg["text"], msg["from"] == "user"),

                if (isTyping) typingIndicator(),
              ],
            ),
          ),

          // ---------------- INPUT BAR ----------------
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: t.colorScheme.surface.withOpacity(0.35),
            child: Row(
              children: [
                // MIC SECTION
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (isListening) pulseRing(),
                    Column(
                      children: [
                        micButton(),
                        const SizedBox(height: 4),
                        soundWave(),
                      ],
                    ),
                  ],
                ),

                const SizedBox(width: 12),

                // TEXT INPUT
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: "Ask anything in any language...",
                      hintStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: t.colorScheme.surface.withOpacity(0.20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),

                const SizedBox(width: 12),

                // SEND BUTTON
                GestureDetector(
                  onTap: sendMessage,
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: t.colorScheme.primary.withOpacity(0.85),
                    child: const Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
