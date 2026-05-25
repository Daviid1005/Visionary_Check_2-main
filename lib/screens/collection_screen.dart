import 'package:flutter/material.dart';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/collection_service.dart';
import '../services/tts_service.dart';
import '../services/accessibility_service.dart';
import '../theme/app_theme.dart';
import '../models/bill_collection.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({Key? key}) : super(key: key);

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final CollectionService _collectionService = CollectionService();
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();

  List<BillCollection> _bills = [];
  Map<String, dynamic> _stats = {};
  bool _showStats = false;

  @override
  void initState() {
    super.initState();
    _loadCollection();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accessibility.clearFocus();
    });
  }

  Future<void> _loadCollection() async {
    final bills = await _collectionService.getAllBills();
    final stats = await _collectionService.getCollectionStats();

    setState(() {
      _bills = bills;
      _stats = stats;
    });

    await _tts.speak(
        'Colección cargada. ${bills.length} billetes. Valor total: \$${(_stats['totalValue'] as double?)?.toStringAsFixed(2) ?? '0'}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: 'Mi Colección',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Tarjeta de estadísticas ────────────────────────────────
            AccessibleWidget(
              description: 'Estadísticas de la colección',
              onActivate: () => setState(() => _showStats = !_showStats),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_stats['totalBills'] ?? 0} Billetes',
                              style: const TextStyle(
                                color: AppTheme.textOnPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'en tu colección',
                              style: TextStyle(
                                color: AppTheme.textOnPrimary
                                    .withOpacity(0.8),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          _showStats ? Icons.expand_less : Icons.expand_more,
                          color: AppTheme.textOnPrimary,
                          size: 28,
                        ),
                      ],
                    ),
                    if (_showStats) ...[
                      const SizedBox(height: 16),
                      Divider(
                        color: AppTheme.textOnPrimary.withOpacity(0.3),
                      ),
                      const SizedBox(height: 12),
                      _buildStatRow(
                        'Valor Total:',
                        '\$${((_stats['totalValue'] as double?) ?? 0).toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 8),
                      _buildStatRow(
                        'Billetes Raros:',
                        '${_stats['rareBills'] ?? 0}',
                      ),
                      const SizedBox(height: 8),
                      _buildStatRow(
                        'Monedas:',
                        '${_stats['currencies'] ?? 0}',
                      ),
                      const SizedBox(height: 8),
                      _buildStatRow(
                        'Valor Promedio:',
                        '\$${((_stats['averageValue'] as double?) ?? 0).toStringAsFixed(2)}',
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Lista de billetes ──────────────────────────────────────
            if (_bills.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: Column(
                  children: [
                    Icon(
                      Icons.collections,
                      size: 64,
                      color: AppTheme.primary.withOpacity(0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tu colección está vacía',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Escanea billetes para comenzar',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              )
            else
              ..._bills.map((bill) => _buildCollectionCard(bill)),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textOnPrimary.withOpacity(0.8),
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.textOnPrimary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildCollectionCard(BillCollection bill) {
    return AccessibleWidget(
      description:
      '${bill.denomination} ${bill.currency}. Condición: ${bill.condition}. Valor: \$${(bill.estimatedValue ?? 0).toStringAsFixed(2)}',
      onActivate: () => _tts.speak(
          'Billete de ${bill.denomination} ${bill.currency}. Número de serie: ${bill.serialNumber ?? 'No registrado'}. Condición: ${bill.condition}.'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: bill.rare ? AppTheme.warning : AppTheme.divider,
            width: bill.rare ? 2 : 1,
          ),
          boxShadow: [
            if (bill.rare)
              BoxShadow(
                color: AppTheme.warning.withOpacity(0.2),
                blurRadius: 8,
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${bill.denomination} ${bill.currency}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bill.country,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (bill.rare)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.warning.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.star,
                      color: AppTheme.warning,
                      size: 16,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailChip(
              'Condición:',
              bill.condition,
            ),
            const SizedBox(height: 8),
            if (bill.yearIssued != null)
              _buildDetailChip('Año:', bill.yearIssued.toString()),
            if (bill.serialNumber != null) ...[
              const SizedBox(height: 8),
              _buildDetailChip('Serie:', bill.serialNumber!),
            ],
            if (bill.notes != null && bill.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Notas: ${bill.notes}',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Valor: \$${(bill.estimatedValue ?? 0).toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
                Text(
                  'Adquirido: ${bill.acquisitionDate.day}/${bill.acquisitionDate.month}/${bill.acquisitionDate.year}',
                  style: TextStyle(
                    fontSize: 11,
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

  Widget _buildDetailChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}