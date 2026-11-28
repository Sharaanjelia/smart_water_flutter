import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/providers/meter_provider.dart';

class ScanningMeterScreen extends StatefulWidget {
  const ScanningMeterScreen({super.key});

  @override
  State<ScanningMeterScreen> createState() => _ScanningMeterScreenState();
}

class _ScanningMeterScreenState extends State<ScanningMeterScreen>
    with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  bool _isFlashOn = false;
  bool _useSimulation = false;

  late AnimationController _laserController;
  late Animation<double> _laserAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimation();
    _initCamera();
  }

  void _initAnimation() {
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _laserAnimation = Tween<double>(begin: -40, end: 40).animate(
      CurvedAnimation(parent: _laserController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(
          cameras.first,
          ResolutionPreset.high,
          enableAudio: false,
        );
        await _cameraController!.initialize();
        if (mounted) setState(() => _isCameraInitialized = true);
      } else {
        if (mounted) setState(() => _useSimulation = true);
      }
    } catch (_) {
      if (mounted) setState(() => _useSimulation = true);
    }
  }

  @override
  void dispose() {
    _laserController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || !_isCameraInitialized) return;
    setState(() => _isFlashOn = !_isFlashOn);
    await _cameraController!.setFlashMode(
      _isFlashOn ? FlashMode.torch : FlashMode.off,
    );
  }

  Future<void> _captureAndProcess() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    final meterProvider = context.read<MeterProvider>();
    String detectedDigits = '01019';
    String photoPath = '';

    if (_isCameraInitialized && _cameraController != null && !_useSimulation) {
      try {
        final image = await _cameraController!.takePicture();
        photoPath = image.path;

        // Proses OCR menggunakan Google ML Kit
        final inputImage = InputImage.fromFilePath(photoPath);
        final textRecognizer = TextRecognizer(
          script: TextRecognitionScript.latin,
        );
        final RecognizedText recognizedText = await textRecognizer.processImage(
          inputImage,
        );
        await textRecognizer.close();

        // Cari string angka 4-6 digit
        final regex = RegExp(r'\b\d{4,6}\b');
        for (TextBlock block in recognizedText.blocks) {
          final match = regex.firstMatch(block.text);
          if (match != null) {
            detectedDigits = match.group(0)!;
            break;
          }
        }
      } catch (e) {
        // Fallback jika pemindaian OCR terhambat
        detectedDigits = '01019';
      }
    } else {
      // Mode Simulasi
      await Future.delayed(const Duration(milliseconds: 1000));
      detectedDigits = '01019';
    }

    meterProvider.setCapturedPhotoPath(photoPath);
    meterProvider.updateScannedValue(detectedDigits);

    if (mounted) {
      setState(() => _isProcessing = false);
      Navigator.pushReplacementNamed(context, AppRoutes.meterResult);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Camera Preview or Simulation Background
            if (_isCameraInitialized &&
                _cameraController != null &&
                !_useSimulation)
              Positioned.fill(child: CameraPreview(_cameraController!))
            else
              Positioned.fill(
                child: Container(
                  color: const Color(0xFF0F172A),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.camera_alt_outlined,
                          size: 64,
                          color: Colors.white24,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Mode Simulasi Pemindai Meter Aktif',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // 2. Viewfinder Reticle & Laser Sweep Overlay
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Kotak Target Reticle
                      Container(
                        width: 280,
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.cyan, width: 2),
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.black.withOpacity(0.2),
                        ),
                      ),
                      // Garis Laser Animasi
                      AnimatedBuilder(
                        animation: _laserAnimation,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(0, _laserAnimation.value),
                            child: Container(
                              width: 270,
                              height: 2,
                              decoration: const BoxDecoration(
                                color: Color(0xFFEF4444),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFFEF4444),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Posisikan 5 angka odometer tepat di dalam kotak',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),

            // 3. Top Action Bar
            Positioned(
              top: 10,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const Text(
                    'Pindai Odometer Meter Air',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: _toggleFlash,
                    icon: Icon(
                      _isFlashOn
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      color: _isFlashOn ? Colors.amber : Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // 4. Bottom Controls (Shutter Button)
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _isProcessing ? null : _captureAndProcess,
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        color: _isProcessing ? Colors.grey : AppColors.primary,
                      ),
                      child: _isProcessing
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Icon(
                              Icons.camera_rounded,
                              color: Colors.white,
                              size: 38,
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextButton.icon(
                    onPressed: () {
                      setState(() => _useSimulation = !_useSimulation);
                    },
                    icon: Icon(
                      _useSimulation
                          ? Icons.videocam_rounded
                          : Icons.bolt_rounded,
                      color: Colors.white70,
                      size: 16,
                    ),
                    label: Text(
                      _useSimulation
                          ? 'Beralih ke Kamera Asli'
                          : 'Gunakan Mode Simulasi Cepat',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
