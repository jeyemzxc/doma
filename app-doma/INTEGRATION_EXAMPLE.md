# Quick Integration Example

## When Your Model is Ready:

### 1. Convert Your Model to TFLite
- **Roboflow**: Export → TensorFlow Lite
- **TensorFlow**: Use `tf.lite.TFLiteConverter`
- **PyTorch**: Convert to ONNX first, then to TFLite

### 2. Add the Model File
1. Create folder: `assets/models/`
2. Place your `camote_classifier.tflite` file there
3. Uncomment assets section in `pubspec.yaml`:
   ```yaml
   assets:
     - assets/models/
   ```

### 3. Install Packages
Uncomment these in `pubspec.yaml`:
```yaml
dependencies:
  tflite_flutter: ^0.10.4
  image_picker: ^1.0.7
  camera: ^0.10.5+9
  image: ^4.1.7
```

Then run: `flutter pub get`

### 4. Update ML Service
In `lib/services/ml_service.dart`, uncomment all the code blocks marked with `// Uncomment when...`

### 5. Update Scan Screen
Replace the placeholder button handlers in `scan_screen.dart` with:

```dart
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import '../services/ml_service.dart';

// Add to ScanScreen class:
final MLService _mlService = MLService();
final ImagePicker _picker = ImagePicker();

@override
void initState() {
  super.initState();
  _mlService.initialize();
}

// Replace Take Photo button onPressed:
onPressed: () async {
  final XFile? photo = await _picker.pickImage(
    source: ImageSource.camera,
    imageQuality: 85,
  );
  
  if (photo != null) {
    final result = await _mlService.predictImageBytes(
      await photo.readAsBytes(),
    );
    
    if (result != null) {
      // Navigate to results screen with prediction
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultsScreen(prediction: result),
        ),
      );
    }
  }
},

// Replace Gallery button onPressed:
onPressed: () async {
  final XFile? image = await _picker.pickImage(
    source: ImageSource.gallery,
  );
  
  if (image != null) {
    final result = await _mlService.predictImage(File(image.path));
    // Handle result...
  }
},
```

### 6. Adjust Model Configuration
In `ml_service.dart`, update:
- `_inputSize`: Match your model's input size (usually 224 or 256)
- `_numClasses`: Number of classes your model predicts
- `_classLabels`: Your actual class names
- Preprocessing: Match how you preprocessed during training

### 7. Test!
Run `flutter run` and test with real images!
