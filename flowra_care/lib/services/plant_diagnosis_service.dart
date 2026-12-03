import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../data/disease_database.dart';
import '../models/diagnosis_result.dart';

class PlantDiagnosisService {
  /// Analyzes a leaf image and returns a structured diagnosis.
  ///
  /// Uses on-device pixel heuristics (sharpness/contrast, green foliage ratio,
  /// and brown/yellow lesion detection) for real photos, and deterministic
  /// results for built-in sample leaves.
  Future<PlantDiagnosis> analyzeImage(
    LeafImageInput input, {
    void Function(double progress)? onProgress,
    bool Function()? isCancelled,
  }) async {
    // Smoothly report staged progress to match the AI Analysis screen.
    const steps = 20;
    for (int i = 1; i <= steps; i++) {
      if (isCancelled?.call() ?? false) {
        throw const AnalysisCancelledException();
      }
      onProgress?.call(i / steps);
      await Future<void>.delayed(const Duration(milliseconds: 95));
    }

    if (isCancelled?.call() ?? false) {
      throw const AnalysisCancelledException();
    }

    if (input.sampleType != null) {
      switch (input.sampleType!) {
        case SampleLeafType.earlyBlight:
          return DiseaseDatabase.tomatoEarlyBlight;
        case SampleLeafType.healthy:
          return DiseaseDatabase.healthyTomato;
        case SampleLeafType.blurry:
          return DiseaseDatabase.lowConfidence;
      }
    }

    final bytes = input.bytes;
    if (bytes == null || bytes.isEmpty) {
      return DiseaseDatabase.lowConfidence;
    }

    return _analyzeImageBytes(bytes);
  }

  Future<PlantDiagnosis> _analyzeImageBytes(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 160,
        targetHeight: 160,
      );
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();

      if (byteData == null) {
        return DiseaseDatabase.lowConfidence;
      }

      final rgba = byteData.buffer.asUint8List();
      final totalPixels = rgba.length ~/ 4;
      if (totalPixels == 0) {
        return DiseaseDatabase.lowConfidence;
      }

      int greenPixels = 0;
      int lesionPixels = 0;
      double luminanceSum = 0;
      double luminanceSqSum = 0;
      int edgeSum = 0;

      final width = image.width;
      final height = image.height;

      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          final idx = (y * width + x) * 4;
          final r = rgba[idx];
          final g = rgba[idx + 1];
          final b = rgba[idx + 2];

          final lum = 0.299 * r + 0.587 * g + 0.114 * b;
          luminanceSum += lum;
          luminanceSqSum += lum * lum;

          if (x + 1 < width) {
            final nextIdx = (y * width + (x + 1)) * 4;
            final nextLum =
                0.299 * rgba[nextIdx] +
                0.587 * rgba[nextIdx + 1] +
                0.114 * rgba[nextIdx + 2];
            edgeSum += (lum - nextLum).abs().round();
          }

          final isGreen = g > r + 10 && g > b + 8 && g > 45;
          final isBrownOrYellowSpot =
              (r > 85 && g > 55 && b < 95 && (r - b) > 30 && r >= g - 15);

          if (isGreen) {
            greenPixels++;
          } else if (isBrownOrYellowSpot) {
            lesionPixels++;
          }
        }
      }

      final meanLum = luminanceSum / totalPixels;
      final variance = math.max(0.0, (luminanceSqSum / totalPixels) - (meanLum * meanLum));
      final stdDev = math.sqrt(variance);
      final avgEdge = edgeSum / totalPixels;

      final greenRatio = greenPixels / totalPixels;
      final lesionRatio = lesionPixels / math.max(1, greenPixels + lesionPixels);

      // Too blurry, too dark/bright, or not enough leaf foliage detected.
      if (stdDev < 14 || avgEdge < 3.2 || greenRatio < 0.08) {
        return DiseaseDatabase.lowConfidence;
      }

      // Clear brown/yellow spotting on green leaf -> disease detected.
      if (lesionRatio >= 0.08) {
        if (lesionRatio > 0.28) {
          return DiseaseDatabase.tomatoLateBlight;
        }
        return DiseaseDatabase.tomatoEarlyBlight;
      }

      if (lesionRatio >= 0.03) {
        return DiseaseDatabase.appleScab;
      }

      return DiseaseDatabase.healthyTomato;
    } catch (_) {
      return DiseaseDatabase.lowConfidence;
    }
  }
}

class AnalysisCancelledException implements Exception {
  const AnalysisCancelledException();
}
