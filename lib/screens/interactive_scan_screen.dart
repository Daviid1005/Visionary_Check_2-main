import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/tts_service.dart';
import '../services/accessibility_service.dart';
import '../services/haptic_feedback_service.dart';
import '../services/ocr_service.dart';
import '../services/advanced_vision_service.dart';
import '../theme/app_theme.dart';
import '../models/bill_scan_analysis.dart';
import 'detailed_scan_result_screen.dart';

class InteractiveScanScreen extends StatefulWidget {
  const InteractiveScanScreen({Key? key}) : super(key: key);

  @override
  State<InteractiveScanScreen> createState() => _InteractiveScanScreenState();
}

class _InteractiveScanScreenState extends State<InteractiveScanScreen> {
  CameraController? _cameraController;
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();
  final HapticFeedbackService _haptics = HapticFeedbackService();
  final OCRService _ocrService = OCRService();
  final AdvancedVisionService _visionService = AdvancedVisionService();

  int _currentStep = 0; // 0: Normal, 1: Zoom, 2: Flash, 3: Backlight
  bool _isFlashOn = false;
  bool _isBacklightMode = false;
  double _zoomLevel = 1.0;
  bool _isProcessing = false;

  final List<ScanStep> _scanSteps = [
    ScanStep(
      title: 'Modo Normal',
      description: 'Vista general del billete',
      icon: Icons.camera_alt,
      tips: [
        'Enfoca el billete completo',
        'Asegúrate de capturar toda la superficie',
      ],
    ),
    ScanStep(
      title: 'Zoom + Microimpresiones',
      description: 'Detecta textos pequeños',
      icon: Icons.zoom_in,
      tips: [
        'Usa el zoom máximo',
        'Busca textos diminutos como "USA"',
        'Los auténticos se ven nítidos',
      ],
    ),
    ScanStep(
      title: 'Con Linterna',
      description: 'Ilumina detalles de seguridad',
      icon: Icons.flashlight_on,
      tips: [
        'Enciende la linterna del teléfono',
        'Busca filamentos de seguridad',
        'Ilumina desde diferentes ángulos',
      ],
    ),
    ScanStep(
      title: 'Contraluz',
      description: 'Detecta marca de agua y hilo',
      icon: Icons.light_mode,
      tips: [
        'Coloca linterna detrás del billete',
        'Busca la marca de agua',
        'Verás el hilo de seguridad incrustado',
      ],
    ),
  ];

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
          'Escaneo interactivo. Paso ${_currentStep + 1} de ${_scanSteps.length}. ${_scanSteps[_currentStep].description}');
    } catch (e) {
      print('Error inicializando cámara: $e');
      await _tts.speak('Error al inicializar la cámara');
    }
  }

  Future<void> _captureStep() async {
    if (_isProcessing || _cameraController == null) return;

    setState(() => _isProcessing = true);
    await _haptics.doubleTap();

    try {
      final image = await _cameraController!.takePicture();
      final imageFile = File(image.path);

      // Detectar número de serie
      final serialNumber = await _ocrService.detectSerialNumber(imageFile);

      // Detectar denominación (simplificado)
      final billType = _detectDenominationType(serialNumber);

      // Análisis detallado
      final analysis = await _visionService.analyzeBillSecurity(
        imageFile,
        billType,
        serialNumber,
      );

      if (mounted) {
        if (_currentStep < _scanSteps.length - 1) {
          // Siguiente paso
          setState(() => _currentStep++);
          await _haptics.success();
          await _tts.speak(
              'Paso completado. Siguiente: ${_scanSteps[_currentStep].description}');
        } else {
          // Análisis completado
          await _haptics.success();
          await _tts.speak('Análisis completo. Mostrando resultados detallados.');

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  DetailedScanResultScreen(analysis: analysis),
            ),
          );
        }
      }
    } catch (e) {
      await _haptics.error();
      await _tts.speak('Error capturando: $e');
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
      await _tts.speak('Linterna ${_isFlashOn ? 'activada' : 'desactivada'}');
    } catch (e) {
      print('Error con flash: $e');
    }
  }

  void _toggleBacklightMode() {
    setState(() => _isBacklightMode = !_isBacklightMode);
    _haptics.tap();
    _tts.speak(
        'Modo contraluz ${_isBacklightMode ? 'activado' : 'desactivado'}. Coloca una linterna detrás del billete.');
  }

  void _increaseZoom() async {
    if (_zoomLevel < 4.0) {
      _zoomLevel += 0.5;
      await _cameraController?.setZoomLevel(_zoomLevel);
      await _haptics.tap();
      await _tts.speak('Zoom: ${(_zoomLevel * 100).toStringAsFixed(0)}%');
      setState(() {});
    }
  }

  void _decreaseZoom() async {
    if (_zoomLevel > 1.0) {
      _zoomLevel -= 0.5;
      await _cameraController?.setZoomLevel(_zoomLevel);
      await _haptics.tap();
      await _tts.speak('Zoom: ${(_zoomLevel * 100).toStringAsFixed(0)}%');
      setState(() {});
    }
  }

  void _skipToNextStep() {
    if (_currentStep < _scanSteps.length - 1) {
      setState(() => _currentStep++);
      _haptics.tap();
      _tts.speak(_scanSteps[_currentStep].description);
    }
  }

  String _detectDenominationType(String serial) {
    // Simplificado - en producción usarías más análisis
    if (serial.isNotEmpty) {
      return '1_USD'; // Default
    }
    return 'UNKNOWN';
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _ocrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return Scaffold(
        appBar: CustomAppBar(
          title: 'Escaneo Interactivo',
          showBackButton: true,
          onBackPressed: () => Navigator.pop(context),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final currentStep = _scanSteps[_currentStep];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: CustomAppBar(
        title: 'Escaneo Interactivo',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Stack(
        children: [
          // ── Vista de cámara ────────────────────────────────────────
          CameraPreview(_cameraController!),

          // ── Overlay de guía ────────────────────────────────────────
          Positioned.fill(
            child: Column(
              children: [
                // Paso actual
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.accent.withOpacity(0.6),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              currentStep.icon,
                              color: AppTheme.accent,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Paso ${_currentStep + 1}/${_scanSteps.length}',
                                    style: TextStyle(
                                      color: AppTheme.accent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    currentStep.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    currentStep.description,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.7),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...currentStep.tips.map((tip) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline,
                                size: 14,
                                color: AppTheme.success,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  tip,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // ── Marco de posicionamiento ────────────────────────
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 280,
                    height: 170,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _isBacklightMode
                            ? Colors.purple.withOpacity(0.8)
                            : AppTheme.accent.withOpacity(0.8),
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const Spacer(),

                // ── Controles inferiores ────────────────────────────
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Zoom slider
                        if (_currentStep == 1)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              children: [
                                AccessibleWidget(
                                  description: 'Disminuir zoom',
                                  onActivate: _decreaseZoom,
                                  child: Icon(
                                    Icons.zoom_out,
                                    color: AppTheme.accent,
                                  ),
                                ),
                                Expanded(
                                  child: Slider(
                                    value: _zoomLevel,
                                    min: 1.0,
                                    max: 4.0,
                                    divisions: 6,
                                    onChanged: (value) async {
                                      _zoomLevel = value;
                                      await _cameraController
                                          ?.setZoomLevel(value);
                                      setState(() {});
                                    },
                                  ),
                                ),
                                AccessibleWidget(
                                  description: 'Aumentar zoom',
                                  onActivate: _increaseZoom,
                                  child: Icon(
                                    Icons.zoom_in,
                                    color: AppTheme.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Controles de modo
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            if (_currentStep == 2)
                              AccessibleWidget(
                                description:
                                'Flash ${_isFlashOn ? 'activado' : 'desactivado'}',
                                onActivate: _toggleFlash,
                                child: _buildControlButton(
                                  Icons.flashlight_on,
                                  'Flash',
                                  _isFlashOn,
                                ),
                              ),
                            if (_currentStep == 3)
                              AccessibleWidget(
                                description: 'Modo contraluz',
                                onActivate: _toggleBacklightMode,
                                child: _buildControlButton(
                                  Icons.light_mode,
                                  'Contraluz',
                                  _isBacklightMode,
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Botones de acción
                        Row(
                          children: [
                            Expanded(
                              child: AccessibleWidget(
                                description: 'Saltar paso',
                                onActivate: _skipToNextStep,
                                child: Container(
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryDark
                                        .withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppTheme.accent.withOpacity(0.5),
                                    ),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Saltar',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: AccessibleWidget(
                                description:
                                'Capturar paso ${_currentStep + 1}',
                                onActivate: _captureStep,
                                child: Container(
                                  height: 54,
                                  decoration: BoxDecoration(
                                    gradient:
                                    AppTheme.primaryGradient,
                                    borderRadius:
                                    BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.primary
                                            .withOpacity(0.5),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                  child: _isProcessing
                                      ? const Center(
                                    child:
                                    CircularProgressIndicator(
                                      valueColor:
                                      AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                      : Center(
                                    child: Icon(
                                      Icons.camera_alt,
                                      color:
                                      AppTheme.textOnPrimary,
                                      size: 28,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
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

  Widget _buildControlButton(
      IconData icon,
      String label,
      bool isActive,
      ) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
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
            size: 28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isActive ? AppTheme.success : Colors.grey,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class ScanStep {
  final String title;
  final String description;
  final IconData icon;
  final List<String> tips;

  ScanStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.tips,
  });
}