import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenAIService {
  final String apiKey;

  OpenAIService(this.apiKey);

  Future<String> translate(String text, String toLang) async {
    final uri = Uri.parse("https://api.openai.com/v1/chat/completions");

    final body = jsonEncode({
      "model": "gpt-4o-mini",
      "messages": [
        {
          "role": "user",
          "content": "Translate this to $toLang:\n$text"
        }
      ],
      "temperature": 0
    });

    final res = await http.post(
      uri,
      headers: {
        "Authorization": "Bearer $apiKey",
        "Content-Type": "application/json"
      },
      body: body,
    );

    final decoded = jsonDecode(res.body);
    return decoded["choices"][0]["message"]["content"].trim();
  }
}
