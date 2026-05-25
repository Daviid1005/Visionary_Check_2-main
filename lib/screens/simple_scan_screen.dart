import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/tts_service.dart';
import '../services/accessibility_service.dart';
import '../services/haptic_feedback_service.dart';
import '../services/denomination_detector_service.dart';
import '../theme/app_theme.dart';

class SimpleScanScreen extends StatefulWidget {
  const SimpleScanScreen({Key? key}) : super(key: key);

  @override
  State<SimpleScanScreen> createState() => _SimpleScanScreenState();
}

class _SimpleScanScreenState extends State<SimpleScanScreen> {
  CameraController? _cameraController;
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();
  final HapticFeedbackService _haptics = HapticFeedbackService();
  final DenominationDetectorService _detector =
  DenominationDetectorService();

  bool _isProcessing = false;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final firstCamera = cameras.first;

      _cameraController = CameraController(
        firstCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController?.initialize();
      if (mounted) setState(() {});

      await _tts.speak(
          'Cámara lista. Posiciona el billete en el centro y toca capturar.');
    } catch (e) {
      print('Error inicializando cámara: $e');
      await _tts.speak('Error al inicializar la cámara');
    }
  }

  Future<void> _captureAndAnalyze() async {
    if (_isProcessing || _cameraController == null) return;

    setState(() => _isProcessing = true);
    await _haptics.doubleTap();

    try {
      final image = await _cameraController!.takePicture();
      final imageFile = File(image.path);

      // Detectar denominación
      final result = await _detector.detectDenomination(imageFile);

      setState(() => _result = result);

      // Anunciar resultado
      await _haptics.success();
      await _tts.speak(result['message']);
    } catch (e) {
      await _haptics.error();
      await _tts.speak('Error capturando: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return Scaffold(
        appBar: CustomAppBar(
          title: 'Escanear Billete',
          showBackButton: true,
          onBackPressed: () => Navigator.pop(context),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: CustomAppBar(
        title: 'Escanear Billete',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Stack(
        children: [
          // ── Vista de cámara ────────────────────────────────────────
          CameraPreview(_cameraController!),

          // ── Overlay con guía ────────────────────────────────────────
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Marco de guía
                Expanded(
                  child: Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: 280,
                      height: 170,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppTheme.accent.withOpacity(0.8),
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.crop_landscape,
                            color: AppTheme.accent.withOpacity(0.6),
                            size: 40,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Posiciona el billete',
                            style: TextStyle(
                              color: AppTheme.accent.withOpacity(0.8),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Resultado si está disponible ─────────────────────
                if (_result != null)
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _result!['authentic'] == true
                          ? AppTheme.success.withOpacity(0.9)
                          : AppTheme.error.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _result!['denomination'] ?? 'UNKNOWN',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Confianza: ${(_result!['confidence'] * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _result!['message'] ?? '',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                // ── Controles inferiores ────────────────────────────
                  SafeArea(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.3),
                            Colors.black.withOpacity(0.8),
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AccessibleWidget(
                            description:
                            'Botón capturar. Toca para analizar el billete.',
                            onActivate: _captureAndAnalyze,
                            child: Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.primary,
                                border: Border.all(
                                  color: AppTheme.textOnPrimary,
                                  width: 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primary.withOpacity(0.5),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: _isProcessing
                                  ? const SizedBox(
                                width: 50,
                                height: 50,
                                child: CircularProgressIndicator(
                                  valueColor:
                                  AlwaysStoppedAnimation<Color>(
                                    AppTheme.textOnPrimary,
                                  ),
                                  strokeWidth: 3,
                                ),
                              )
                                  : const Icon(
                                Icons.camera_alt,
                                color: AppTheme.textOnPrimary,
                                size: 32,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Toca dos veces para capturar',
                            style: TextStyle(
                              color: AppTheme.textOnPrimary.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}