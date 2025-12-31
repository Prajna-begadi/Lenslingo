// ------------------------------------------------------------
// CAMERA SCREEN — SOFT PURPLE RUSH (UI ONLY) — NO FLOW CHANGED
// ------------------------------------------------------------

import 'dart:io';
import 'dart:ui';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';
import 'package:translator/translator.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../storage/local_storage.dart'; // ✅ ADDED

class CameraScreen extends StatefulWidget {
  final String targetLang;

  const CameraScreen({super.key, required this.targetLang});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with SingleTickerProviderStateMixin {
  CameraController? _controller;
  late Future<void> _initializeControllerFuture;

  Uint8List? _capturedBytes;
  bool _isCropping = false;
  bool _isProcessing = false;
  String _translated = "";

  bool isMuted = false;
  bool isSpeaking = false;
  double volume = 1.0;

  final CropController _cropController = CropController();
  final FlutterTts tts = FlutterTts();

  late AnimationController _panelController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  final List<String> trainedFiles = [
    'eng.traineddata',
    'hin.traineddata',
    'kan.traineddata',
    'tam.traineddata',
    'tel.traineddata',
    'nep.traineddata',
    'san.traineddata',
    'spa.traineddata',
    'chi_sim.traineddata',
    'jpn.traineddata',
    'osd.traineddata',
    'equ.traineddata',
  ];

  @override
  void initState() {
    super.initState();
    _initCamera();
    _copyTessdata();

    _panelController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 450));

    _fadeAnimation =
        CurvedAnimation(parent: _panelController, curve: Curves.easeInOut);

    _scaleAnimation = Tween(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _panelController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _panelController.dispose();
    tts.stop();
    super.dispose();
  }

  Future<void> _initCamera() async {
    final cams = await availableCameras();
    final backCam = cams.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cams.first,
    );

    _controller = CameraController(backCam, ResolutionPreset.max);
    _initializeControllerFuture = _controller!.initialize();
    if (mounted) setState(() {});
  }

  Future<void> _copyTessdata() async {
    final dir = await getApplicationDocumentsDirectory();
    final tessDir = Directory('${dir.path}/tessdata');
    if (!tessDir.existsSync()) tessDir.createSync(recursive: true);

    for (final file in trainedFiles) {
      final asset = 'assets/tessdata/$file';
      final out = File('${tessDir.path}/$file');
      if (!out.existsSync()) {
        final data = await rootBundle.load(asset);
        await out.writeAsBytes(data.buffer.asUint8List());
      }
    }
  }

  String tessLangString() =>
      trainedFiles.map((e) => e.replaceAll('.traineddata', '')).join('+');

  Future<String> _saveTemp(Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(path).writeAsBytes(bytes);
    return path;
  }

  Future<String> _extractMLKit(String path) async {
    try {
      final image = InputImage.fromFilePath(path);
      final recognizer = TextRecognizer();
      final result = await recognizer.processImage(image);
      recognizer.close();
      return result.text.trim();
    } catch (_) {
      return "";
    }
  }

  Future<String> _extractTesseract(String path) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      return await FlutterTesseractOcr.extractText(
        path,
        language: tessLangString(),
        args: {"tessdata": "${dir.path}/tessdata", "psm": "6", "oem": "1"},
      );
    } catch (_) {
      return "";
    }
  }

  Future<void> _processCrop(Uint8List cropped) async {
    setState(() {
      _isCropping = false;
      _isProcessing = true;
      _translated = "";
    });

    final imgPath = await _saveTemp(cropped);

    String text = await _extractMLKit(imgPath);
    if (text.isEmpty) text = await _extractTesseract(imgPath);

    if (text.isEmpty) {
      setState(() {
        _translated = "No text found";
        _isProcessing = false;
      });
      return;
    }

    final translator = GoogleTranslator();
    try {
      final detected = await translator.translate(text);
      final out = await translator.translate(
        text,
        from: detected.sourceLanguage.code,
        to: widget.targetLang,
      );
      _translated = out.text;

      // ✅ SAVE TRANSLATION HISTORY
      await LocalStorage.saveTranslation(
        original: text,
        translated: _translated,
        targetLang: widget.targetLang,
      );
    } catch (_) {
      _translated = text;
    }

    setState(() => _isProcessing = false);
    _panelController.forward();

    await tts.setLanguage(_fixLang(widget.targetLang));
    await tts.setSpeechRate(0.45);

    if (!isMuted) {
      tts.speak(_translated);
      setState(() => isSpeaking = true);
    }
  }

  String _fixLang(String c) {
    switch (c) {
      case "en":
        return "en-US";
      case "hi":
        return "hi-IN";
      case "kn":
        return "kn-IN";
      case "ta":
        return "ta-IN";
      case "te":
        return "te-IN";
      case "ne":
        return "ne-NP";
      case "zh-cn":
        return "zh-CN";
      case "es":
        return "es-ES";
      default:
        return c;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          _cameraView(),
          if (_isCropping) _cropView(),
          if (_isProcessing) _loading(theme),
          if (_translated.isNotEmpty && !_isProcessing) _result(theme),
        ],
      ),
      floatingActionButton: (!_isCropping && !_isProcessing)
          ? FloatingActionButton(
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.camera_alt, color: Colors.white),
        onPressed: () async {
          final pic = await _controller!.takePicture();
          final bytes = await pic.readAsBytes();
          setState(() {
            _capturedBytes = bytes;
            _isCropping = true;
          });
        },
      )
          : null,
    );
  }

  Widget _cameraView() {
    if (_controller == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return FutureBuilder(
      future: _initializeControllerFuture,
      builder: (_, snap) =>
      snap.connectionState == ConnectionState.done
          ? CameraPreview(_controller!)
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _cropView() {
    return Column(
      children: [
        Expanded(
          child: Crop(
            controller: _cropController,
            image: _capturedBytes!,
            maskColor: Colors.black54,
            onCropped: _processCrop,
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton(onPressed: _cropController.crop, child: const Text("Done")),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _loading(ThemeData t) =>
      Center(child: SpinKitPulse(color: t.colorScheme.primary, size: 90));

  Widget _result(ThemeData t) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(20),
            color: t.colorScheme.surface.withOpacity(0.75),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSpeaking && !isMuted)
                  SpinKitWave(color: t.colorScheme.primary, size: 26),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: SingleChildScrollView(
                    child: Text(
                      _translated,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _icon(t, isMuted ? Icons.volume_off : Icons.volume_up, () {
                      setState(() {
                        isMuted = !isMuted;
                        if (isMuted) {
                          tts.stop();
                          isSpeaking = false;
                        } else {
                          tts.speak(_translated);
                          isSpeaking = true;
                        }
                      });
                    }),
                    _icon(t, Icons.copy, () {
                      Clipboard.setData(ClipboardData(text: _translated));
                      Fluttertoast.showToast(msg: "Copied");
                    }),
                    _icon(t, Icons.share, () => Share.share(_translated)),
                    _icon(t, Icons.close, () {
                      tts.stop();
                      setState(() {
                        _translated = "";
                        isMuted = false;
                        isSpeaking = false;
                      });
                    }),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _icon(ThemeData t, IconData i, VoidCallback cb) {
    return GestureDetector(
      onTap: cb,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: t.colorScheme.primary.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(i, color: t.colorScheme.primary, size: 26),
      ),
    );
  }
}
