import 'package:flutter/foundation.dart';
import 'package:ultralytics_yolo/ultralytics_yolo.dart';

Future<int> checkModelOnPhoto(Uint8List imageBytes) async {
  final yolo = YOLO(
    modelPath: defaultTargetPlatform == TargetPlatform.android
        ? 'assets/models/pfm1-v1.tflite'
        : 'assets/models/pfm1-v1.mlpackage.zip',
  );

  try {
    if (!await yolo.loadModel()) {
      throw StateError('Не вдалося завантажити модель.');
    }

    final result = await yolo.predict(imageBytes, confidenceThreshold: 0.25, iouThreshold: 0.50,);
    final boxes = result['boxes'];
    debugPrint(
      'PHOTO_CHECK bytes=${imageBytes.length} '
      'keys=${result.keys.join(",")} '
      'boxes=${boxes is List ? boxes.length : boxes.runtimeType} '
      'inferenceMs=${result["inferenceMs"]} error=${result["error"]}',
   );

    if (result['error'] != null || boxes is! List) {
      throw StateError(
        'Не вдалося обробити фото: ${result['error'] ?? 'відсутній список рамок'}',
      );
    }

    return boxes.length;
  } finally {
    await yolo.dispose();
  }
}
