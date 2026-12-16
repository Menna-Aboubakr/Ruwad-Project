import '../models/diagnosis_result.dart';

class DiseaseDatabase {
  DiseaseDatabase._();

  static const PlantDiagnosis tomatoEarlyBlight = PlantDiagnosis(
    status: DiagnosisStatus.diseased,
    plantName: 'Tomato',
    diseaseName: 'Early Blight',
    confidencePercent: 94,
    severity: DiseaseSeverity.moderate,
    description:
        'A fungal disease that causes brown spots with ring patterns and yellowing, usually starting on older leaves.',
    treatmentGuide: TreatmentGuide(
      fullTitle: 'Tomato Early Blight',
      summary:
          'Alternaria solani fungal infection affecting foliage, stems, and fruit. Verified horticultural guidance for home and small-scale growers.',
      sourceName: 'UC IPM Plant Pathology',
      reviewedDate: 'Mar 2026',
      treatmentSuggestions: [
        'Remove and bag affected leaves.',
        'If it keeps spreading, use a fungicide approved locally for tomato early blight.',
        'Follow the product label for dose and timing.',
      ],
      recommendedPlantCare: [
        'Water at the base and keep leaves dry.',
        'Space and support plants so air can move.',
        'Keep nutrition balanced.',
      ],
      preventionTips: [
        'Rotate crops each season.',
        'Mulch to reduce soil splash.',
        'Clear plant debris after harvest.',
        'Choose healthy seedlings or resistant varieties.',
      ],
      safeHandling: [
        'Wear gloves and wash hands afterwards.',
        'Clean tools between plants.',
        'Wear the protection listed on any product label.',
        'Keep children and pets away from treated plants as the label directs.',
      ],
      whenToConsultSpecialist: [
        'Symptoms spread despite treatment.',
        'Many plants or a whole crop are affected.',
        'You are unsure of the diagnosis or which product is safe.',
      ],
    ),
  );

  static const PlantDiagnosis tomatoLateBlight = PlantDiagnosis(
    status: DiagnosisStatus.diseased,
    plantName: 'Tomato',
    diseaseName: 'Late Blight',
    confidencePercent: 89,
    severity: DiseaseSeverity.severe,
    description:
        'A fast-spreading water mold disease causing dark, water-soaked lesions on leaves and stems, often with white fungal growth underneath.',
    treatmentGuide: TreatmentGuide(
      fullTitle: 'Tomato Late Blight',
      summary:
          'Phytophthora infestans oomycete infection that spreads rapidly in cool, wet weather. Prompt containment helps protect nearby plants.',
      sourceName: 'Cornell Vegetable MD',
      reviewedDate: 'Feb 2026',
      treatmentSuggestions: [
        'Remove and seal severely infected leaves or whole plants immediately; do not compost.',
        'Apply a locally approved copper or bio-fungicide preventively to remaining healthy foliage.',
        'Follow all label intervals, especially before harvest.',
      ],
      recommendedPlantCare: [
        'Avoid overhead irrigation and water only in the morning at the root zone.',
        'Prune lower suckers to improve airflow through the canopy.',
        'Monitor neighboring tomato and potato plants daily.',
      ],
      preventionTips: [
        'Plant certified disease-free transplants and resistant cultivars.',
        'Avoid planting tomatoes near potatoes or in poorly drained soil.',
        'Destroy all infected crop residue at the end of the season.',
      ],
      safeHandling: [
        'Wear disposable gloves when handling infected foliage.',
        'Disinfect pruning shears with 70% isopropyl alcohol between cuts.',
        'Wash hands and change clothes before touching healthy plants.',
      ],
      whenToConsultSpecialist: [
        'Dark stem lesions appear on multiple plants.',
        'Weather remains cool and wet with rapid spread.',
        'You need local agricultural extension confirmation.',
      ],
    ),
  );

  static const PlantDiagnosis appleScab = PlantDiagnosis(
    status: DiagnosisStatus.diseased,
    plantName: 'Apple',
    diseaseName: 'Apple Scab',
    confidencePercent: 91,
    severity: DiseaseSeverity.mild,
    description:
        'A common fungal infection creating olive-green to dark brown velvety spots on leaves, which may cause premature leaf drop.',
    treatmentGuide: TreatmentGuide(
      fullTitle: 'Apple Scab',
      summary:
          'Venturia inaequalis fungal disease common in spring moisture. Early leaf management limits fruit scarring.',
      sourceName: 'PSU Extension Fruit Guide',
      reviewedDate: 'Jan 2026',
      treatmentSuggestions: [
        'Rake and dispose of fallen infected leaves to reduce spore carryover.',
        'Use an approved orchard fungicide during wet spring bud-break if infection persists.',
        'Follow label instructions for tree fruit safety intervals.',
      ],
      recommendedPlantCare: [
        'Prune the tree canopy annually to open up airflow and sunlight.',
        'Water at the root zone rather than wetting foliage.',
        'Maintain balanced soil fertility without excessive nitrogen.',
      ],
      preventionTips: [
        'Select scab-resistant apple varieties when planting new trees.',
        'Remove fallen leaf litter every autumn.',
        'Apply organic mulch around the drip line.',
      ],
      safeHandling: [
        'Wear protective gloves and eye protection when spraying.',
        'Avoid spraying on windy days or near pollinators in bloom.',
        'Keep pets and children out of treated areas until dry.',
      ],
      whenToConsultSpecialist: [
        'More than 30% of the canopy shows defoliation.',
        'Young fruit develops cracked or corky lesions.',
        'You are uncertain about local spray schedules.',
      ],
    ),
  );

  static const PlantDiagnosis healthyTomato = PlantDiagnosis(
    status: DiagnosisStatus.healthy,
    plantName: 'Tomato',
    confidencePercent: 97,
    description:
        'No signs of a recognized disease were found on this leaf. Keep watering at the base, give it good light and check it regularly.',
  );

  static const PlantDiagnosis lowConfidence = PlantDiagnosis(
    status: DiagnosisStatus.lowConfidence,
    plantName: 'Unknown',
    confidencePercent: 41,
  );
}
