import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

/// ML Service for Camote Classification
class MLService {
  Interpreter? _interpreter;
  bool _isModelLoaded = false;
  List<int>? _inputShape;
  List<int>? _outputShape;

  // Model configuration
  static const String _modelPath = 'assets/models/camote_classifier.tflite';
  static const int _inputSize = 224;
  static const int _numClasses = 4;

  // Class labels - adjust these to match your model's output order
  static const List<String> _classLabels = [
    'Kadulaw',
    'Kadabaw',
    'Tapol',
    'Minamon',
  ];

  static const List<String> _localNames = [
    'Orange Sweet Potato',
    'Purple Sweet Potato',
    'White Sweet Potato',
    'Yellow Sweet Potato',
  ];

  static const List<String> _scientificNames = [
    'Ipomoea batatas',
    'Ipomoea batatas',
    'Ipomoea batatas',
    'Ipomoea batatas',
  ];

  bool get isModelLoaded => _isModelLoaded;

  /// Initialize and load the TFLite model
  Future<bool> initialize() async {
    if (_isModelLoaded && _interpreter != null) {
      return true;
    }

    try {
      print('[v0] Loading model from: $_modelPath');
      _interpreter = await Interpreter.fromAsset(_modelPath);

      // Get input/output shapes for debugging
      _inputShape = _interpreter!.getInputTensor(0).shape;
      _outputShape = _interpreter!.getOutputTensor(0).shape;

      print('[v0] Model loaded successfully');
      print('[v0] Input shape: $_inputShape');
      print('[v0] Output shape: $_outputShape');

      _isModelLoaded = true;
      return true;
    } catch (e, stackTrace) {
      print('[v0] Error loading model: $e');
      print('[v0] Stack trace: $stackTrace');
      _isModelLoaded = false;
      return false;
    }
  }

  /// Preprocess image for model input - returns Float32List for better compatibility
  Float32List _preprocessImageToFloat32(img.Image image) {
    // Resize image to model input size
    img.Image resized = img.copyResize(
      image,
      width: _inputSize,
      height: _inputSize,
      interpolation: img.Interpolation.linear,
    );

    // Create flat Float32List for input [1 * 224 * 224 * 3]
    var input = Float32List(1 * _inputSize * _inputSize * 3);
    int index = 0;

    for (int y = 0; y < _inputSize; y++) {
      for (int x = 0; x < _inputSize; x++) {
        var pixel = resized.getPixel(x, y);
        // Normalize to 0-1 range
        input[index++] = pixel.r / 255.0;
        input[index++] = pixel.g / 255.0;
        input[index++] = pixel.b / 255.0;
      }
    }

    return input;
  }

  /// Run inference with proper tensor handling
  List<double> _runInference(Float32List inputData) {
    print('[v0] Running inference...');
    print('[v0] Input data length: ${inputData.length}');
    print('[v0] Expected: ${1 * _inputSize * _inputSize * 3} (1*224*224*3)');

    try {
      if (_interpreter == null) {
        throw Exception('Interpreter is null - model not loaded');
      }

      // Get tensor info for debugging
      print(
        '[v0] Input tensor shape: ${_interpreter!.getInputTensor(0).shape}',
      );
      print(
        '[v0] Output tensor shape: ${_interpreter!.getOutputTensor(0).shape}',
      );

      // Create output buffer - TFLite expects List<List<double>>
      var outputBuffer = [List<double>.filled(_numClasses, 0.0)];

      // Run inference - inputData is already [1*224*224*3]
      _interpreter!.run(inputData, outputBuffer);
      print('[v0] ✅ Inference complete');

      // Extract probabilities from output
      List<double> probabilities = outputBuffer[0];
      print('[v0] Raw output: $probabilities');

      // Apply softmax if needed (if outputs are logits)
      probabilities = _applySoftmax(probabilities);
      print('[v0] After softmax: $probabilities');

      return probabilities;
    } catch (e, stackTrace) {
      print('[v0] ❌ Inference error: $e');
      print('[v0] Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Apply softmax to convert logits to probabilities
  List<double> _applySoftmax(List<double> logits) {
    // Check if already probabilities (sum close to 1)
    double sum = logits.reduce((a, b) => a + b);
    if (sum > 0.9 && sum < 1.1 && logits.every((v) => v >= 0 && v <= 1)) {
      return logits; // Already probabilities
    }

    // Apply softmax
    double maxLogit = logits.reduce((a, b) => a > b ? a : b);
    List<double> expValues = [];

    for (double x in logits) {
      double exponent = x - maxLogit;
      // Clamp to prevent overflow
      if (exponent > 88) {
        expValues.add(double.maxFinite);
      } else if (exponent < -88) {
        expValues.add(0.0);
      } else {
        expValues.add(exp(exponent));
      }
    }

    double sumExp = expValues.reduce((a, b) => a + b);
    return expValues.map((x) => x / sumExp).toList();
  }

  /// Run inference on an image file
  Future<PredictionResult?> predictImage(File imageFile) async {
    try {
      print('[v0] predictImage called with: ${imageFile.path}');

      // Verify file exists
      if (!await imageFile.exists()) {
        throw Exception('Image file does not exist: ${imageFile.path}');
      }
      print('[v0] File exists and is accessible');

      // Ensure model is loaded
      if (!_isModelLoaded || _interpreter == null) {
        print('[v0] Model not loaded, initializing...');
        final loaded = await initialize();
        if (!loaded) {
          throw Exception(
            'Failed to load model - check if camote_classifier.tflite exists in assets/models/',
          );
        }
      }

      // Read and decode image
      print('[v0] Reading image file...');
      final bytes = await imageFile.readAsBytes();
      print('[v0] Image bytes length: ${bytes.length}');

      if (bytes.isEmpty) {
        throw Exception('Image file is empty');
      }

      print('[v0] Decoding image...');
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        throw Exception(
          'Failed to decode image - file may be corrupted or unsupported format',
        );
      }
      print('[v0] Image decoded successfully: ${image.width}x${image.height}');

      // Preprocess
      print('[v0] Preprocessing image to 224x224...');
      var input = _preprocessImageToFloat32(image);
      print('[v0] Input prepared, length: ${input.length}');

      // Run inference
      List<double> probabilities = _runInference(input);

      // Find max probability
      int predictedClass = 0;
      double maxProb = probabilities[0];
      for (int i = 1; i < probabilities.length; i++) {
        if (probabilities[i] > maxProb) {
          maxProb = probabilities[i];
          predictedClass = i;
        }
      }

      print(
        '[v0] Predicted class: $predictedClass (${_classLabels[predictedClass]}) with confidence: ${(maxProb * 100).toStringAsFixed(2)}%',
      );

      return PredictionResult(
        className: _classLabels[predictedClass],
        localName: _localNames[predictedClass],
        scientificName: _scientificNames[predictedClass],
        confidence: maxProb,
        allProbabilities: probabilities,
        imagePath: imageFile.path,
      );
    } catch (e, stackTrace) {
      print('[v0] ❌ ERROR during prediction: $e');
      print('[v0] Stack trace: $stackTrace');
      return null;
    }
  }

  /// Run inference on image bytes (from camera)
  Future<PredictionResult?> predictImageBytes(Uint8List imageBytes) async {
    try {
      print(
        '[v0] predictImageBytes called, bytes length: ${imageBytes.length}',
      );

      if (imageBytes.isEmpty) {
        throw Exception('Image bytes are empty');
      }

      // Ensure model is loaded
      if (!_isModelLoaded || _interpreter == null) {
        print('[v0] Model not loaded, initializing...');
        final loaded = await initialize();
        if (!loaded) {
          throw Exception(
            'Failed to load model - check if camote_classifier.tflite exists in assets/models/',
          );
        }
      }

      // Decode image
      print('[v0] Decoding image bytes...');
      img.Image? image = img.decodeImage(imageBytes);
      if (image == null) {
        throw Exception('Failed to decode image bytes - may be corrupted');
      }
      print('[v0] Image decoded successfully: ${image.width}x${image.height}');

      // Preprocess
      print('[v0] Preprocessing image to 224x224...');
      var input = _preprocessImageToFloat32(image);
      print('[v0] Input prepared, length: ${input.length}');

      // Run inference
      List<double> probabilities = _runInference(input);

      // Find max probability
      int predictedClass = 0;
      double maxProb = probabilities[0];
      for (int i = 1; i < probabilities.length; i++) {
        if (probabilities[i] > maxProb) {
          maxProb = probabilities[i];
          predictedClass = i;
        }
      }

      print(
        '[v0] Predicted class: $predictedClass (${_classLabels[predictedClass]}) with confidence: ${(maxProb * 100).toStringAsFixed(2)}%',
      );

      return PredictionResult(
        className: _classLabels[predictedClass],
        localName: _localNames[predictedClass],
        scientificName: _scientificNames[predictedClass],
        confidence: maxProb,
        allProbabilities: probabilities,
        imagePath: null,
        imageBytes: imageBytes,
      );
    } catch (e, stackTrace) {
      print('[v0] ❌ ERROR during prediction: $e');
      print('[v0] Stack trace: $stackTrace');
      return null;
    }
  }

  /// Dispose resources
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isModelLoaded = false;
  }
}

/// Bounding box for detected camote in image
class BoundingBox {
  final double x; // Left
  final double y; // Top
  final double width;
  final double height;
  final double confidence;

  BoundingBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.confidence,
  });

  // Get center point
  Offset get center => Offset(x + width / 2, y + height / 2);

  // Get rectangle
  Rect get rect => Rect.fromLTWH(x, y, width, height);
}

/// Result of ML prediction
class PredictionResult {
  final String className;
  final String localName;
  final String scientificName;
  final double confidence;
  final List<double> allProbabilities;
  String? imagePath; // made non-final to allow assigning a captured photo path
  final DateTime timestamp;
  late Uint8List? imageBytes; // Made non-final to allow assignment
  final List<BoundingBox> boundingBoxes; // For object detection

  PredictionResult({
    required this.className,
    required this.localName,
    required this.scientificName,
    required this.confidence,
    required this.allProbabilities,
    this.imagePath,
    Uint8List? imageBytes,
    this.boundingBoxes = const [],
  }) : timestamp = DateTime.now() {
    this.imageBytes = imageBytes;
  }

  String get confidencePercentage =>
      '${(confidence * 100).toStringAsFixed(1)}%';
}
