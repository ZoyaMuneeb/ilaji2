import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';

class OCRScannerPage extends StatefulWidget {
  const OCRScannerPage({Key? key}) : super(key: key);

  @override
  State<OCRScannerPage> createState() => _OCRScannerPageState();
}

class _OCRScannerPageState extends State<OCRScannerPage> {
  late CameraController _controller;
  bool _isInitialized = false;
  bool _isProcessing = false;
  String? _ocrText;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameraStatus = await Permission.camera.request();
    if (!cameraStatus.isGranted) return;

    final cameras = await availableCameras();
    _controller = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _controller.initialize();

    setState(() => _isInitialized = true);
  }

  Future<void> _scanText() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final image = await _controller.takePicture();
      final inputImage = InputImage.fromFilePath(image.path);

      final textRecognizer = TextRecognizer();
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);

      setState(() {
        _ocrText = recognizedText.text;
      });

      print("OCR Text: ${recognizedText.text}");
      await textRecognizer.close();
    } catch (e) {
      print("Error scanning text: $e");
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: _isInitialized
        ? Stack(
            children: [
              SizedBox.expand(child: CameraPreview(_controller)),

              // Top instruction
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "Please scan your medication",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),

              // OCR result
              if (_ocrText != null)
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white70,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        _ocrText!,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),

              // Camera button
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: FloatingActionButton(
                    onPressed: _isProcessing ? null : _scanText,
                    backgroundColor: const Color.fromARGB(255, 47, 145, 98),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white, // or Colors.green, Colors.black, etc.
                    ),
                  ),
                ),
              ),
            ],
          )
        : const Center(child: CircularProgressIndicator()),
  );
}

}
