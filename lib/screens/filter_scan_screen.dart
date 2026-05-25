// lib/screens/filter_scan_screen.dart
//
// Pantalla de escaneo con filtros de imagen.
// Muestra en tiempo real los 11 filtros aplicados al billete,
// con indicadores de cada característica de seguridad detectada.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../services/bill_filter_service.dart';
import '../services/bill_detection_service.dart';
import '../services/tts_service.dart';
import '../services/permission_service.dart';
import '../theme/app_theme.dart';
import 'result_screen.dart';

// ══════════════════════════════════════════════════════════════════
//  PANTALLA PRINCIPAL
// ══════════════════════════════════════════════════════════════════

class FilterScanScreen extends StatefulWidget {
  const FilterScanScreen({Key? key}) : super(key: key);

  @override
  State<FilterScanScreen> createState() => _FilterScanScreenState();
}

class _FilterScanScreenState extends State<FilterScanScreen>
    with TickerProviderStateMixin {

  // ── Servicios ──────────────────────────────────────────────────
  late CameraController      _camera;
  final BillFilterService    _filterService    = BillFilterService();
  final BillDetectionService _detectionService = BillDetectionService();
  final TTSService           _tts              = TTSService();
  final PermissionService    _permService      = PermissionService();

  // ── Estado ─────────────────────────────────────────────────────
  bool _cameraReady    = false;
  bool _analyzing      = false;
  bool _hasResult      = false;
  bool _permGranted    = false;
  String? _error;

  BillFilterType _activeFilter = BillFilterType.original;
  FilterScanResult? _scanResult;
  BillAnalysis?    _billAnalysis;
  String? _capturedPath;

  // ── Animaciones ────────────────────────────────────────────────
  late AnimationController _progressCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double>   _progressAnim;
  late Animation<double>   _pulseAnim;
  int _currentStep = 0; // 0–10 = índice de filtro procesándose

  // ── Metadatos de los filtros para la UI ────────────────────────
  static const _filterMeta = <BillFilterType, _FilterMeta>{
    BillFilterType.original:      _FilterMeta('Original',       Icons.image_outlined,         Color(0xFF9E9E9E)),
    BillFilterType.grayscale:     _FilterMeta('Grises',         Icons.gradient,               Color(0xFF78909C)),
    BillFilterType.edgeDetection: _FilterMeta('Bordes',         Icons.blur_linear,            Color(0xFFFFB300)),
    BillFilterType.contrastBoost: _FilterMeta('Contraste',      Icons.brightness_6_outlined,  Color(0xFF42A5F5)),
    BillFilterType.uvSimulation:  _FilterMeta('UV',             Icons.light_mode_outlined,    Color(0xFFAB47BC)),
    BillFilterType.channelRed:    _FilterMeta('Canal R',        Icons.circle,                 Color(0xFFEF5350)),
    BillFilterType.channelGreen:  _FilterMeta('Canal G',        Icons.circle,                 Color(0xFF66BB6A)),
    BillFilterType.channelBlue:   _FilterMeta('Canal B',        Icons.circle,                 Color(0xFF42A5F5)),
    BillFilterType.invertedColors:_FilterMeta('Invertido',      Icons.invert_colors,          Color(0xFF26C6DA)),
    BillFilterType.sharpen:       _FilterMeta('Nitidez',        Icons.photo_size_select_large,Color(0xFFFFA726)),
    BillFilterType.threshold:     _FilterMeta('Umbral',         Icons.tonality,               Color(0xFF8D6E63)),
  };

  // ─────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();

    _progressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _progressAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _progressCtrl, curve: Curves.easeOut));

    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.96, end: 1.04)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _init();
  }

  Future<void> _init() async {
    final result = await _permService.checkAndRequestCamera();
    if (result != PermissionResult.granted) {
      setState(() => _error = 'Se requiere permiso de cámara.');
      return;
    }
    setState(() => _permGranted = true);
    await _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _error = 'No se encontró cámara.');
        return;
      }
      _camera = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await _camera.initialize();
      if (!mounted) return;
      setState(() => _cameraReady = true);
      await _tts.speak(
          'Filtros de seguridad listos. Centra el billete y pulsa Escanear.');
    } catch (e) {
      setState(() => _error = 'Error de cámara: $e');
    }
  }

  // ─────────────────────── ESCANEO CON FILTROS ──────────────────
  Future<void> _startFilterScan() async {
    if (_analyzing || !_cameraReady) return;

    setState(() {
      _analyzing = true;
      _hasResult = false;
      _currentStep = 0;
      _scanResult = null;
      _billAnalysis = null;
    });

    await _tts.speak('Iniciando escaneo con filtros de seguridad…');

    try {
      // 1. Capturar foto
      final xfile = await _camera.takePicture();
      _capturedPath = xfile.path;

      // 2. Aplicar filtros con progreso en UI
      final filterTypes = BillFilterType.values;
      final results = <FilterResult>[];

      for (int i = 0; i < filterTypes.length; i++) {
        if (!mounted) return;
        setState(() => _currentStep = i);

        // Ejecutar filtro en Isolate para no bloquear UI
        final result = await compute(
          _runFilterIsolate,
          _IsolateParams(path: _capturedPath!, type: filterTypes[i]),
        );
        results.add(result);

        // Animar progreso
        _progressCtrl.animateTo((i + 1) / filterTypes.length);
      }

      // 3. Análisis de denominación + autenticidad (IA)
      if (!mounted) return;
      setState(() => _currentStep = filterTypes.length);
      await _tts.speak('Aplicando inteligencia artificial…');

      final billAnalysis = await _detectionService.analyzeBill(_capturedPath!);

      // 4. Ensamblar resultado global
      // (re-usar los resultados ya calculados)
      final scanResult = _buildScanResult(results, billAnalysis);

      if (!mounted) return;
      setState(() {
        _analyzing    = false;
        _hasResult    = true;
        _scanResult   = scanResult;
        _billAnalysis = billAnalysis;
        _activeFilter = BillFilterType.original;
      });

      final verdict = billAnalysis.isAuthentic ? 'auténtico' : 'sospechoso';
      await _tts.speak(
          'Análisis completo. Billete ${billAnalysis.denomination} '
              'dólares, $verdict. '
              'Confianza ${billAnalysis.confidencePercentage}.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _analyzing = false);
      await _tts.speak('Error durante el escaneo: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  FilterScanResult _buildScanResult(
      List<FilterResult> filterResults, BillAnalysis analysis) {
    final detected   = <String>[];
    final suspicious = <String>[];

    for (final f in filterResults) {
      if (f.featureDetected && f.type != BillFilterType.original) {
        detected.add('✓ ${f.label}: ${f.analysisDetail}');
      } else if (!f.featureDetected && f.type != BillFilterType.original) {
        suspicious.add('⚠ ${f.label}: ${f.analysisDetail}');
      }
    }

    // Agregar hallazgos del análisis IA
    detected.addAll(analysis.detectedFeatures);
    suspicious.addAll(analysis.suspiciousIndicators);

    double filterScore = filterResults
        .where((f) => f.type != BillFilterType.original)
        .map((f) => f.analysisScore)
        .fold(0.0, (a, b) => a + b);
    filterScore /= filterResults.length.clamp(1, 999);

    final combined = (filterScore * 0.4 + analysis.confidence * 0.6).clamp(0.0, 1.0);

    return FilterScanResult(
      filters: filterResults,
      overallScore: combined,
      isLikelyAuthentic: analysis.isAuthentic,
      denomination: analysis.denomination,
      serialNumber: 'Ver análisis',
      detectedSecurityFeatures: detected,
      suspiciousFindings: suspicious,
    );
  }

  void _goToResult() {
    if (_billAnalysis == null || _capturedPath == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          imagePath: _capturedPath!,
          isAuthentic: _billAnalysis!.isAuthentic,
          confidence: _billAnalysis!.confidencePercentage,
          denomination: _billAnalysis!.denomination,
          currency: _billAnalysis!.currency,
          details: _billAnalysis!.details,
          detectedFeatures: _billAnalysis!.detectedFeatures,
          suspiciousIndicators: _billAnalysis!.suspiciousIndicators,
        ),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  BUILD PRINCIPAL
  // ═════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    if (_error != null) return _buildError();
    if (!_permGranted || !_cameraReady) return _buildLoading();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Fondo: cámara o imagen filtrada ──────────────────
          Positioned.fill(child: _buildBackground()),

          // ── Overlay oscuro ────────────────────────────────────
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.30)),
          ),

          // ── Header ────────────────────────────────────────────
          _buildHeader(),

          // ── Marco de escaneo ──────────────────────────────────
          if (!_hasResult) _buildScanFrame(),

          // ── Panel de filtros (cuando hay resultado) ───────────
          if (_hasResult) _buildFilterStrip(),

          // ── Panel de resultados ───────────────────────────────
          if (_hasResult) _buildResultPanel(),

          // ── Overlay de análisis en progreso ───────────────────
          if (_analyzing) _buildAnalyzingOverlay(),

          // ── Botón principal ───────────────────────────────────
          if (!_analyzing) _buildActionButton(),
        ],
      ),
    );
  }

  // ── Fondo ──────────────────────────────────────────────────────
  Widget _buildBackground() {
    if (_hasResult && _scanResult != null && _capturedPath != null) {
      // Mostrar imagen filtrada activa
      final activeResult = _scanResult!.filters.firstWhere(
            (f) => f.type == _activeFilter,
        orElse: () => _scanResult!.filters.first,
      );
      return Image.file(
        File(activeResult.filteredImagePath),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => CameraPreview(_camera),
      );
    }
    return CameraPreview(_camera);
  }

  // ── Header ─────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Positioned(
      top: 0, left: 0, right: 0,
      child: Container(
        padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 8,
            left: 12, right: 12, bottom: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black.withOpacity(0.85), Colors.transparent],
          ),
        ),
        child: Row(
          children: [
            // Botón atrás
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 20),
            ),
            const Expanded(
              child: Text(
                'ESCÁNER DE FILTROS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.0,
                ),
              ),
            ),
            // Botón info
            IconButton(
              onPressed: _showFilterInfo,
              icon: const Icon(Icons.info_outline,
                  color: Colors.white70, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  // ── Marco de escaneo animado ────────────────────────────────────
  Widget _buildScanFrame() {
    final size   = MediaQuery.of(context).size;
    final frameW = size.width * 0.88;
    final frameH = frameW * 0.47; // Proporción billete
    final top    = (size.height - frameH) / 2.6;

    return Positioned(
      top: top,
      left: (size.width - frameW) / 2,
      width: frameW,
      height: frameH,
      child: AnimatedBuilder(
        animation: _pulseAnim,
        builder: (_, child) => Transform.scale(
            scale: _pulseAnim.value, child: child),
        child: Stack(
          children: [
            // Marco principal
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.amber, width: 2.5),
                boxShadow: [
                  BoxShadow(
                      color: Colors.amber.withOpacity(0.35),
                      blurRadius: 20, spreadRadius: 3),
                ],
              ),
            ),
            // Esquinas
            ..._buildCorners(Colors.amber),
            // Línea de barrido
            _buildScanLine(),
            // Guías internas
            Positioned(
              left: 0, right: 0, top: frameH * 0.25,
              child: Divider(
                  color: Colors.amber.withOpacity(0.2), thickness: 1),
            ),
            Positioned(
              left: 0, right: 0, top: frameH * 0.75,
              child: Divider(
                  color: Colors.amber.withOpacity(0.2), thickness: 1),
            ),
            // Texto de guía
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.document_scanner_outlined,
                      color: Colors.amber, size: 32),
                  const SizedBox(height: 6),
                  Text(
                    'Centra el billete aquí',
                    style: TextStyle(
                      color: Colors.amber.withOpacity(0.9),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      shadows: const [Shadow(blurRadius: 6, color: Colors.black)],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Se aplicarán ${BillFilterType.values.length} filtros automáticamente',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 11,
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

  // ── Tira de filtros ────────────────────────────────────────────
  Widget _buildFilterStrip() {
    final size = MediaQuery.of(context).size;
    final top  = size.height * 0.04 +
        MediaQuery.of(context).padding.top + 48;

    return Positioned(
      top: top, left: 0, right: 0,
      child: SizedBox(
        height: 72,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          scrollDirection: Axis.horizontal,
          itemCount: _scanResult!.filters.length,
          itemBuilder: (_, i) {
            final f = _scanResult!.filters[i];
            final meta = _filterMeta[f.type]!;
            final isActive = f.type == _activeFilter;

            return GestureDetector(
              onTap: () {
                setState(() => _activeFilter = f.type);
                _tts.speak('${meta.label}: ${f.analysisDetail}');
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.only(right: 8),
                width: 68,
                decoration: BoxDecoration(
                  color: isActive
                      ? meta.color.withOpacity(0.9)
                      : Colors.black.withOpacity(0.70),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isActive ? meta.color : Colors.white24,
                    width: isActive ? 2 : 1,
                  ),
                  boxShadow: isActive
                      ? [BoxShadow(
                      color: meta.color.withOpacity(0.5),
                      blurRadius: 10)]
                      : [],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.topRight,
                      children: [
                        Icon(meta.icon,
                            color: isActive ? Colors.white : meta.color,
                            size: 22),
                        // Indicador de resultado
                        Positioned(
                          top: -2, right: -2,
                          child: Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: f.featureDetected
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                              border: Border.all(
                                  color: Colors.black, width: 1),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meta.label,
                      style: TextStyle(
                        color: isActive ? Colors.white : Colors.white70,
                        fontSize: 9.5,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    // Mini barra de score
                    SizedBox(
                      width: 44,
                      height: 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: f.analysisScore,
                          backgroundColor: Colors.white12,
                          valueColor: AlwaysStoppedAnimation(
                            f.analysisScore > 0.6
                                ? Colors.greenAccent
                                : f.analysisScore > 0.35
                                ? Colors.orangeAccent
                                : Colors.redAccent,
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

  // ── Panel de resultados inferior ───────────────────────────────
  Widget _buildResultPanel() {
    if (_scanResult == null || _billAnalysis == null) return const SizedBox();

    final isAuth  = _billAnalysis!.isAuthentic;
    final color   = isAuth ? Colors.greenAccent : Colors.redAccent;
    final score   = (_scanResult!.overallScore * 100).toStringAsFixed(0);

    // Info del filtro activo
    final activeF = _scanResult!.filters.firstWhere(
          (f) => f.type == _activeFilter,
      orElse: () => _scanResult!.filters.first,
    );
    final activeMeta = _filterMeta[_activeFilter]!;

    return Positioned(
      bottom: 100, left: 10, right: 10,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.88),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.4), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Veredicto ──────────────────────────────────────
            Row(
              children: [
                Icon(
                  isAuth ? Icons.verified_rounded : Icons.warning_amber_rounded,
                  color: color, size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAuth ? 'BILLETE AUTÉNTICO' : 'BILLETE SOSPECHOSO',
                        style: TextStyle(
                          color: color,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        '\$${_billAnalysis!.denomination} ${_billAnalysis!.currency}  •  Confianza: $score%',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                // Barra de confianza circular mini
                SizedBox(
                  width: 42, height: 42,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: _scanResult!.overallScore,
                        strokeWidth: 4,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                      Text(
                        '$score%',
                        style: TextStyle(
                            color: color,
                            fontSize: 9,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(color: Colors.white12, height: 16),

            // ── Filtro activo info ──────────────────────────────
            Row(
              children: [
                Icon(activeMeta.icon, color: activeMeta.color, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${activeMeta.label}: ${activeF.detectionTarget}',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: (activeF.featureDetected
                        ? Colors.green : Colors.red).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: activeF.featureDetected
                          ? Colors.greenAccent : Colors.redAccent,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    activeF.featureDetected ? 'Detectado' : 'No detectado',
                    style: TextStyle(
                      color: activeF.featureDetected
                          ? Colors.greenAccent : Colors.redAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              activeF.analysisDetail,
              style: const TextStyle(color: Colors.white54, fontSize: 10),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 8),

            // ── Resumen de seguridad ────────────────────────────
            _SecuritySummaryBar(
              detected: _scanResult!.detectedSecurityFeatures.length,
              suspicious: _scanResult!.suspiciousFindings.length,
              total: _scanResult!.filters.length - 1,
            ),

            const SizedBox(height: 10),

            // ── Botón ver resultado completo ────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _goToResult,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.analytics_outlined, size: 16),
                label: const Text(
                  'Ver análisis completo',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Overlay de análisis ────────────────────────────────────────
  Widget _buildAnalyzingOverlay() {
    final filters = BillFilterType.values;
    final isIa   = _currentStep >= filters.length;
    final label  = isIa
        ? 'Análisis con IA…'
        : 'Aplicando: ${_filterMeta[filters[_currentStep.clamp(0, filters.length-1)]]!.label}';
    final progress = isIa
        ? 1.0
        : (_currentStep + 1) / filters.length;

    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.78),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ícono animado
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, child) => Transform.scale(
                  scale: _pulseAnim.value, child: child),
              child: Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.amber.withOpacity(0.15),
                  border: Border.all(color: Colors.amber, width: 2.5),
                ),
                child: const Icon(Icons.filter_outlined,
                    color: Colors.amber, size: 36),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'ANALIZANDO BILLETE',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.amber, fontSize: 12),
            ),
            const SizedBox(height: 20),

            // Barra de progreso
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation(Colors.amber),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).toInt()}%  —  '
                        '${_currentStep.clamp(0, filters.length)}/${filters.length} filtros',
                    style: const TextStyle(
                        color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Chips de filtros completados
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 6, runSpacing: 6,
                alignment: WrapAlignment.center,
                children: List.generate(
                  filters.length,
                      (i) {
                    final done     = i < _currentStep;
                    final current  = i == _currentStep;
                    final meta     = _filterMeta[filters[i]]!;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: done
                            ? meta.color.withOpacity(0.25)
                            : current
                            ? meta.color.withOpacity(0.15)
                            : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: done
                              ? meta.color
                              : current
                              ? meta.color.withOpacity(0.6)
                              : Colors.white12,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (done)
                            const Icon(Icons.check,
                                color: Colors.greenAccent, size: 10)
                          else if (current)
                            SizedBox(
                              width: 10, height: 10,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                valueColor: AlwaysStoppedAnimation(meta.color),
                              ),
                            )
                          else
                            Icon(meta.icon,
                                color: Colors.white24, size: 10),
                          const SizedBox(width: 4),
                          Text(
                            meta.label,
                            style: TextStyle(
                              color: done
                                  ? meta.color
                                  : current
                                  ? Colors.white
                                  : Colors.white38,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Botón de acción ────────────────────────────────────────────
  Widget _buildActionButton() {
    return Positioned(
      bottom: 24, left: 0, right: 0,
      child: Column(
        children: [
          if (_hasResult)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _hasResult    = false;
                  _scanResult   = null;
                  _billAnalysis = null;
                });
                _tts.speak('Listo para nuevo escaneo.');
              },
              icon: const Icon(Icons.refresh, color: Colors.white70),
              label: const Text('Nuevo escaneo',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
            ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: _hasResult ? _goToResult : _startFilterScan,
            child: Container(
              width: 68, height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _hasResult ? Colors.greenAccent : Colors.amber,
                boxShadow: [
                  BoxShadow(
                    color: (_hasResult ? Colors.green : Colors.amber)
                        .withOpacity(0.5),
                    blurRadius: 20, spreadRadius: 3,
                  ),
                ],
              ),
              child: Icon(
                _hasResult
                    ? Icons.analytics_outlined
                    : Icons.document_scanner,
                color: Colors.black,
                size: 30,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _hasResult ? 'Ver resultado completo' : 'Escanear con filtros',
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // ── Info de filtros ────────────────────────────────────────────
  void _showFilterInfo() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filtros de seguridad',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._filterMeta.entries.map((e) {
              if (e.key == BillFilterType.original) return const SizedBox();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(e.value.icon, color: e.value.color, size: 16),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.value.label,
                              style: TextStyle(
                                  color: e.value.color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                          Text(
                            _filterDescriptions[e.key] ?? '',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  static const _filterDescriptions = <BillFilterType, String>{
    BillFilterType.grayscale:     'Muestra patrones de tinta y riqueza de impresión',
    BillFilterType.edgeDetection: 'Revela microtextura y bordes de impresión calcográfica',
    BillFilterType.contrastBoost: 'Resalta el número de serie y denominación',
    BillFilterType.uvSimulation:  'Simula luz UV para ver filamentos de seguridad',
    BillFilterType.channelRed:    'Analiza tinta magnética roja y sellos',
    BillFilterType.channelGreen:  'Detecta fibras de seguridad en el papel',
    BillFilterType.channelBlue:   'Identifica el hilo de seguridad embebido',
    BillFilterType.invertedColors:'Revela marca de agua y fondos ocultos',
    BillFilterType.sharpen:       'Amplifica microtexto e impresión fina',
    BillFilterType.threshold:     'Detecta patrones de fotocopia o impresora láser',
  };

  // ── Helpers UI ─────────────────────────────────────────────────
  List<Widget> _buildCorners(Color c) => [
    _Corner(top: true,  left: true,  color: c),
    _Corner(top: true,  left: false, color: c),
    _Corner(top: false, left: true,  color: c),
    _Corner(top: false, left: false, color: c),
  ];

  Widget _buildScanLine() {
    return _ScanLineWidget(color: Colors.amber);
  }

  Widget _buildLoading() => Container(
    color: Colors.deepPurple.shade900,
    child: const Center(
      child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(Colors.amber)),
    ),
  );

  Widget _buildError() => Container(
    color: Colors.deepPurple.shade900,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 56),
          const SizedBox(height: 16),
          Text(_error ?? 'Error desconocido',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _init,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text('Reintentar',
                style: TextStyle(color: Colors.black)),
          ),
        ]),
      ),
    ),
  );

  @override
  void dispose() {
    _progressCtrl.dispose();
    _pulseCtrl.dispose();
    try {
      if (_cameraReady) _camera.dispose();
    } catch (_) {}
    super.dispose();
  }
}

// ═════════════════════════════════════════════════════════════════
//  ISOLATE RUNNER — debe ser función top-level
// ═════════════════════════════════════════════════════════════════

class _IsolateParams {
  final String path;
  final BillFilterType type;
  const _IsolateParams({required this.path, required this.type});
}

Future<FilterResult> _runFilterIsolate(_IsolateParams params) =>
    BillFilterService().applyFilter(params.path, params.type);

// ═════════════════════════════════════════════════════════════════
//  WIDGETS AUXILIARES
// ═════════════════════════════════════════════════════════════════

class _SecuritySummaryBar extends StatelessWidget {
  final int detected, suspicious, total;
  const _SecuritySummaryBar({
    required this.detected,
    required this.suspicious,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.shield_outlined, color: Colors.white54, size: 14),
        const SizedBox(width: 6),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? detected / total : 0,
              minHeight: 5,
              backgroundColor: Colors.red.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.greenAccent),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$detected/$total OK',
          style: const TextStyle(
              color: Colors.white70, fontSize: 10,
              fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

// ── Esquinas del marco ────────────────────────────────────────────
class _Corner extends StatelessWidget {
  final bool top, left;
  final Color color;
  const _Corner({required this.top, required this.left, required this.color});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top ? 0 : null, bottom: top ? null : 0,
      left: left ? 0 : null, right: left ? null : 0,
      child: SizedBox(
        width: 22, height: 22,
        child: CustomPaint(
            painter: _CornerPainter(color: color, top: top, left: left)),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final bool top, left;
  const _CornerPainter(
      {required this.color, required this.top, required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path();
    if (top && left) {
      path.moveTo(0, size.height); path.lineTo(0, 0); path.lineTo(size.width, 0);
    } else if (top) {
      path.moveTo(0, 0); path.lineTo(size.width, 0); path.lineTo(size.width, size.height);
    } else if (left) {
      path.moveTo(0, 0); path.lineTo(0, size.height); path.lineTo(size.width, size.height);
    } else {
      path.moveTo(0, size.height); path.lineTo(size.width, size.height); path.lineTo(size.width, 0);
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_CornerPainter o) => o.color != color;
}

// ── Línea de barrido animada ──────────────────────────────────────
class _ScanLineWidget extends StatefulWidget {
  final Color color;
  const _ScanLineWidget({required this.color});
  @override
  State<_ScanLineWidget> createState() => _ScanLineWidgetState();
}

class _ScanLineWidgetState extends State<_ScanLineWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Positioned(
        top: _anim.value * (MediaQuery.of(context).size.height * 0.20),
        left: 0, right: 0,
        child: Container(
          height: 2,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              Colors.transparent,
              widget.color.withOpacity(0.9),
              Colors.transparent,
            ]),
            boxShadow: [
              BoxShadow(
                  color: widget.color.withOpacity(0.5), blurRadius: 6),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Metadatos de filtro ───────────────────────────────────────────
class _FilterMeta {
  final String label;
  final IconData icon;
  final Color color;
  const _FilterMeta(this.label, this.icon, this.color);
}