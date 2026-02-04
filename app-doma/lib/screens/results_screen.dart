import 'dart:io';
import 'package:flutter/material.dart';
import '../services/ml_service.dart';
import '../widgets/about_dialog.dart';
import '../widgets/how_to_use_dialog.dart';

class ResultsScreen extends StatelessWidget {
  final PredictionResult? prediction;

  const ResultsScreen({super.key, this.prediction});

  ({IconData icon, Color color}) _confidenceFace(double confidence) {
    final pct = confidence * 100;
    if (pct >= 80)
      return (icon: Icons.sentiment_satisfied_alt, color: Colors.green);
    if (pct >= 50) return (icon: Icons.sentiment_neutral, color: Colors.orange);
    return (icon: Icons.sentiment_dissatisfied, color: Colors.red);
  }

  String _confidenceLabel(double confidence) {
    final pct = confidence * 100;
    if (pct >= 80) return 'High Accuracy';
    if (pct >= 50) return 'Moderate Accuracy';
    return 'Low Accuracy';
  }

  @override
  Widget build(BuildContext context) {
    // Empty screen until we have a picked/captured image.
    if (prediction == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: const Padding(
            padding: EdgeInsets.only(left: 12.0),
            child: Icon(Icons.eco, color: Color(0xFF009465), size: 24),
          ),
          title: const Text(
            'Analysis Results',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          titleSpacing: 4,
          actions: [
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
                icon: Icon(
                  Icons.help_outline,
                  color: Colors.grey[600],
                  size: 24,
                ),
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
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.photo_camera_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No Results Yet',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Take a photo or select an image from gallery to analyze a camote.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: Icon(Icons.eco, color: const Color(0xFF009465), size: 24),
        ),
        title: const Text(
          'Analysis Results',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        titleSpacing: 4,
        actions: [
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
              children: [
                // Image Display
                Container(
                  width: double.infinity,
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _buildImageWidget(),
                  ),
                ),
                const SizedBox(height: 16),
                // Result / Confidence Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF009465).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF009465).withOpacity(0.25),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: Color(0xFF009465),
                              borderRadius: BorderRadius.all(
                                Radius.circular(14),
                              ),
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  prediction!.className,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  prediction!.localName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF009465),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  prediction!.scientificName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Confidence Level',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                _confidenceFace(prediction!.confidence).icon,
                                color: _confidenceFace(
                                  prediction!.confidence,
                                ).color,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                prediction!.confidencePercentage,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF009465),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          minHeight: 8,
                          value: prediction!.confidence.clamp(0.0, 1.0),
                          backgroundColor: Colors.black.withOpacity(0.08),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF009465),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          _confidenceLabel(prediction!.confidence),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // All Probabilities Card
                _buildProbabilitiesCard(),
                const SizedBox(height: 16),
                // Visual Characteristics Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF009465),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Visual Characteristics',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildCharacteristic(
                        Icons.straighten_outlined,
                        'Shape',
                        _getShapeForVariety(prediction?.className),
                      ),
                      const SizedBox(height: 12),
                      _buildCharacteristic(
                        Icons.palette_outlined,
                        'Skin Color',
                        _getSkinColorForVariety(prediction?.className),
                      ),
                      const SizedBox(height: 12),
                      _buildCharacteristic(
                        Icons.circle_outlined,
                        'Flesh Color',
                        _getFleshColorForVariety(prediction?.className),
                      ),
                      const SizedBox(height: 12),
                      _buildCharacteristic(
                        Icons.texture_outlined,
                        'Surface Texture',
                        _getTextureForVariety(prediction?.className),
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

  Widget _buildImageWidget() {
    try {
      // Prioritize bytes from camera capture (more reliable)
      if (prediction != null && prediction!.imageBytes != null) {
        final bytes = prediction!.imageBytes!;
        print('[v0] Loading image from memory bytes, length: ${bytes.length}');

        // Basic header validation (JPEG or PNG)
        bool isLikelyValid = false;
        if (bytes.length >= 4) {
          final b0 = bytes[0];
          final b1 = bytes[1];
          final b2 = bytes[2];
          final b3 = bytes[3];

          final isJpeg = (b0 == 0xFF && b1 == 0xD8);
          final isPng = (b0 == 0x89 && b1 == 0x50 && b2 == 0x4E && b3 == 0x47);
          isLikelyValid = isJpeg || isPng;
        }

        if (!isLikelyValid) {
          print(
            '[v0] Warning: Image bytes appear to have an unexpected header',
          );
          // If we have a file path, try loading from it as a fallback
          if (prediction!.imagePath != null) {
            final file = File(prediction!.imagePath!);
            if (file.existsSync()) {
              print(
                '[v0] Falling back to image file: ${prediction!.imagePath}',
              );
              return Image.file(
                file,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  print('[v0] Fallback file image error: $error');
                  return _buildImagePlaceholder('Failed to load image file');
                },
              );
            }
          }

          return _buildImagePlaceholder('Invalid image data');
        }

        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) {
            print('[v0] Memory image error: $error');
            // Try file fallback if available
            if (prediction!.imagePath != null) {
              final file = File(prediction!.imagePath!);
              if (file.existsSync()) {
                print(
                  '[v0] Memory decode failed; trying file fallback: ${prediction!.imagePath}',
                );
                return Image.file(
                  file,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    print('[v0] File fallback error: $error');
                    return _buildImagePlaceholder('Failed to load image file');
                  },
                );
              }
            }

            return _buildImagePlaceholder('Failed to load camera image');
          },
        );
      }

      // Fallback to file path
      if (prediction != null && prediction!.imagePath != null) {
        print('[v0] Loading image from file: ${prediction!.imagePath}');
        final file = File(prediction!.imagePath!);

        if (!file.existsSync()) {
          print('[v0] File does not exist at path: ${prediction!.imagePath}');
          return _buildImagePlaceholder('Image file not found');
        }

        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            print('[v0] File image error: $error');
            return _buildImagePlaceholder('Failed to load image file');
          },
        );
      }

      return _buildImagePlaceholder('No image data available');
    } catch (e, stackTrace) {
      print('[v0] Error in _buildImageWidget: $e');
      print('[v0] Stack trace: $stackTrace');
      return _buildImagePlaceholder('Error loading image');
    }
  }

  Widget _buildImagePlaceholder(String message) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image, size: 64, color: Colors.grey[600]),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildProbabilitiesCard() {
    if (prediction == null) return const SizedBox.shrink();

    final labels = ['Kadulaw', 'Kadabaw', 'Tapol', 'Minamon'];
    final probs = prediction!.allProbabilities;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF009465),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Classification Probabilities',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...List.generate(probs.length, (index) {
            final prob = probs[index];
            final isHighest =
                index == probs.indexOf(probs.reduce((a, b) => a > b ? a : b));

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        labels[index],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isHighest
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isHighest
                              ? const Color(0xFF009465)
                              : Colors.grey[700],
                        ),
                      ),
                      Text(
                        '${(prob * 100).toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isHighest
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isHighest
                              ? const Color(0xFF009465)
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      minHeight: 6,
                      value: prob.clamp(0.0, 1.0),
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isHighest ? const Color(0xFF009465) : Colors.grey[400]!,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCharacteristic(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[700]),
        const SizedBox(width: 12),
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  String _getShapeForVariety(String? variety) {
    if (variety == null) return 'Varies by variety';

    final v = variety.toLowerCase();
    if (v.contains('orange') || v.contains('kadulaw') || v.contains('kahoy')) {
      return 'Tapered/fusiform';
    } else if (v.contains('purple') || v.contains('kadabaw')) {
      return 'Rounded/stout';
    } else if (v.contains('white') || v.contains('tapol')) {
      return 'Oblong/rounded';
    } else if (v.contains('yellow') || v.contains('minamon')) {
      return 'Bent/curved';
    }
    return 'Varies by variety';
  }

  String _getSkinColorForVariety(String? variety) {
    if (variety == null) return 'Varies by variety';

    final v = variety.toLowerCase();
    if (v.contains('orange') || v.contains('kadulaw')) {
      return 'Light orange to peach';
    } else if (v.contains('purple') || v.contains('kadabaw')) {
      return 'Purple to violet';
    } else if (v.contains('white') || v.contains('tapol')) {
      return 'White to cream';
    } else if (v.contains('yellow') || v.contains('minamon')) {
      return 'Yellow to tan';
    }
    return 'Varies by variety';
  }

  String _getFleshColorForVariety(String? variety) {
    if (variety == null) return 'Varies by variety';

    final v = variety.toLowerCase();
    if (v.contains('orange') || v.contains('kadulaw')) {
      return 'Orange';
    } else if (v.contains('purple') || v.contains('kadabaw')) {
      return 'Yellow';
    } else if (v.contains('white') || v.contains('tapol')) {
      return 'Violet';
    } else if (v.contains('yellow') || v.contains('minamon')) {
      return 'Yellow';
    }
    return 'Varies by variety';
  }

  String _getTextureForVariety(String? variety) {
    if (variety == null) return 'Varies by variety';

    final v = variety.toLowerCase();
    if (v.contains('orange') || v.contains('kadulaw')) {
      return 'Smooth, firm';
    } else if (v.contains('purple') || v.contains('kadabaw')) {
      return 'Marbled, patchy';
    } else if (v.contains('white') || v.contains('tapol')) {
      return 'Very rough, dry';
    } else if (v.contains('yellow') || v.contains('minamon')) {
      return 'Lumpy, gritty';
    }
    return 'Varies by variety';
  }
}
