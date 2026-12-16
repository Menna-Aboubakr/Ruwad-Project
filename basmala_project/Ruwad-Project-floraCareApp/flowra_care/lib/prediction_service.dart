import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class PredictionResult {
  final int classIndex;
  final String prediction;
  final double confidence;

  PredictionResult({
    required this.classIndex,
    required this.prediction,
    required this.confidence,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      classIndex: json['class_index'] as int,
      prediction: json['prediction'].toString(),
      confidence: (json['confidence'] as num).toDouble(),
    );
  }
}

Future<PredictionResult> predictPlantDisease(XFile imageFile) async {
  final uri = Uri.parse('http://127.0.0.1:8000/predict');
  final request = http.MultipartRequest('POST', uri);

  final bytes = await imageFile.readAsBytes();
  request.files.add(
    http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: imageFile.name.isNotEmpty ? imageFile.name : 'leaf.jpg',
    ),
  );

  final streamedResponse = await request.send();
  final responseBody = await streamedResponse.stream.bytesToString();

  if (streamedResponse.statusCode == 200) {
    final data = jsonDecode(responseBody) as Map<String, dynamic>;
    return PredictionResult.fromJson(data);
  } else {
    throw Exception(
      'فشل التحليل (${streamedResponse.statusCode}): $responseBody',
    );
  }
}
