import 'package:material_ui/material_ui.dart';
import 'package:ultralytics_yolo/ultralytics_yolo.dart';

class LiveModelScreen extends StatefulWidget {
  const LiveModelScreen({super.key});

  @override
  State<LiveModelScreen> createState() => _LiveModelScreenState();
}

class _LiveModelScreenState extends State<LiveModelScreen> {
  bool _hasProcessedFrame = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Камера з моделлю')),
      body: Column(
        children: [
          Expanded(
            child: YOLOView(
              modelPath: 'assets/models/pfm1-v1.tflite',
              task: YOLOTask.detect,
              confidenceThreshold: 0.25,
              iouThreshold: 0.50,
              onPerformanceMetrics: (_) {
                if (!mounted || _hasProcessedFrame) return;
                setState(() => _hasProcessedFrame = true);
              },
            ),
          ),
        ],
      ),
    );
  }
}
