import 'package:flutter/material.dart';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/tts_service.dart';
import '../services/accessibility_service.dart';
import '../theme/app_theme.dart';
import '../models/bill_scan_analysis.dart';

class DetailedScanResultScreen extends StatefulWidget {
  final BillScanAnalysis analysis;

  const DetailedScanResultScreen({
    Key? key,
    required this.analysis,
  }) : super(key: key);

  @override
  State<DetailedScanResultScreen> createState() =>
      _DetailedScanResultScreenState();
}

class _DetailedScanResultScreenState extends State<DetailedScanResultScreen> {
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accessibility.clearFocus();
    });
    _announceResults();
  }

  void _announceResults() async {
    await Future.delayed(const Duration(milliseconds: 400));

    final message =
        'Análisis completado. ${widget.analysis.isAuthentic ? "Billete AUTÉNTICO" : "Billete SOSPECHOSO"}. '
        'Confianza: ${(widget.analysis.overallConfidence * 100).toStringAsFixed(0)}%. '
        'Riesgo: ${widget.analysis.riskLevel}. '
        'Serie: ${widget.analysis.serialNumber}.';

    await _tts.speak(message);
  }

  @override
  Widget build(BuildContext context) {
    final analysis = widget.analysis;
    final isAuth = analysis.isAuthentic;
    final statusColor = isAuth ? AppTheme.success : AppTheme.error;
    final statusGradient =
    isAuth ? AppTheme.successGradient : AppTheme.errorGradient;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: 'Análisis Detallado',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Banner de resultado ────────────────────────────────
            AccessibleWidget(
              description:
              '${analysis.isAuthentic ? "Billete auténtico" : "Billete sospechoso"}. Confianza: ${(analysis.overallConfidence * 100).toStringAsFixed(0)}%',
              onActivate: () => _tts.speak(
                  'Estado: ${analysis.isAuthentic ? "AUTÉNTICO" : "SOSPECHOSO"}'),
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
                      analysis.isAuthentic
                          ? 'BILLETE AUTÉNTICO'
                          : 'BILLETE SOSPECHOSO',
                      style: const TextStyle(
                        color: AppTheme.textOnPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Confianza: ${(analysis.overallConfidence * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: AppTheme.textOnPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.textOnPrimary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Riesgo: ${analysis.riskLevel}',
                        style: const TextStyle(
                          color: AppTheme.textOnPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Información del billete ────────────────────────────
            AccessibleWidget(
              description: 'Información del billete',
              onActivate: () => _tts.speak(
                  'Serie: ${analysis.serialNumber}. Tipo: ${analysis.billType}.'),
              child: _buildInfoCard(
                'Información del Billete',
                [
                  ('Tipo', analysis.billType),
                  ('Número de Serie', analysis.serialNumber),
                  (
                  'Serie Válida',
                  analysis.serialNumberValid ? 'Sí' : 'No'
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Características de seguridad ───────────────────────
            ...analysis.securityFeatures.map((feature) =>
                _buildFeatureCard(feature)),

            const SizedBox(height: 16),

            // ── Análisis detallado ─────────────────────────────────
            ...analysis.detailedAnalysis.map((analysis) =>
                _buildDetailCard(analysis)),

            const SizedBox(height: 24),

            // ── Recomendaciones ───────────────────────────────────
            AccessibleWidget(
              description: 'Recomendaciones',
              onActivate: () => _tts.speak(
                  'Si tienes dudas, lleva el billete a un banco o autoridad.'),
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
                    const Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppTheme.primary,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Recomendaciones',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      analysis.isAuthentic
                          ? 'Este billete parece ser auténtico. Sin embargo, siempre verifica con un banco si tienes dudas.'
                          : 'Este billete muestra señales de ser falso. NO lo uses. Llévalo a autoridades o un banco.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textPrimary.withOpacity(0.8),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.warning.withOpacity(0.3),
                        ),
                      ),
                      child: const Text(
                        '⚠ Nota: Este es un análisis asistido. Para verificación oficial, acude a un banco o autoridad monetaria.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.warning,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
      String title,
      List<(String, String)> items,
      ) {
    return Container(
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...items.asMap().entries.map((entry) {
            final (key, value) = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                bottom: entry.key < items.length - 1 ? 10 : 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    key,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(SecurityFeatureDetection feature) {
    return AccessibleWidget(
      description:
      '${feature.featureName}. ${feature.detected ? "Detectado" : "No detectado"}. ${feature.description}',
      onActivate: () => _tts.speak(feature.description),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: feature.detected
              ? AppTheme.successLight
              : AppTheme.errorLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
            feature.detected ? AppTheme.success : AppTheme.error,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  feature.detected
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: feature.detected
                      ? AppTheme.success
                      : AppTheme.error,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feature.featureName
                            .replaceAll('_', ' ')
                            .toUpperCase(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: feature.detected
                              ? AppTheme.success
                              : AppTheme.error,
                        ),
                      ),
                      Text(
                        'Confianza: ${(feature.confidence * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 11,
                          color: feature.detected
                              ? AppTheme.success.withOpacity(0.7)
                              : AppTheme.error.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              feature.description,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textPrimary.withOpacity(0.8),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '💡 Cómo verificar:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...feature.tips.map((tip) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '•',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            tip,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(DetailAnalysis detail) {
    return AccessibleWidget(
      description: '${detail.aspect}. ${detail.observation}',
      onActivate: () => _tts.speak(detail.recommendation),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: detail.isGenuine
              ? AppTheme.successLight
              : AppTheme.errorLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: detail.isGenuine ? AppTheme.success : AppTheme.error,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  detail.aspect,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: detail.isGenuine
                        ? AppTheme.success.withOpacity(0.2)
                        : AppTheme.error.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${(detail.confidence * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: detail.isGenuine
                          ? AppTheme.success
                          : AppTheme.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              detail.observation,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textPrimary.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                detail.recommendation,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textPrimary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}