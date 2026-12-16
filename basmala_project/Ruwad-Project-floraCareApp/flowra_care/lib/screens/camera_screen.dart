import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../models/diagnosis_result.dart';
import '../theme/app_theme.dart';
import '../widgets/leaf_illustrations.dart';
import 'image_preview_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  bool _isInitializing = true;
  bool _cameraUnavailable = false;
  bool _isCapturing = false;
  SampleLeafType _fallbackSample = SampleLeafType.earlyBlight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _cameraUnavailable = true;
            _isInitializing = false;
          });
        }
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _isInitializing = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _cameraUnavailable = true;
          _isInitializing = false;
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      _controller = null;
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    if (_isCapturing) return;
    setState(() => _isCapturing = true);

    try {
      LeafImageInput input;
      final controller = _controller;
      if (controller != null && controller.value.isInitialized) {
        final XFile photo = await controller.takePicture();
        final bytes = await photo.readAsBytes();
        input = LeafImageInput(filePath: photo.path, bytes: bytes);
      } else {
        input = LeafImageInput(sampleType: _fallbackSample);
      }

      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ImagePreviewScreen(imageInput: input),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not capture photo: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCapturing = false);
      }
    }
  }

  void _cycleSample() {
    setState(() {
      const values = SampleLeafType.values;
      _fallbackSample = values[(_fallbackSample.index + 1) % values.length];
    });
  }

  String get _sampleLabel {
    switch (_fallbackSample) {
      case SampleLeafType.earlyBlight:
        return 'Sample: Early Blight';
      case SampleLeafType.healthy:
        return 'Sample: Healthy Leaf';
      case SampleLeafType.blurry:
        return 'Sample: Blurry Leaf';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cameraBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Scan Leaf',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 72),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.cameraFrameBg,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (_controller != null && _controller!.value.isInitialized)
                          FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: _controller!.value.previewSize?.height ?? 1,
                              height: _controller!.value.previewSize?.width ?? 1,
                              child: CameraPreview(_controller!),
                            ),
                          )
                        else if (_isInitializing)
                          const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.softMint,
                            ),
                          )
                        else
                          const CameraGuideLeafOverlay(),
                        const CustomPaint(
                          painter: _CornerBracketsPainter(),
                        ),
                        if (_cameraUnavailable)
                          Positioned(
                            bottom: 14,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: GestureDetector(
                                onTap: _cycleSample,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '$_sampleLabel (tap to switch)',
                                    style: const TextStyle(
                                      color: AppColors.softMint,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.cameraHintBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Center one leaf in the frame.\nUse good light and hold steady.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              GestureDetector(
                onTap: _isCapturing ? null : _capture,
                child: AnimatedScale(
                  scale: _isCapturing ? 0.92 : 1.0,
                  duration: const Duration(milliseconds: 120),
                  child: Container(
                    width: 78,
                    height: 78,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerBracketsPainter extends CustomPainter {
  const _CornerBracketsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.softMint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    const inset = 28.0;
    const len = 42.0;
    const r = 16.0;

    // Top-left
    final tl = Path()
      ..moveTo(inset, inset + len)
      ..lineTo(inset, inset + r)
      ..quadraticBezierTo(inset, inset, inset + r, inset)
      ..lineTo(inset + len, inset);
    canvas.drawPath(tl, paint);

    // Top-right
    final tr = Path()
      ..moveTo(size.width - inset - len, inset)
      ..lineTo(size.width - inset - r, inset)
      ..quadraticBezierTo(size.width - inset, inset, size.width - inset, inset + r)
      ..lineTo(size.width - inset, inset + len);
    canvas.drawPath(tr, paint);

    // Bottom-left
    final bl = Path()
      ..moveTo(inset, size.height - inset - len)
      ..lineTo(inset, size.height - inset - r)
      ..quadraticBezierTo(inset, size.height - inset, inset + r, size.height - inset)
      ..lineTo(inset + len, size.height - inset);
    canvas.drawPath(bl, paint);

    // Bottom-right
    final br = Path()
      ..moveTo(size.width - inset - len, size.height - inset)
      ..lineTo(size.width - inset - r, size.height - inset)
      ..quadraticBezierTo(
          size.width - inset, size.height - inset, size.width - inset, size.height - inset - r)
      ..lineTo(size.width - inset, size.height - inset - len);
    canvas.drawPath(br, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
