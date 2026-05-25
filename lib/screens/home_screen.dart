import 'package:flutter/material.dart';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/accessibility_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import 'simple_scan_screen.dart';
import 'tips_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'cash_counter_screen.dart';
import 'collection_screen.dart';
import 'filter_scan_screen.dart';
import 'bill_quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _accessibility.clearFocus();
    _welcomeAnnouncement();
  }

  void _welcomeAnnouncement() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speak(
      'Bienvenido a Visionary Cash Check. '
          'Toca un elemento una vez para escuchar qué es. '
          'Toca dos veces para activarlo.',
    );
  }

  void _openScan() {
    if (_isProcessing) return;
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const SimpleScanScreen()));
  }

  void _openHistory() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const HistoryScreen()));
  }

  void _openSettings() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  void _openCashCounter() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const CashCounterScreen()));
  }

  void _openCollection() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const CollectionScreen()));
  }

  void _openFilterScan() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const FilterScanScreen()));
  }

  void _openQuiz() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const BillQuizScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Visionary Cash Check',
        onSettingsPressed: _openSettings,
        onHistoryPressed: _openHistory,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel(label: 'Detección Principal'),
              const SizedBox(height: 12),

              AccessibleButton(
                description: 'Botón Escaneo Simple. Identifica la denominación del billete de forma rápida.',
                label: 'Escaneo Rápido de Billetes',
                onActivate: _openScan,
                backgroundColor: AppTheme.primary,
                textColor: Colors.black,
                icon: Icons.camera_alt_rounded,
                height: 60,
                enabled: !_isProcessing,
              ),
              const SizedBox(height: 14),

              AccessibleButton(
                description: 'Botón Escaneo Avanzado con Filtros. Visualiza características de seguridad en tiempo real.',
                label: 'Análisis de Filtros en Vivo',
                onActivate: _openFilterScan,
                backgroundColor: Colors.tealAccent[700] ?? Colors.green, // ¡CORREGIDO AQUÍ! (Reemplazado emerald por un color nativo seguro)
                textColor: Colors.white,
                icon: Icons.filter_b_and_w_rounded,
                height: 54,
                enabled: !_isProcessing,
              ),
              const SizedBox(height: 24),

              const _SectionLabel(label: 'Herramientas y Gestión'),
              const SizedBox(height: 12),

              AccessibleButton(
                description: 'Botón Contador de Efectivo. Suma múltiples billetes escaneados o ingresados manualmente.',
                label: 'Contador de Efectivo',
                onActivate: _openCashCounter,
                backgroundColor: AppTheme.accent,
                textColor: Colors.white,
                icon: Icons.calculate_outlined,
                height: 54,
                enabled: !_isProcessing,
              ),
              const SizedBox(height: 14),

              AccessibleButton(
                description: 'Botón Álbum de Colección. Revisa los billetes raros o históricos guardados.',
                label: 'Mi Colección Numismática',
                onActivate: _openCollection,
                backgroundColor: AppTheme.surfaceCard,
                textColor: AppTheme.primary,
                icon: Icons.auto_stories_rounded,
                height: 54,
                enabled: !_isProcessing,
              ),
              const SizedBox(height: 24),

              const _SectionLabel(label: 'Aprendizaje'),
              const SizedBox(height: 12),

              AccessibleButton(
                description: 'Botón Trivia. Juego de preguntas sobre historia de billetes en Ecuador y consejos para detectar billetes falsos.',
                label: 'Trivia de Billetes',
                onActivate: _openQuiz,
                backgroundColor: const Color(0xFFFFB300),
                textColor: Colors.black,
                icon: Icons.quiz_outlined,
                height: 54,
                enabled: !_isProcessing,
              ),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}