import 'package:flutter/material.dart';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/bill_repository.dart';
import '../services/tts_service.dart';
import '../services/accessibility_service.dart';
import '../theme/app_theme.dart';
import '../models/bill_record.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final BillRepository _repository = BillRepository();
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();

  List<BillRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accessibility.clearFocus();
    });
  }

  Future<void> _loadHistory() async {
    try {
      final records = await _repository.getAllBills();
      setState(() {
        _records = records;
        _isLoading = false;
      });

      if (_records.isEmpty) {
        await _tts.speak('No hay registros en el historial');
      } else {
        await _tts.speak(
            'Historial cargado. ${_records.length} registros encontrados');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      await _tts.speak('Error cargando historial: $e');
    }
  }

  Future<void> _clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text(
          'Limpiar Historial',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          '¿Estás seguro de que deseas eliminar todos los registros?',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppTheme.primary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _repository.clearAllBills(); // ✅ nombre correcto
        setState(() => _records = []);
        await _tts.speak('Historial eliminado');
      } catch (e) {
        await _tts.speak('Error eliminando historial: $e');
      }
    }
  }

  /// Convierte el String "85%" → 0.85 para cálculos
  double _parseConfidence(String confidence) {
    try {
      final clean = confidence.replaceAll('%', '').trim();
      final value = double.parse(clean);
      // Si ya viene como 0-1, devolverlo tal cual; si es 0-100, dividir
      return value > 1 ? value / 100 : value;
    } catch (_) {
      return 0.0;
    }
  }

  /// Texto descriptivo del resultado basado en los campos reales
  String _getResultText(BillRecord record) {
    final status = record.isAuthentic ? 'Auténtico' : 'Falso';
    final currency = record.currency != 'UNKNOWN' ? ' (${record.currency})' : '';
    return '${record.denomination}$currency - $status';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: 'Historial',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
        onDeletePressed: _records.isNotEmpty ? _clearHistory : null,
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
        ),
      )
          : _records.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox,
              size: 64,
              color: AppTheme.primary.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            const Text(
              'No hay registros',
              style: TextStyle(
                fontSize: 18,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Escanea un billete para comenzar',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary.withOpacity(0.7),
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _records.length,
        itemBuilder: (context, index) {
          final record = _records[index];
          return _buildHistoryCard(record);
        },
      ),
    );
  }

  Widget _buildHistoryCard(BillRecord record) {
    final isAuthentic = record.isAuthentic;
    final statusColor = isAuthentic ? AppTheme.success : AppTheme.error;
    final resultText = _getResultText(record);
    final confidenceDouble = _parseConfidence(record.confidence);
    final confidencePercent =
    (confidenceDouble * 100).toStringAsFixed(0);

    return AccessibleWidget(
      description:
      '$resultText. Confianza: $confidencePercent%',
      onActivate: () => _tts.speak(
          '$resultText. Escaneado el ${record.date.toString().split('.')[0]}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: statusColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    resultText,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$confidencePercent%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  // ✅ usa record.date en lugar de record.timestamp
                  '${record.date.day}/${record.date.month}/${record.date.year}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  '${record.date.hour}:${record.date.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}