# ML Model Integration Guide for Doma App

## Overview
This guide explains how to integrate your trained ML model (TensorFlow/PyTorch from Roboflow/Google Colab) into your Flutter app.

## Step 1: Convert Your Model to TensorFlow Lite (TFLite)

### If you trained with TensorFlow:
```python
# In Google Colab or your Python environment
import tensorflow as tf

# Load your saved model
model = tf.keras.models.load_model('your_model.h5')

# Convert to TFLite
converter = tf.lite.TFLiteConverter.from_keras_model(model)
converter.optimizations = [tf.lite.Optimize.DEFAULT]
tflite_model = converter.convert()

# Save the TFLite model
with open('camote_classifier.tflite', 'wb') as f:
    f.write(tflite_model)
```

### If you trained with PyTorch:
```python
# Option 1: Convert PyTorch → ONNX → TFLite
# First convert to ONNX
import torch
import torch.onnx

model = torch.load('your_model.pth')
model.eval()
dummy_input = torch.randn(1, 3, 224, 224)  # Adjust size to your input
torch.onnx.export(model, dummy_input, "model.onnx")

# Then convert ONNX to TFLite using onnx-tf or other tools
```

### If you used Roboflow:
1. Go to your Roboflow project
2. Export your model → Choose "TensorFlow Lite" format
3. Download the `.tflite` file

## Step 2: Add Required Flutter Packages

Add these dependencies to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  
  # ML Model Inference
  tflite_flutter: ^0.10.4
  
  # Camera & Image Picker
  image_picker: ^1.0.7
  camera: ^0.10.5+9
  
  # Image Processing
  image: ^4.1.7
  
  # Local Storage (for history)
  shared_preferences: ^2.2.2
  path_provider: ^2.1.2
```

## Step 3: Add Model File to Assets

1. Create an `assets` folder in your project root
2. Create `assets/models/` subfolder
3. Place your `camote_classifier.tflite` file there
4. Update `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/models/
```

## Step 4: Model Integration Structure

The app is structured to easily integrate your model:

### Key Files to Update:
- `lib/services/ml_service.dart` - ML inference service (NEW - you'll create this)
- `lib/screens/scan_screen.dart` - Camera/image capture
- `lib/screens/results_screen.dart` - Display prediction results

### Model Input/Output Format:
Your model should:
- **Input**: Image (typically 224x224 or 256x256 RGB)
- **Output**: Classification probabilities for 4 camote varieties:
  1. Orange Sweet Potato (Camote Kahoy)
  2. Purple Sweet Potato (Camote Ube)
  3. White Sweet Potato (Camote Puti)
  4. (4th variety - adjust based on your model)

## Step 5: Implementation Example

See `lib/services/ml_service.dart` for a complete implementation example.

## Testing Your Model

1. Place a test image in `assets/test_images/`
2. Run the app and use the "Take Photo" button
3. The model will process the image and show results

## Troubleshooting

### Model size too large?
- Use quantization: `converter.optimizations = [tf.lite.Optimize.DEFAULT]`
- Consider model pruning

### Slow inference?
- Use GPU delegate (Android) or Core ML (iOS)
- Reduce input image size
- Use model quantization

### Wrong predictions?
- Verify preprocessing matches training (normalization, resize)
- Check class labels match your model output indices
