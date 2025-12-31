import 'package:translator/translator.dart';

class TranslateService {
  static final GoogleTranslator _translator = GoogleTranslator();

  static Future<String> translateText(String text, String targetLang) async {
    if (text.trim().isEmpty) return "";
    final res = await _translator.translate(text, to: targetLang);
    return res.text.trim();
  }
}
