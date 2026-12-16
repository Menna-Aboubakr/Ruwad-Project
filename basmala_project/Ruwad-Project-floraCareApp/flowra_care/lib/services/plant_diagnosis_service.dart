import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../data/disease_database.dart';
import '../models/diagnosis_result.dart';

class PlantDiagnosisService {
  static const String _predictUrl = 'http://127.0.0.1:8000/predict';

  /// Analyzes a leaf image by sending it to the local FastAPI EfficientNetB0 backend
  /// and mapping the response into a [PlantDiagnosis] model.
  Future<PlantDiagnosis> analyzeImage(
    LeafImageInput input, {
    void Function(double progress)? onProgress,
    bool Function()? isCancelled,
  }) async {
    onProgress?.call(0.15);
    if (isCancelled?.call() ?? false) {
      throw const AnalysisCancelledException();
    }

    // Built-in sample leaves can still return deterministic database items
    // or call the backend if bytes are present.
    if (input.sampleType != null &&
        (input.bytes == null || input.bytes!.isEmpty)) {
      onProgress?.call(1.0);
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
      onProgress?.call(1.0);
      return DiseaseDatabase.lowConfidence;
    }

    onProgress?.call(0.45);
    if (isCancelled?.call() ?? false) {
      throw const AnalysisCancelledException();
    }

    try {
      final result = await _sendToBackend(
        bytes,
        fileName: _inferFileName(input),
      );

      onProgress?.call(0.9);
      if (isCancelled?.call() ?? false) {
        throw const AnalysisCancelledException();
      }

      final diagnosis = _mapPredictionToDiagnosis(
        rawLabel: result.prediction,
        confidenceValue: result.confidence,
      );

      onProgress?.call(1.0);
      return diagnosis;
    } catch (_) {
      if (isCancelled?.call() ?? false) {
        throw const AnalysisCancelledException();
      }
      onProgress?.call(1.0);
      return DiseaseDatabase.lowConfidence;
    }
  }

  String _inferFileName(LeafImageInput input) {
    final path = input.filePath;
    if (path != null && path.isNotEmpty) {
      final normalized = path.replaceAll('\\', '/');
      final parts = normalized.split('/');
      if (parts.isNotEmpty && parts.last.isNotEmpty) {
        return parts.last;
      }
    }
    return 'leaf.jpg';
  }

  Future<_BackendPrediction> _sendToBackend(
    Uint8List bytes, {
    required String fileName,
  }) async {
    final uri = Uri.parse(_predictUrl);
    final request = http.MultipartRequest('POST', uri);

    request.files.add(
      http.MultipartFile.fromBytes('file', bytes, filename: fileName),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );
    final body = await streamedResponse.stream.bytesToString();

    if (streamedResponse.statusCode != 200) {
      throw Exception('Server error ${streamedResponse.statusCode}: $body');
    }

    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final prediction = (decoded['prediction'] ?? '').toString();
    final confidenceNum = decoded['confidence'];
    final confidence = confidenceNum is num ? confidenceNum.toDouble() : 0.0;

    return _BackendPrediction(prediction: prediction, confidence: confidence);
  }

  PlantDiagnosis _mapPredictionToDiagnosis({
    required String rawLabel,
    required double confidenceValue,
  }) {
    final confidenceInt = confidenceValue.round().clamp(0, 100);
    final normalized = rawLabel.toLowerCase();

    // Match known detailed entries from DiseaseDatabase when applicable.
    if (normalized == 'tomato___early_blight') {
      return _withConfidence(DiseaseDatabase.tomatoEarlyBlight, confidenceInt);
    }
    if (normalized == 'tomato___late_blight') {
      return _withConfidence(DiseaseDatabase.tomatoLateBlight, confidenceInt);
    }
    if (normalized == 'tomato___healthy') {
      return _withConfidence(DiseaseDatabase.healthyTomato, confidenceInt);
    }

    // Parse PlantVillage-style labels such as "Potato___Early_blight" or "Pepper,_bell___healthy".
    final parts = rawLabel.split('___');
    final rawPlant = parts.isNotEmpty ? parts.first : rawLabel;
    final rawCondition = parts.length > 1 ? parts.last : '';

    final plantName = _formatLabel(rawPlant);
    final conditionFormatted = _formatLabel(rawCondition);
    final isHealthy = normalized.contains('healthy');

    if (isHealthy) {
      return PlantDiagnosis(
        status: DiagnosisStatus.healthy,
        plantName: plantName,
        confidencePercent: confidenceInt,
        description:
            'No signs of disease were detected on this $plantName leaf ($confidenceValue% confidence).',
      );
    }

    final diseaseName = conditionFormatted.isNotEmpty
        ? conditionFormatted
        : 'Detected Condition';

    return PlantDiagnosis(
      status: DiagnosisStatus.diseased,
      plantName: plantName,
      diseaseName: diseaseName,
      confidencePercent: confidenceInt,
      severity: DiseaseSeverity.moderate,
      description:
          'Detected $diseaseName on $plantName with $confidenceValue% model confidence.',
    );
  }

  PlantDiagnosis _withConfidence(PlantDiagnosis base, int confidencePercent) {
    return PlantDiagnosis(
      status: base.status,
      plantName: base.plantName,
      confidencePercent: confidencePercent,
      diseaseName: base.diseaseName,
      severity: base.severity,
      description: base.description,
      treatmentGuide: base.treatmentGuide,
    );
  }

  String _formatLabel(String text) {
    final cleaned = text
        .replaceAll(',_bell', '')
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return '';

    return cleaned
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}

class _BackendPrediction {
  const _BackendPrediction({
    required this.prediction,
    required this.confidence,
  });

  final String prediction;
  final double confidence;
}

class AnalysisCancelledException implements Exception {
  const AnalysisCancelledException();
}
