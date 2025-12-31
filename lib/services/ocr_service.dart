import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  static Future<String> extractText(File file) async {
    final textRecognizer = TextRecognizer();
    final input = InputImage.fromFile(file);

    final result = await textRecognizer.processImage(input);
    await textRecognizer.close();

    return result.text.trim();
  }
}
