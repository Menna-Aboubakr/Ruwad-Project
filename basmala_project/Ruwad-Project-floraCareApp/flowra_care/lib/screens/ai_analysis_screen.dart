import 'package:flutter/material.dart';

import '../models/diagnosis_result.dart';
import '../services/plant_diagnosis_service.dart';
import '../theme/app_theme.dart';
import '../widgets/leaf_illustrations.dart';
import 'diagnosis_result_screen.dart';

class AiAnalysisScreen extends StatefulWidget {
  const AiAnalysisScreen({super.key, required this.imageInput});

  final LeafImageInput imageInput;

  @override
  State<AiAnalysisScreen> createState() => _AiAnalysisScreenState();
}

class _AiAnalysisScreenState extends State<AiAnalysisScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;
  final PlantDiagnosisService _diagnosisService = PlantDiagnosisService();

  double _progress = 0.05;
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _startAnalysis();
  }

  Future<void> _startAnalysis() async {
    try {
      final result = await _diagnosisService.analyzeImage(
        widget.imageInput,
        onProgress: (value) {
          if (mounted) {
            setState(() => _progress = value);
          }
        },
        isCancelled: () => _cancelled || !mounted,
      );

      if (!mounted || _cancelled) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DiagnosisResultScreen(
            imageInput: widget.imageInput,
            diagnosis: result,
          ),
        ),
      );
    } on AnalysisCancelledException {
      // User cancelled; screen already popping.
    } catch (e) {
      debugPrint('Analysis error: $e');
    }
  }

  void _cancel() {
    _cancelled = true;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _cancelled = true;
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 40).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 320),
                          child: AspectRatio(
                            aspectRatio: 1.15,
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.softMint,
                                borderRadius: BorderRadius.circular(28),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(28),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    LeafImageView(
                                      input: widget.imageInput,
                                      borderRadius: 28,
                                    ),
                                    AnimatedBuilder(
                                      animation: _scanController,
                                      builder: (context, _) {
                                        return LayoutBuilder(
                                          builder: (context, boxConstraints) {
                                            final top =
                                                boxConstraints.maxHeight *
                                                (0.14 +
                                                    0.72 *
                                                        _scanController.value);
                                            return Stack(
                                              children: [
                                                Positioned(
                                                  left: 0,
                                                  right: 0,
                                                  top: top - 28,
                                                  child: Container(
                                                    height: 56,
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                        colors: [
                                                          Colors.white
                                                              .withValues(
                                                                alpha: 0,
                                                              ),
                                                          Colors.white
                                                              .withValues(
                                                                alpha: 0.45,
                                                              ),
                                                          Colors.white
                                                              .withValues(
                                                                alpha: 0,
                                                              ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Positioned(
                                                  left: 16,
                                                  right: 16,
                                                  top: top,
                                                  child: Container(
                                                    height: 3.5,
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Colors.white
                                                              .withValues(
                                                                alpha: 0.9,
                                                              ),
                                                          blurRadius: 12,
                                                          spreadRadius: 2,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        const SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            strokeWidth: 4.5,
                            color: AppColors.primaryGreen,
                            backgroundColor: AppColors.softMint,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'AI is analyzing your plant...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.darkText,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _progress,
                            minHeight: 8,
                            color: AppColors.primaryGreen,
                            backgroundColor: AppColors.softMint,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Uploading image, then identifying the plant and\nchecking for disease.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.mutedText,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 8),
                      child: TextButton(
                        onPressed: _cancel,
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: AppColors.darkText,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
