import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/diagnosis_result.dart';
import '../theme/app_theme.dart';
import '../widgets/leaf_illustrations.dart';
import 'camera_screen.dart';
import 'image_preview_screen.dart';
import 'treatment_screen.dart';

class DiagnosisResultScreen extends StatelessWidget {
  const DiagnosisResultScreen({
    super.key,
    required this.imageInput,
    required this.diagnosis,
  });

  final LeafImageInput imageInput;
  final PlantDiagnosis diagnosis;

  void _goHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _uploadAnother(BuildContext context) async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 90,
    );
    if (file == null || !context.mounted) return;
    final bytes = await file.readAsBytes();
    if (!context.mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ImagePreviewScreen(
          imageInput: LeafImageInput(filePath: file.path, bytes: bytes),
        ),
      ),
    );
  }

  void _retakeWithCamera(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const CameraScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Diagnosis Result',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (diagnosis.status == DiagnosisStatus.diseased)
                    TextButton(
                      onPressed: () => _goHome(context),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'New scan',
                        style: TextStyle(
                          color: AppColors.primaryGreen,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 224,
                width: double.infinity,
                child: LeafImageView(
                  input: imageInput,
                  borderRadius: 24,
                  blurIfLowConfidence:
                      diagnosis.status == DiagnosisStatus.lowConfidence,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: _buildStatusBody(context),
                ),
              ),
              const SizedBox(height: 12),
              _buildBottomActions(context),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBody(BuildContext context) {
    switch (diagnosis.status) {
      case DiagnosisStatus.diseased:
        return _DiseasedBody(diagnosis: diagnosis);
      case DiagnosisStatus.healthy:
        return _HealthyBody(diagnosis: diagnosis);
      case DiagnosisStatus.lowConfidence:
        return _LowConfidenceBody(diagnosis: diagnosis);
    }
  }

  Widget _buildBottomActions(BuildContext context) {
    switch (diagnosis.status) {
      case DiagnosisStatus.diseased:
        return ElevatedButton(
          onPressed: diagnosis.treatmentGuide == null
              ? null
              : () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TreatmentScreen(
                        guide: diagnosis.treatmentGuide!,
                      ),
                    ),
                  );
                },
          child: const Text('View Treatment'),
        );
      case DiagnosisStatus.healthy:
        return ElevatedButton(
          onPressed: () => _goHome(context),
          child: const Text('Scan Another Plant'),
        );
      case DiagnosisStatus.lowConfidence:
        return Column(
          children: [
            ElevatedButton(
              onPressed: () => _uploadAnother(context),
              child: const Text('Upload Another Image'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _retakeWithCamera(context),
              child: const Text('Retake with Camera'),
            ),
          ],
        );
    }
  }
}

class _DiseasedBody extends StatelessWidget {
  const _DiseasedBody({required this.diagnosis});

  final PlantDiagnosis diagnosis;

  @override
  Widget build(BuildContext context) {
    final severity = diagnosis.severity ?? DiseaseSeverity.moderate;
    final (severityLabel, severityBg, severityFg) = switch (severity) {
      DiseaseSeverity.mild => ('Mild', AppColors.mildBg, AppColors.mildText),
      DiseaseSeverity.moderate => (
          'Moderate',
          AppColors.moderateBg,
          AppColors.moderateText
        ),
      DiseaseSeverity.severe => (
          'Severe',
          AppColors.severeBg,
          AppColors.severeText
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 15, color: AppColors.mutedText),
                  children: [
                    const TextSpan(text: 'Plant: '),
                    TextSpan(
                      text: diagnosis.plantName,
                      style: const TextStyle(
                        color: AppColors.darkText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                diagnosis.diseaseName ?? 'Unknown Disease',
                style: const TextStyle(
                  color: AppColors.darkText,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'AI confidence',
                    style: TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${diagnosis.confidencePercent}%',
                    style: const TextStyle(
                      color: AppColors.darkText,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: diagnosis.confidencePercent / 100.0,
                  minHeight: 8,
                  color: AppColors.primaryGreen,
                  backgroundColor: AppColors.softMint,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Severity',
                    style: TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 14,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: severityBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      severityLabel,
                      style: TextStyle(
                        color: severityFg,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          diagnosis.description ?? '',
          style: const TextStyle(
            color: AppColors.mutedText,
            fontSize: 15.5,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _HealthyBody extends StatelessWidget {
  const _HealthyBody({required this.diagnosis});

  final PlantDiagnosis diagnosis;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.softMint,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Healthy leaf',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 15, color: AppColors.darkText),
                  children: [
                    const TextSpan(text: 'Plant: '),
                    TextSpan(
                      text: diagnosis.plantName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 15, color: AppColors.darkText),
                  children: [
                    const TextSpan(text: 'AI confidence: '),
                    TextSpan(
                      text: '${diagnosis.confidencePercent}%',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          diagnosis.description ?? '',
          style: const TextStyle(
            color: AppColors.mutedText,
            fontSize: 15.5,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'This result covers only the leaf in the photo.',
          style: TextStyle(
            color: AppColors.mutedText,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _LowConfidenceBody extends StatelessWidget {
  const _LowConfidenceBody({required this.diagnosis});

  final PlantDiagnosis diagnosis;

  static const _tips = [
    'Photograph one leaf, close up',
    'Use bright, even light',
    'Hold still and let the camera focus',
    'Use a plain background',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.warningBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.warningText,
                    size: 28,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'We can’t tell for sure',
                    style: TextStyle(
                      color: AppColors.warningText,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Confidence is too low (${diagnosis.confidencePercent}%) to give a reliable diagnosis, so no treatment is shown.',
                style: const TextStyle(
                  color: AppColors.warningText,
                  fontSize: 14.5,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'For a better photo',
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        for (final tip in _tips)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '•  ',
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Expanded(
                  child: Text(
                    tip,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 15,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
