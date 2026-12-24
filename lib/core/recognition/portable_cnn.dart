import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';

/// Runs the same trained CNN as the TFLite model using portable Dart.
/// Weight layout is exported by ml/export_portable.py.
class PortableDigitCnn {
  final List<Float32List> weights;
  PortableDigitCnn._(this.weights);

  static Future<PortableDigitCnn> load() async {
    final data = await rootBundle.load('assets/models/digits.weights');
    final counts = [216, 24, 10368, 48, 76800, 64, 640, 10];
    final weights = <Float32List>[];
    int offset = 0;
    for (final count in counts) {
      final values = Float32List(count);
      for (int i = 0; i < count; i++) {
        values[i] = data.getFloat32(offset, Endian.little);
        offset += 4;
      }
      weights.add(values);
    }
    if (offset != data.lengthInBytes) throw StateError('Invalid CNN weights');
    return PortableDigitCnn._(weights);
  }

  Float32List _conv(Float32List input, int size, int channels, int outputs,
      Float32List kernel, Float32List bias) {
    final n = size - 2;
    final result = Float32List(n * n * outputs);
    for (int y = 0; y < n; y++) {
      for (int x = 0; x < n; x++) {
        for (int o = 0; o < outputs; o++) {
          double sum = bias[o];
          int k = o * 9 * channels;
          for (int dy = 0; dy < 3; dy++) {
            int p = ((y + dy) * size + x) * channels;
            for (int dx = 0; dx < 3; dx++) {
              for (int c = 0; c < channels; c++) {
                sum += input[p++] * kernel[k++];
              }
            }
          }
          result[(y * n + x) * outputs + o] = math.max(0, sum);
        }
      }
    }
    return result;
  }

  Float32List _pool(Float32List input, int size, int channels) {
    final n = size ~/ 2;
    final result = Float32List(n * n * channels);
    for (int y = 0; y < n; y++) {
      for (int x = 0; x < n; x++) {
        for (int c = 0; c < channels; c++) {
          double best = double.negativeInfinity;
          for (int dy = 0; dy < 2; dy++) {
            for (int dx = 0; dx < 2; dx++) {
              best = math.max(best,
                  input[((2 * y + dy) * size + 2 * x + dx) * channels + c]);
            }
          }
          result[(y * n + x) * channels + c] = best;
        }
      }
    }
    return result;
  }

  Float32List _dense(
      Float32List input, int outputs, Float32List kernel, Float32List bias,
      {bool relu = false}) {
    final result = Float32List(outputs);
    for (int o = 0; o < outputs; o++) {
      double sum = bias[o];
      for (int i = 0; i < input.length; i++) {
        sum += input[i] * kernel[o * input.length + i];
      }
      result[o] = relu ? math.max(0, sum) : sum;
    }
    return result;
  }

  List<double> run(List<List<List<double>>> raster) {
    final input = Float32List.fromList([
      for (final row in raster)
        for (final pixel in row) pixel[0]
    ]);
    final first =
        _pool(_conv(input, 28, 1, 24, weights[0], weights[1]), 26, 24);
    final second =
        _pool(_conv(first, 13, 24, 48, weights[2], weights[3]), 11, 48);
    final hidden = _dense(second, 64, weights[4], weights[5], relu: true);
    final logits = _dense(hidden, 10, weights[6], weights[7]);
    final maxLogit = logits.reduce(math.max);
    final exp = [for (final v in logits) math.exp(v - maxLogit)];
    final total = exp.reduce((a, b) => a + b);
    return [for (final v in exp) v / total];
  }
}
