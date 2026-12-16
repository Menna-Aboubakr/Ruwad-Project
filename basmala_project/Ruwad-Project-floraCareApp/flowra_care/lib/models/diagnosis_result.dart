import 'dart:typed_data';

enum DiagnosisStatus {
  diseased,
  healthy,
  lowConfidence,
}

enum DiseaseSeverity {
  mild,
  moderate,
  severe,
}

enum SampleLeafType {
  earlyBlight,
  healthy,
  blurry,
}

class LeafImageInput {
  const LeafImageInput({
    this.filePath,
    this.bytes,
    this.sampleType,
  });

  final String? filePath;
  final Uint8List? bytes;
  final SampleLeafType? sampleType;

  bool get isSample => sampleType != null;
}

class TreatmentGuide {
  const TreatmentGuide({
    required this.fullTitle,
    required this.summary,
    required this.sourceName,
    required this.reviewedDate,
    required this.treatmentSuggestions,
    required this.recommendedPlantCare,
    required this.preventionTips,
    required this.safeHandling,
    required this.whenToConsultSpecialist,
  });

  final String fullTitle;
  final String summary;
  final String sourceName;
  final String reviewedDate;
  final List<String> treatmentSuggestions;
  final List<String> recommendedPlantCare;
  final List<String> preventionTips;
  final List<String> safeHandling;
  final List<String> whenToConsultSpecialist;
}

class PlantDiagnosis {
  const PlantDiagnosis({
    required this.status,
    required this.plantName,
    required this.confidencePercent,
    this.diseaseName,
    this.severity,
    this.description,
    this.treatmentGuide,
  });

  final DiagnosisStatus status;
  final String plantName;
  final int confidencePercent;
  final String? diseaseName;
  final DiseaseSeverity? severity;
  final String? description;
  final TreatmentGuide? treatmentGuide;
}
