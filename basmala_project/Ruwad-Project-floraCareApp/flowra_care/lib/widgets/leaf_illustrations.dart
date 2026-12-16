import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/diagnosis_result.dart';
import '../theme/app_theme.dart';

/// Displays either a real captured/picked image or one of the crisp vector leaf
/// illustrations matching the PlantCare AI design screens.
class LeafImageView extends StatelessWidget {
  const LeafImageView({
    super.key,
    required this.input,
    this.borderRadius = 24,
    this.blurIfLowConfidence = false,
  });

  final LeafImageInput input;
  final double borderRadius;
  final bool blurIfLowConfidence;

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (input.bytes != null) {
      content = Image.memory(
        input.bytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (input.filePath != null && input.filePath!.isNotEmpty) {
      content = Image.file(
        File(input.filePath!),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else {
      final sample = input.sampleType ?? SampleLeafType.earlyBlight;
      content = Container(
        color: sample == SampleLeafType.blurry
            ? const Color(0xFFD5DED7)
            : AppColors.softMint,
        child: CustomPaint(
          painter: _SampleLeafPainter(sampleType: sample),
          size: Size.infinite,
        ),
      );
    }

    if (blurIfLowConfidence && input.sampleType == SampleLeafType.blurry) {
      content = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: content,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: content,
    );
  }
}

/// Splash screen leaf icon inside the rounded mint square.
class SplashLeafBadge extends StatelessWidget {
  const SplashLeafBadge({super.key, this.size = 112});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.splashMint,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: CustomPaint(
        painter: _SimpleLeafIconPainter(color: AppColors.primaryGreen),
      ),
    );
  }
}

/// Small header leaf badge used on the Home screen.
class HeaderLeafBadge extends StatelessWidget {
  const HeaderLeafBadge({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.softMint,
        borderRadius: BorderRadius.circular(11),
      ),
      child: CustomPaint(
        painter: _SimpleLeafIconPainter(color: AppColors.primaryGreen),
      ),
    );
  }
}

/// Bottom sprout illustration on the Splash screen.
class SplashSproutIllustration extends StatelessWidget {
  const SplashSproutIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 92,
      child: CustomPaint(painter: _SproutPainter()),
    );
  }
}

/// Home screen hero card illustration (leaf with veins + scan corner brackets).
class HomeLeafHeroCard extends StatelessWidget {
  const HomeLeafHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 256,
      decoration: BoxDecoration(
        color: AppColors.softMint,
        borderRadius: BorderRadius.circular(28),
      ),
      child: CustomPaint(
        painter: _HomeHeroLeafPainter(),
      ),
    );
  }
}

/// Camera viewfinder fallback guide leaf when hardware camera is unavailable.
class CameraGuideLeafOverlay extends StatelessWidget {
  const CameraGuideLeafOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SampleLeafPainter(
        sampleType: SampleLeafType.earlyBlight,
        isCameraGuide: true,
      ),
      size: Size.infinite,
    );
  }
}

class _SimpleLeafIconPainter extends CustomPainter {
  _SimpleLeafIconPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(w * 0.28, h * 0.72)
      ..quadraticBezierTo(w * 0.24, h * 0.30, w * 0.74, h * 0.26)
      ..quadraticBezierTo(w * 0.72, h * 0.74, w * 0.28, h * 0.72)
      ..close();

    canvas.drawPath(path, paint);

    final veinPaint = Paint()
      ..color = AppColors.splashMint
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, w * 0.045)
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.26, h * 0.74),
      Offset(w * 0.60, h * 0.40),
      veinPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SimpleLeafIconPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _SproutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Ground line
    final groundPaint = Paint()
      ..color = AppColors.primaryGreen
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.12, h * 0.90),
      Offset(w * 0.88, h * 0.90),
      groundPaint,
    );

    // Stem
    final stemPaint = Paint()
      ..color = AppColors.splashMint
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.50, h * 0.90),
      Offset(w * 0.50, h * 0.26),
      stemPaint,
    );

    // Left leaf (green)
    final leftLeaf = Path()
      ..moveTo(w * 0.50, h * 0.58)
      ..quadraticBezierTo(w * 0.28, h * 0.58, w * 0.27, h * 0.24)
      ..quadraticBezierTo(w * 0.48, h * 0.26, w * 0.50, h * 0.58)
      ..close();
    canvas.drawPath(leftLeaf, Paint()..color = AppColors.primaryGreen);

    // Right leaf (mint)
    final rightLeaf = Path()
      ..moveTo(w * 0.50, h * 0.40)
      ..quadraticBezierTo(w * 0.52, h * 0.08, w * 0.74, h * 0.06)
      ..quadraticBezierTo(w * 0.73, h * 0.40, w * 0.50, h * 0.40)
      ..close();
    canvas.drawPath(rightLeaf, Paint()..color = AppColors.splashMint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HomeHeroLeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Leaf body
    final leafPath = Path()
      ..moveTo(w * 0.34, h * 0.76)
      ..quadraticBezierTo(w * 0.30, h * 0.30, w * 0.68, h * 0.22)
      ..quadraticBezierTo(w * 0.70, h * 0.68, w * 0.34, h * 0.76)
      ..close();

    canvas.drawPath(leafPath, Paint()..color = AppColors.primaryGreen);

    // Veins
    final veinPaint = Paint()
      ..color = AppColors.softMint
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.33, h * 0.77),
      Offset(w * 0.58, h * 0.36),
      veinPaint,
    );
    canvas.drawLine(
      Offset(w * 0.43, h * 0.61),
      Offset(w * 0.41, h * 0.45),
      veinPaint..strokeWidth = 3.0,
    );
    canvas.drawLine(
      Offset(w * 0.51, h * 0.48),
      Offset(w * 0.49, h * 0.35),
      veinPaint,
    );
    canvas.drawLine(
      Offset(w * 0.45, h * 0.58),
      Offset(w * 0.57, h * 0.57),
      veinPaint,
    );
    canvas.drawLine(
      Offset(w * 0.52, h * 0.46),
      Offset(w * 0.62, h * 0.45),
      veinPaint,
    );

    // Scan brackets (top-left and bottom-right)
    final bracketPaint = Paint()
      ..color = AppColors.darkText
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final tl = Path()
      ..moveTo(w * 0.28, h * 0.30)
      ..lineTo(w * 0.28, h * 0.19)
      ..lineTo(w * 0.37, h * 0.19);
    canvas.drawPath(tl, bracketPaint);

    final br = Path()
      ..moveTo(w * 0.72, h * 0.68)
      ..lineTo(w * 0.72, h * 0.79)
      ..lineTo(w * 0.63, h * 0.79);
    canvas.drawPath(br, bracketPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SampleLeafPainter extends CustomPainter {
  _SampleLeafPainter({
    required this.sampleType,
    this.isCameraGuide = false,
  });

  final SampleLeafType sampleType;
  final bool isCameraGuide;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final leafColor = isCameraGuide
        ? const Color(0xFF437D47)
        : sampleType == SampleLeafType.blurry
            ? const Color(0xFF53745B)
            : AppColors.primaryGreen;

    final leafPath = Path()
      ..moveTo(w * 0.27, h * 0.76)
      ..quadraticBezierTo(w * 0.22, h * 0.30, w * 0.74, h * 0.21)
      ..quadraticBezierTo(w * 0.77, h * 0.70, w * 0.27, h * 0.76)
      ..close();
    canvas.drawPath(leafPath, Paint()..color = leafColor);

    if (sampleType == SampleLeafType.blurry) {
      return;
    }

    // Stem + midrib
    final stemPaint = Paint()
      ..color = isCameraGuide
          ? const Color(0xFF9AC99B)
          : const Color(0xFFA2D5A5)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.20, h * 0.85),
      Offset(w * 0.65, h * 0.36),
      stemPaint,
    );

    if (sampleType == SampleLeafType.earlyBlight) {
      _drawSpot(canvas, Offset(w * 0.44, h * 0.54), w * 0.056, isCameraGuide);
      _drawSpot(canvas, Offset(w * 0.59, h * 0.41), w * 0.038, isCameraGuide);
      _drawSpot(canvas, Offset(w * 0.52, h * 0.66), w * 0.032, isCameraGuide);
    }
  }

  void _drawSpot(Canvas canvas, Offset center, double radius, bool cameraGuide) {
    if (!cameraGuide) {
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = const Color(0xFFCFA038),
      );
      canvas.drawCircle(
        center,
        radius * 0.66,
        Paint()..color = const Color(0xFF6B4628),
      );
    } else {
      canvas.drawCircle(
        center,
        radius * 0.72,
        Paint()..color = const Color(0xFF6B4628),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SampleLeafPainter oldDelegate) {
    return oldDelegate.sampleType != sampleType ||
        oldDelegate.isCameraGuide != isCameraGuide;
  }
}
