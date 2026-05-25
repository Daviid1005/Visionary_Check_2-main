import 'package:flutter/material.dart';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/tts_service.dart';
import '../services/accessibility_service.dart';
import '../services/haptic_feedback_service.dart';
import '../services/currency_converter_service.dart';
import '../theme/app_theme.dart';
import '../models/authenticity_result.dart';

class AdvancedResultScreen extends StatefulWidget {
  final AuthenticityResult result;

  const AdvancedResultScreen({
    Key? key,
    required this.result,
  }) : super(key: key);

  @override
  State<AdvancedResultScreen> createState() => _AdvancedResultScreenState();
}

class _AdvancedResultScreenState extends State<AdvancedResultScreen> {
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();
  final HapticFeedbackService _haptics = HapticFeedbackService();
  final CurrencyConverterService _converter = CurrencyConverterService();

  Map<String, double> _conversions = {};
  bool _showConversions = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accessibility.clearFocus();
    });
    _announceResult();
    _loadConversions();
  }

  Future<void> _loadConversions() async {
    if (widget.result.denomination.contains('USD')) {
      // Extraer valor numérico
      final denominationStr = widget.result.denomination.split('_')[0];
      final value = double.tryParse(denominationStr) ?? 1.0;

      final conversions = await _converter.convertCurrency(
        value,
        'USD',
        _converter.getAvailableCurrencies(),
      );

      setState(() => _conversions = conversions);
    }
  }

  void _announceResult() async {
    await Future.delayed(const Duration(milliseconds: 400));

    final message =
        '${widget.result.status}. Confianza: ${widget.result.confidencePercentage}. '
        '${widget.result.detectedFeatures.length} características positivas. '
        '${widget.result.suspiciousIndicators.length} indicadores sospechosos.';

    await _tts.speak(message);
  }

  void _toggleConversions() {
    setState(() => _showConversions = !_showConversions);
    _haptics.tap();
    _tts.speak(
        'Conversiones de moneda ${_showConversions ? 'mostradas' : 'ocultadas'}');
  }

  @override
  Widget build(BuildContext context) {
    final isAuth = widget.result.isAuthentic;
    final statusColor = isAuth ? AppTheme.success : AppTheme.error;
    final statusGradient =
    isAuth ? AppTheme.successGradient : AppTheme.errorGradient;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: 'Resultado Avanzado',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Banner de estado ───────────────────────────────────────
            AccessibleWidget(
              description: isAuth ? 'Billete auténtico' : 'Billete sospechoso',
              onActivate: () => _tts.speak(
                  '${widget.result.status}. Confianza: ${widget.result.confidencePercentage}'),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: statusGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      isAuth ? Icons.verified : Icons.warning_amber_rounded,
                      color: AppTheme.textOnPrimary,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.result.status,
                      style: const TextStyle(
                        color: AppTheme.textOnPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.result.confidencePercentage,
                      style: const TextStyle(
                        color: AppTheme.textOnPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Información del billete ────────────────────────────────
            AccessibleWidget(
              description: 'Denominación y detalles del billete',
              onActivate: () => _tts.speak(
                  'Denominación: ${widget.result.denomination}. '
                      'Número de serie: ${widget.result.serialNumber ?? 'No detectado'}'),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Denominación:', widget.result.denomination),
                    const SizedBox(height: 10),
                    _buildDetailRow('Número de Serie:',
                        widget.result.serialNumber ?? 'No detectado'),
                    const SizedBox(height: 10),
                    _buildDetailRow('Serie Válida:',
                        widget.result.serialNumberValid ?? false
                            ? 'Sí'
                            : 'No'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Características detectadas ─────────────────────────────
            if (widget.result.detectedFeatures.isNotEmpty) ...[
              AccessibleWidget(
                description: 'Características de seguridad detectadas',
                onActivate: () => _tts.speak(
                    '${widget.result.detectedFeatures.length} características positivas detectadas'),
                child: _buildFeaturesList(
                  title: 'Características Detectadas',
                  items: widget.result.detectedFeatures,
                  isPositive: true,
                ),
              ),
              const SizedBox(height: 16),
            ],

            // ── Indicadores sospechosos ────────────────────────────────
            if (widget.result.suspiciousIndicators.isNotEmpty) ...[
              AccessibleWidget(
                description: 'Indicadores sospechosos',
                onActivate: () => _tts.speak(
                    '${widget.result.suspiciousIndicators.length} indicadores sospechosos'),
                child: _buildFeaturesList(
                  title: 'Indicadores Sospechosos',
                  items: widget.result.suspiciousIndicators,
                  isPositive: false,
                ),
              ),
              const SizedBox(height: 16),
            ],

            // ── Conversor de divisas ───────────────────────────────────
            if (_conversions.isNotEmpty) ...[
              AccessibleWidget(
                description: 'Conversiones de moneda. Toca para expandir.',
                onActivate: _toggleConversions,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.primaryLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.currency_exchange,
                              color: AppTheme.primary),
                          const SizedBox(width: 10),
                          const Text(
                            'Conversión de Divisas',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            _showConversions
                                ? Icons.expand_less
                                : Icons.expand_more,
                            color: AppTheme.primary,
                          ),
                        ],
                      ),
                      if (_showConversions) ...[
                        const SizedBox(height: 12),
                        ..._conversions.entries.map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                e.key,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              Text(
                                e.value.toStringAsFixed(2),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        )),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // ── Botones de acción ──────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: AccessibleWidget(
                    description: 'Botón volver. Regresa a la cámara.',
                    onActivate: () => Navigator.pop(context),
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.divider),
                      ),
                      child: Center(
                        child: Text(
                          'Volver',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AccessibleWidget(
                    description: 'Botón compartir. Comparte este resultado.',
                    onActivate: () {
                      _haptics.success();
                      _tts.speak('Resultado compartido');
                    },
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.share,
                          color: AppTheme.textOnPrimary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturesList({
    required String title,
    required List<String> items,
    required bool isPositive,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPositive
            ? AppTheme.successLight
            : AppTheme.errorLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPositive ? AppTheme.success : AppTheme.error,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isPositive ? Icons.check_circle : Icons.warning_amber_rounded,
                color: isPositive ? AppTheme.success : AppTheme.error,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isPositive
                      ? AppTheme.success
                      : AppTheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: TextStyle(
                    color: isPositive
                        ? AppTheme.success
                        : AppTheme.error,
                    fontSize: 16,
                  ),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      color: isPositive
                          ? AppTheme.textPrimary
                          : AppTheme.textPrimary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}