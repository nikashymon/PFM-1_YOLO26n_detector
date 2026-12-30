import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'live_model_screen.dart';
import 'model_photo_check.dart';

void main() => runApp(const PfmApp());

class PfmApp extends StatelessWidget {
  const PfmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HomeScreen());
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Дослідницький прототип')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Лише для тестів із навчальними муляжами. '
            'Результат прототипу не підтверджує безпеку території.',
          ),
          const SizedBox(height: 24),
          if (defaultTargetPlatform == TargetPlatform.android) ...[
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LiveModelScreen(),
                  ),
                );
              },
              child: const Text('Камера з моделлю'),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CameraScreen()),
              );
            },
            child: const Text('Відкрити камеру'),
          ),
          if (defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.android) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                final result = rootBundle
                    .load('assets/test_photo1_gray640.png')
                    .then((data) {
                      final bytes = data.buffer.asUint8List(
                        data.offsetInBytes,
                        data.lengthInBytes,
                      );
                      return checkModelOnPhoto(bytes);
                    });

                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => FutureBuilder<int>(
                    future: result,
                    builder: (_, snapshot) {
                      final String message;
                      if (snapshot.hasError) {
                        message = 'Помилка запуску: ${snapshot.error}';
                      } else if (snapshot.hasData) {
                        message =
                            'Фото оброблено. Знайдено рамок: ${snapshot.data}.';
                      } else {
                        message = 'Модель обробляє фото…';
                      }

                      return AlertDialog(
                        title: const Text('Перевірка моделі'),
                        content: Text(message),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            child: const Text('Закрити'),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
              child: const Text('Перевірити модель на фото'),
            ),
          ],
        ],
      ),
    );
  }
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late final AppLifecycleListener _lifecycle;
  CameraController? _controller;
  Future<CameraController?>? _preview;
  Future<void> _closing = Future<void>.value();
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _preview = _openCamera();
    _lifecycle = AppLifecycleListener(
      onPause: () {
        _closeCamera();
        setState(() => _preview = null);
      },
      onResume: () {
        if (_preview == null) {
          setState(() => _preview = _openCamera());
        }
      },
    );
  }

  Future<CameraController?> _openCamera() async {
    final generation = ++_generation;
    await _closing;
    final cameras = await availableCameras();
    if (!mounted || generation != _generation || cameras.isEmpty) {
      return null;
    }

    final camera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    final controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    _controller = controller;
    await controller.initialize();
    return controller;
  }

  void _closeCamera() {
    _generation++;
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      _closing = controller.dispose();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _closeCamera();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Камера')),
      body: Center(
        child: FutureBuilder<CameraController?>(
          future: _preview,
          builder: (context, snapshot) {
            if (_preview == null) return const Text('Камеру призупинено');
            if (snapshot.connectionState != ConnectionState.done) {
              return const Text('Відкриваємо камеру…');
            }
            if (snapshot.hasError) {
              return const Text('Не вдалося відкрити камеру. Перевір дозвіл.');
            }
            final controller = snapshot.data;
            if (controller == null) return const Text('Камеру не знайдено.');
            return CameraPreview(controller);
          },
        ),
      ),
    );
  }
}
