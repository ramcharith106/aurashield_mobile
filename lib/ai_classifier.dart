import 'dart:io';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class AIClassifier {
  static const String _modelPath = 'assets/models/nsfw.tflite';
  static const String _labelsPath = 'assets/models/labels.txt';

  late Interpreter _interpreter;
  late List<String> _labels;

  bool _isModelLoaded = false;
  bool get isModelLoaded => _isModelLoaded;

  Future<void> init() async {
    try {
      // 1. HARDWARE ACCELERATION (Phase 31)
      final options = InterpreterOptions();
      if (Platform.isAndroid) {
          options.addDelegate(GpuDelegateV2());
      }
      
      _interpreter = await Interpreter.fromAsset(_modelPath, options: options);
      
      final labelsData = await rootBundle.loadString(_labelsPath);
      _labels = labelsData.split('\n').where((s) => s.isNotEmpty).toList();
      _isModelLoaded = true;
      print("AI Eye: Model and Labels loaded with NNAPI acceleration.");
    } catch (e) {
      print("AI Eye: Error loading model: $e");
    }
  }

  /// Analyzes a screenshot from a file path
  Future<Map<String, double>> analyzeImage(Uint8List imageBytes) async {
    if (!_isModelLoaded) return {'error': 1.0};

    try {
      // 1. Preprocess: Decode and Resize
      img.Image? decodedImage = img.decodeImage(imageBytes);
      if (decodedImage == null) return {'error': 1.0};

      img.Image resizedImage = img.copyResize(decodedImage, width: 224, height: 224);

      // 2. Convert to input tensor (Float32 [1, 224, 224, 3])
      var input = List.generate(
        1,
        (index) => List.generate(
          224,
          (y) => List.generate(
            224,
            (x) => [
              (resizedImage.getPixel(x, y).r / 255.0),
              (resizedImage.getPixel(x, y).g / 255.0),
              (resizedImage.getPixel(x, y).b / 255.0),
            ],
          ),
        ),
      );

      // 3. Prepare output tensor (Float32 [1, num_labels])
      var output = List<double>.filled(_labels.length, 0).reshape([1, _labels.length]);

      // 4. Run Inference
      _interpreter.run(input, output);

      // 5. Parse results
      Map<String, double> results = {};
      for (var i = 0; i < _labels.length; i++) {
        results[_labels[i].trim()] = output[0][i];
      }

      return results;
    } catch (e) {
      print("AI Eye: Analysis failed: $e");
      return {'error': 1.0};
    }
  }

  void dispose() {
    _interpreter.close();
  }
}
