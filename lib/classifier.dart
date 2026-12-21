import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

const double kLowConf = 0.60; // low-confidence warning threshold
const double kGap = 0.30; // top-2 gap warning threshold

class Prediction {
  final List<String> labels;
  final List<double> probs;
  Prediction(this.labels, this.probs);

  List<MapEntry<String, double>> get ranked {
    final e = List.generate(labels.length, (i) => MapEntry(labels[i], probs[i]));
    e.sort((a, b) => b.value.compareTo(a.value));
    return e;
  }

  bool get lowConfidence => ranked[0].value < kLowConf;
  bool get closeClasses => (ranked[0].value - ranked[1].value) < kGap;

  List<String> get warnings {
    final r = ranked;
    return [
      if (lowConfidence) 'Low confidence (below 60%). Retake the photo in better light, closer to the affected area.',
      if (closeClasses) 'Two classes are close (gap under 30 points): ${r[0].key} and ${r[1].key}. Consider a clearer photo.',
    ];
  }
}

class Classifier {
  late final Interpreter _interp;
  late final List<String> labels;

  Future<void> load() async {
    _interp = await Interpreter.fromAsset('assets/model/catocare.tflite');
    _interp.allocateTensors();
    final raw = await rootBundle.loadString('assets/model/labels.txt');
    labels = raw.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  }

  Future<Prediction> predict(File file) async {
    final inT = _interp.getInputTensor(0);
    final outT = _interp.getOutputTensor(0);
    final inShape = inT.shape;
    final outShape = outT.shape;
    final info = 'in=$inShape ${inT.type} out=$outShape ${outT.type} labels=${labels.length}';
    try {
      final decoded = img.decodeImage(await file.readAsBytes());
      if (decoded == null) throw Exception('Cannot read image');
      final oriented = img.bakeOrientation(decoded);
      final nchw = inShape.length == 4 && inShape[1] == 3;
      final size = nchw ? inShape[2] : inShape[1];
      final sq = img.copyResizeCropSquare(oriented, size: size);
      final isFloat = inT.type == TensorType.float32;

      num v(num c) => isFloat ? c / 255.0 : c;
      final Object input;
      if (nchw) {
        input = [
          List.generate(3, (c) => List.generate(size, (y) => List.generate(size, (x) {
                final p = sq.getPixel(x, y);
                return v(c == 0 ? p.r : (c == 1 ? p.g : p.b));
              })))
        ];
      } else {
        input = [
          List.generate(size, (y) => List.generate(size, (x) {
                final p = sq.getPixel(x, y);
                return [v(p.r), v(p.g), v(p.b)];
              }))
        ];
      }
      final n = outShape.reduce((a, b) => a * b);
      final output = [List<double>.filled(n, 0.0)];
      _interp.run(input, output);
      return Prediction(labels, output[0].map((e) => e.toDouble()).toList());
    } catch (e) {
      throw Exception('$e | $info');
    }
  }
}
