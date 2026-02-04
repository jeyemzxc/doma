import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import '../widgets/about_dialog.dart';
import '../widgets/how_to_use_dialog.dart';
import '../services/ml_service.dart';
import 'package:flutter/services.dart';

class ScanScreen extends StatefulWidget {
  final void Function(PredictionResult prediction)? onPrediction;

  const ScanScreen({super.key, this.onPrediction});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final MLService _mlService = MLService();
  File? _selectedImage;
  CameraController? _cameraController;
  Future<void>? _cameraInit;
  bool _isProcessing = false;
  bool _isModelReady = false;

  @override
  void initState() {
    super.initState();
    _initializeModel();
    _cameraInit = _initCamera();
  }

  Future<void> _initializeModel() async {
    final loaded = await _mlService.initialize();
    if (mounted) {
      setState(() {
        _isModelReady = loaded;
      });
      if (!loaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to load ML model. Please restart the app.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
      });
    } catch (e) {
      print('Camera initialization error: $e');
      // Keep placeholder UI if camera fails.
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _mlService.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Camera not available')));
      return;
    }

    if (!_isModelReady) {
      print('[v0] Model not ready, re-initializing...');
      await _initializeModel();
      if (!_isModelReady) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'ML model not ready. Check if camote_classifier.tflite exists.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
    }

    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      print('[v0] 📸 Taking photo from camera...');
      final XFile photo = await _cameraController!.takePicture();
      print('[v0] Photo captured at: ${photo.path}');

      final Uint8List imageBytes = await photo.readAsBytes();
      print('[v0] Image bytes read, length: ${imageBytes.length} bytes');

      if (imageBytes.isEmpty) {
        throw Exception('Image bytes are empty');
      }

      print('[v0] ⚙️ Running prediction...');
      // Run prediction
      final result = await _mlService.predictImageBytes(imageBytes);

      if (result != null && mounted) {
        print('[v0] ✅ Prediction successful!');
        // Store image bytes for display - CRITICAL: Ensure bytes are properly stored
        result.imageBytes = Uint8List.fromList(imageBytes);
        // Also store the file path so results screen can fallback to file if needed
        try {
          result.imagePath = photo.path;
          print('[v0] Assigned imagePath: ${photo.path}');
        } catch (e) {
          print(
            '[v0] Warning: Could not assign imagePath to PredictionResult: $e',
          );
        }
        print('[v0] Calling onPrediction callback...');
        widget.onPrediction?.call(result);
      } else if (mounted) {
        print(
          '[v0] ❌ Prediction returned null - check console logs above for errors',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Failed to process image. Check app logs for details.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e, stackTrace) {
      print('[v0] ❌ Error capturing photo: $e');
      print('[v0] Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
        // Show full stack trace dialog for easier debugging and copying
        _showErrorDialog(e, stackTrace);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    if (!_isModelReady) {
      print('[v0] Model not ready, re-initializing...');
      await _initializeModel();
      if (!_isModelReady) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'ML model not ready. Check if camote_classifier.tflite exists.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
    }

    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      print('[v0] 🖼️ Picking image from gallery...');
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        print('[v0] Image selected: ${image.path}');
        setState(() {
          _selectedImage = File(image.path);
        });

        // Verify file exists and read bytes
        if (!await _selectedImage!.exists()) {
          throw Exception('Selected file no longer exists');
        }

        final Uint8List imageBytes = await _selectedImage!.readAsBytes();
        print('[v0] Image bytes read, length: ${imageBytes.length} bytes');

        if (imageBytes.isEmpty) {
          throw Exception('Image file is empty');
        }

        print('[v0] ⚙️ Running prediction on gallery image...');
        // Run prediction
        final result = await _mlService.predictImage(_selectedImage!);

        if (result != null && mounted) {
          print('[v0] ✅ Prediction successful!');
          // Store both file path and bytes for maximum compatibility
          result.imageBytes = Uint8List.fromList(imageBytes);
          print('[v0] Calling onPrediction callback...');
          widget.onPrediction?.call(result);
        } else if (mounted) {
          print('[v0] ❌ Prediction returned null - check console logs above');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Failed to process image. Check app logs for details.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        print('[v0] Image picker cancelled by user');
      }
    } catch (e, stackTrace) {
      print('[v0] ❌ Error picking image: $e');
      print('[v0] Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
        // Show full stack trace dialog for easier debugging and copying
        _showErrorDialog(e, stackTrace);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  void _showErrorDialog(Object error, StackTrace stackTrace) {
    final text = '${error.toString()}\n\n${stackTrace.toString()}';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Prediction Error'),
        content: SingleChildScrollView(child: SelectableText(text)),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Error copied to clipboard')),
              );
            },
            child: const Text('Copy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: Icon(Icons.eco, color: Color(0xFF009465), size: 24),
        ),
        title: const Text(
          'Doma App',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        titleSpacing: 4,
        actions: [
          // Model status indicator
          Padding(
            padding: const EdgeInsets.only(right: 4.0),
            child: Icon(
              Icons.circle,
              size: 10,
              color: _isModelReady ? Colors.green : Colors.orange,
            ),
          ),
          // How to Use button
          IconButton(
            icon: Icon(
              Icons.menu_book_outlined,
              color: Colors.grey[600],
              size: 24,
            ),
            onPressed: () {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const HowToUseDialog(),
              );
            },
          ),
          // About button
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: Icon(Icons.help_outline, color: Colors.grey[600], size: 24),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const DomaAboutDialog(),
                );
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Camera Preview
                Container(
                  height: 400,
                  decoration: BoxDecoration(
                    color: const Color(0xFF121A2A),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child:
                              (_cameraController != null &&
                                  _cameraController!.value.isInitialized)
                              ? CameraPreview(_cameraController!)
                              : FutureBuilder<void>(
                                  future: _cameraInit,
                                  builder: (context, snap) {
                                    if (snap.connectionState ==
                                            ConnectionState.waiting ||
                                        snap.connectionState ==
                                            ConnectionState.active) {
                                      return const Center(
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                        ),
                                      );
                                    }
                                    return Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.photo_camera_outlined,
                                          size: 80,
                                          color: Colors.white.withOpacity(0.7),
                                        ),
                                        const SizedBox(height: 16),
                                        const Text(
                                          'Camera in frame',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Position the camote in the frame',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.7,
                                            ),
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                        ),
                      ),
                      // Green frame overlay
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Color(0xFF009465),
                                width: 2,
                                style: BorderStyle.solid,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      // Processing overlay
                      if (_isProcessing)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CircularProgressIndicator(
                                  color: Color(0xFF009465),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Analyzing...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF009465),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF009465).withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: _isProcessing ? null : _takePhoto,
                          icon: _isProcessing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.photo_camera_outlined,
                                  color: Colors.white,
                                ),
                          label: Text(
                            _isProcessing ? 'Processing...' : 'Take Photo',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                      ),
                      child: IconButton(
                        icon: _isProcessing
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Color(0xFF009465),
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.photo_library,
                                color: Color(0xFF009465),
                              ),
                        onPressed: _isProcessing ? null : _pickImageFromGallery,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                // Tips Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF009465).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF009465).withOpacity(0.25),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Color(0xFF009465),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Tips for Best Results',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[900],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '1. Make sure the camote is fully visible in the frame.\n2. Ensure good quality lighting.\n3. Hold the camera steady.',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
