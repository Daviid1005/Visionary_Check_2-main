import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/tts_service.dart';
import '../services/accessibility_service.dart';
import '../services/haptic_feedback_service.dart';
import '../theme/app_theme.dart';
import '../models/cash_total.dart';

class CashCounterScreen extends StatefulWidget {
  const CashCounterScreen({Key? key}) : super(key: key);

  @override
  State<CashCounterScreen> createState() => _CashCounterScreenState();
}

class _CashCounterScreenState extends State<CashCounterScreen> {
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();
  final HapticFeedbackService _haptics = HapticFeedbackService();
  late CashTotal _cashTotal;

  @override
  void initState() {
    super.initState();
    _cashTotal = CashTotal();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accessibility.clearFocus();
    });
    _announceScreen();
  }

  void _announceScreen() async {
    await Future.delayed(const Duration(milliseconds: 300));
    await _tts.speak('Contador de efectivo. Agrega billetes con los botones.');
  }

  void _addBill(double denomination, String currency) {
    setState(() {
      _cashTotal.addBill(denomination, currency);
    });
    _haptics.success();
    _tts.speak(
        'Billete de $denomination $currency agregado. Total: \$${_cashTotal.total.toStringAsFixed(2)}');
  }

  void _removeBill(double denomination, String currency) {
    setState(() {
      _cashTotal.removeBill(denomination, currency);
    });
    _haptics.tap();
    _tts.speak(
        'Billete removido. Total: \$${_cashTotal.total.toStringAsFixed(2)}');
  }

  void _clearAll() {
    setState(() => _cashTotal.clear());
    _haptics.warning();
    _tts.speak('Total de efectivo limpiado');
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##0.00', 'en_US');

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: 'Contador de Efectivo',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
        onDeletePressed:
        _cashTotal.items.isNotEmpty ? _clearAll : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Total general ─────────────────────────────────────────
            AccessibleWidget(
              description:
              'Total actual. ${_cashTotal.items.isEmpty ? 'Sin billetes' : formatter.format(_cashTotal.total)}',
              onActivate: () => _tts.speak(
                  'Total: \$${formatter.format(_cashTotal.total)}'),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        color: AppTheme.textOnPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${formatter.format(_cashTotal.total)}',
                      style: const TextStyle(
                        color: AppTheme.textOnPrimary,
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_cashTotal.items.fold<int>(0, (sum, item) => sum + item.quantity)} billetes',
                      style: TextStyle(
                        color: AppTheme.textOnPrimary.withOpacity(0.85),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── Botones de denominaciones USD ──────────────────────────
            const Text(
              'Agregar Billetes USD',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),

            const SizedBox(height: 16),

            // Grid de denominaciones
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _buildDenominationButton(1.0, 'USD'),
                _buildDenominationButton(2.0, 'USD'),
                _buildDenominationButton(5.0, 'USD'),
                _buildDenominationButton(10.0, 'USD'),
                _buildDenominationButton(20.0, 'USD'),
                _buildDenominationButton(50.0, 'USD'),
              ],
            ),

            const SizedBox(height: 28),

            // ── Resumen de billetes ────────────────────────────────────
            if (_cashTotal.items.isNotEmpty) ...[
              const Text(
                'Desglose',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ..._cashTotal.items.map((item) =>
                  _buildBillItem(item.denomination, item.currency,
                      item.quantity, item.total)),
              const SizedBox(height: 24),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox,
                      size: 48,
                      color: AppTheme.textSecondary.withOpacity(0.5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sin billetes agregados',
                      style: TextStyle(
                        color: AppTheme.textSecondary.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDenominationButton(double denomination, String currency) {
    return AccessibleWidget(
      description: 'Agregar billete de $denomination $currency',
      onActivate: () => _addBill(denomination, currency),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryLight.withOpacity(0.8),
              AppTheme.primary.withOpacity(0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '\$',
              style: TextStyle(
                color: AppTheme.textOnPrimary.withOpacity(0.7),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              denomination.toStringAsFixed(0),
              style: const TextStyle(
                color: AppTheme.textOnPrimary,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              currency,
              style: TextStyle(
                color: AppTheme.textOnPrimary.withOpacity(0.7),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillItem(double denomination, String currency, int quantity,
      double total) {
    return AccessibleWidget(
      description:
      '$quantity billete(s) de $denomination $currency por un total de \$${total.toStringAsFixed(2)}',
      onActivate: () => _tts.speak(
          '$quantity x $denomination $currency = \$${total.toStringAsFixed(2)}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$denomination $currency',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Cantidad: $quantity',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                AccessibleWidget(
                  description:
                  'Remover billete de $denomination $currency',
                  onActivate: () =>
                      _removeBill(denomination, currency),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.remove,
                      size: 16,
                      color: AppTheme.error,
                    ),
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