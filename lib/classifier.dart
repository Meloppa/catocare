import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class Prediction {
  final List<String> labels;
  final List<double> probs;
  Prediction(this.labels, this.probs);

  List<MapEntry<String, double>> get ranked {
    final e = List.generate(labels.length, (i) => MapEntry(labels[i], probs[i]));
    e.sort((a, b) => b.value.compareTo(a.value));
    return e;
  }
}

class Classifier {
  static const int size = 224;
  late final Interpreter _interp;
  late final List<String> labels;

  Future<void> load() async {
    _interp = await Interpreter.fromAsset('assets/model/catocare.tflite');
    final raw = await rootBundle.loadString('assets/model/labels.txt');
    labels = raw.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  }

  Future<Prediction> predict(File file) async {
    final decoded = img.decodeImage(await file.readAsBytes());
    if (decoded == null) throw Exception('Cannot read image');
    final oriented = img.bakeOrientation(decoded);
    // Resize shortest side to 224 then centre-crop (Ultralytics classify preprocessing).
    final sq = img.copyResizeCropSquare(oriented, size: size);
    final input = List.generate(
      1,
      (_) => List.generate(
        size,
        (y) => List.generate(size, (x) {
          final p = sq.getPixel(x, y);
          return [p.r / 255.0, p.g / 255.0, p.b / 255.0];
        }),
      ),
    );
    final output = List.generate(1, (_) => List.filled(labels.length, 0.0));
    _interp.run(input, output);
    return Prediction(labels, output[0].map((e) => e.toDouble()).toList());
  }
}
