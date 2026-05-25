import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'dart:io';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/bill_verification_service.dart';
import '../services/haptic_feedback_service.dart';
import '../services/tts_service.dart';
import '../services/accessibility_service.dart';
import '../theme/app_theme.dart';
import '../models/authenticity_result.dart';
import 'advanced_result_screen.dart';

class AdvancedCameraScreen extends StatefulWidget {
  const AdvancedCameraScreen({Key? key}) : super(key: key);

  @override
  State<AdvancedCameraScreen> createState() => _AdvancedCameraScreenState();
}

class _AdvancedCameraScreenState extends State<AdvancedCameraScreen> {
  CameraController? _cameraController;
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();
  final HapticFeedbackService _haptics = HapticFeedbackService();
  final BillVerificationService _verification = BillVerificationService();

  bool _isFlashOn = false;
  bool _isProcessing = false;
  bool _useUltraviolet = false; // Simulación de modo UV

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
          'Cámara inicializada. Posiciona el billete en el centro y toca capturar.');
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

      // Verificar billete
      final result = await _verification.analyzeImage(imageFile);

      if (mounted) {
        await _haptics.success();
        await _tts.speak(
            'Análisis completado. ${result.denomination}. ${result.status}.');

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdvancedResultScreen(result: result),
          ),
        );
      }
    } catch (e) {
      await _haptics.error();
      await _tts.speak('Error capturando imagen: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _toggleFlash() async {
    try {
      if (_isFlashOn) {
        await _cameraController?.setFlashMode(FlashMode.off);
      } else {
        await _cameraController?.setFlashMode(FlashMode.torch);
      }

      setState(() => _isFlashOn = !_isFlashOn);
      await _haptics.tap();
      await _tts.speak('Flash ${_isFlashOn ? 'activado' : 'desactivado'}');
    } catch (e) {
      print('Error toggleando flash: $e');
    }
  }

  void _toggleUltraviolet() {
    setState(() => _useUltraviolet = !_useUltraviolet);
    _haptics.tap();
    _tts.speak(
        'Modo ${_useUltraviolet ? 'ultravioleta' : 'normal'} ${_useUltraviolet ? 'activado' : 'desactivado'}. '
            'Busca elementos que brillen bajo luz negra como filamentos de seguridad.');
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
          title: 'Cámara Avanzada',
          showBackButton: true,
          onBackPressed: () => Navigator.pop(context),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: CustomAppBar(
        title: 'Cámara Avanzada',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Stack(
        children: [
          // ── Vista de cámara ────────────────────────────────────────────
          CameraPreview(_cameraController!),

          // ── Overlay con guía de posicionamiento ─────────────────────────
          Positioned.fill(
            child: Align(
              alignment: Alignment.center,
              child: Container(
                width: 300,
                height: 180,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _useUltraviolet
                        ? Colors.purple.withOpacity(0.8)
                        : AppTheme.accent.withOpacity(0.8),
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.crop_landscape,
                      color: _useUltraviolet
                          ? Colors.purple.withOpacity(0.6)
                          : AppTheme.accent.withOpacity(0.6),
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _useUltraviolet
                          ? 'Modo Ultravioleta\nActivo'
                          : 'Posiciona el billete',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _useUltraviolet
                            ? Colors.purple.withOpacity(0.8)
                            : AppTheme.accent.withOpacity(0.8),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Controles inferiores ────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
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
                  children: [
                    // ── Indicadores de modo ─────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildModeIndicator(
                          icon: Icons.flashlight_on,
                          label: 'Flash',
                          isActive: _isFlashOn,
                          onTap: _toggleFlash,
                        ),
                        _buildModeIndicator(
                          icon: Icons.light_mode,
                          label: 'UV',
                          isActive: _useUltraviolet,
                          onTap: _toggleUltraviolet,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Botón capturar ─────────────────────────────────
                    AccessibleWidget(
                      description: 'Botón capturar. Toca para analizar el billete.',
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
                            valueColor: AlwaysStoppedAnimation<Color>(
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
          ),
        ],
      ),
    );
  }

  Widget _buildModeIndicator({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return AccessibleWidget(
      description: '$label. ${isActive ? 'Activado' : 'Desactivado'}.',
      onActivate: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? AppTheme.success.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.3),
              border: Border.all(
                color: isActive ? AppTheme.success : Colors.grey,
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              color: isActive ? AppTheme.success : Colors.grey,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? AppTheme.success : Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}