import 'package:flutter/material.dart';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/tts_service.dart';
import '../services/accessibility_service.dart';
import '../theme/app_theme.dart';

class TipsScreen extends StatefulWidget {
  const TipsScreen({Key? key}) : super(key: key);

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accessibility.clearFocus();
    });
    _announceTips();
  }

  void _announceTips() async {
    await Future.delayed(const Duration(milliseconds: 400));
    await _tts.speak(
      'Consejos de Detección. Aquí encontrarás información importante sobre cómo identificar billetes falsos.',
    );
  }

  // Lista de consejos
  final List<TipItem> tips = [
    TipItem(
      icon: Icons.water_drop,
      title: 'Papel con Seguridad Especial',
      description:
      'Los billetes auténticos están hechos de algodón y lino, no de papel común. '
          'Son resistentes al agua y duran más tiempo. Los falsos se humedecen fácilmente y se deterioran rápido.',
      color: Color(0xFFE3F2FD),
    ),
    TipItem(
      icon: Icons.brightness_7,
      title: 'Banda Holográfica',
      description:
      'Busca una banda plateada o dorada que cambia de color cuando la mueves. '
          'En los billetes auténticos, esta banda tiene detalles que se ven claros y precisos. '
          'En los falsos, el efecto es opaco o mal impreso.',
      color: Color(0xFFFCE4EC),
    ),
    TipItem(
      icon: Icons.texture,
      title: 'Relieve Táctil',
      description:
      'Los billetes reales tienen zonas con relieve que puedes sentir al tocarlos. '
          'Especialmente en los números, la cara del personaje y elementos de seguridad. '
          'Los falsos son completamente lisos.',
      color: Color(0xFFF3E5F5),
    ),
    TipItem(
      icon: Icons.palette,
      title: 'Colores Nítidos y Degradados',
      description:
      'Los billetes auténticos tienen colores vivos y degradados suaves. '
          'Los falsos suelen tener colores desigües, líneas irregulares o manchas de tinta. '
          'Compara el color con otro billete que sepas que es real.',
      color: Color(0xFFE0F2F1),
    ),
    TipItem(
      icon: Icons.fingerprint,
      title: 'Marcas de Seguridad Microscópicas',
      description:
      'Algunos billetes tienen texto microscópico que solo se ve con lupa. '
          'Si tienes una lupa, busca estos detalles. Los falsificadores no pueden reproducir estas marcas con precisión.',
      color: Color(0xFFFFF3E0),
    ),
    TipItem(
      icon: Icons.shield,
      title: 'Tinta Variable',
      description:
      'Ciertos billetes tienen áreas de color variable: la tinta cambia de color según el ángulo de visión. '
          'Esto es muy difícil de falsificar. Los billetes falsos mantienen un color constante.',
      color: Color(0xFFE8F5E9),
    ),
    TipItem(
      icon: Icons.compare,
      title: 'Compara con Billetes Conocidos',
      description:
      'La mejor forma de detectar un billete falso es compararlo lado a lado con uno que sepas que es auténtico. '
          'Compara el peso, tamaño, textura, colores y elementos de seguridad.',
      color: Color(0xFFFCE4EC),
    ),
    TipItem(
      icon: Icons.info,
      title: 'Espacio en Blanco Uniforme',
      description:
      'Los billetes reales tienen márgenes y espacios en blanco uniformes. '
          'Los falsos a menudo tienen márgenes desigües, texto mal alineado o espacios irregulares.',
      color: Color(0xFFE1F5FE),
    ),
    TipItem(
      icon: Icons.print,
      title: 'Calidad de Impresión',
      description:
      'Observa la nitidez de los detalles. En billetes auténticos, la impresión es extremadamente nítida. '
          'En falsos, puedes ver puntos de impresión mal alineados o borrosos (efecto punteado).',
      color: Color(0xFFFFF9C4),
    ),
    TipItem(
      icon: Icons.touch_app,
      title: 'Siente la Textura',
      description:
      'Pasa tu dedo sobre diferentes partes del billete. '
          'Los reales tienen ligeras variaciones de textura. Los falsos son uniformes y lisos.',
      color: Color(0xFFDEBCCC),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: 'Consejos de Detección',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Introducción ────────────────────────────────────────────
            AccessibleWidget(
              description:
              'Introducción a los consejos de detección de billetes falsos',
              onActivate: () => _tts.speak(
                  'Aquí encontrarás diez consejos importantes para detectar billetes falsos.'),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primaryLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cómo Detectar Billetes Falsos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Aprende a identificar características de seguridad que los billetes auténticos tienen y los falsos no pueden reproducir fácilmente.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Lista de tips ──────────────────────────────────────────
            ...List.generate(tips.length, (index) {
              final tip = tips[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildTipCard(tip, index),
              );
            }),

            const SizedBox(height: 20),

            // ── Conclusión ─────────────────────────────────────────────
            AccessibleWidget(
              description: 'Conclusión de consejos de detección',
              onActivate: () => _tts.speak(
                  'Recuerda: cuando tengas dudas sobre un billete, llévalo a un banco o autoridad. '
                      'Es mejor estar seguro que disculpado.'),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.success),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle,
                            color: AppTheme.success, size: 24),
                        const SizedBox(width: 10),
                        const Text(
                          'Consejo Final',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.success,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Cuando tengas dudas sobre un billete, llévalo a un banco o autoridad. '
                          'Es mejor estar seguro que disculpado. Usa Visionary Cash Check como una herramienta de apoyo.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTipCard(TipItem tip, int index) {
    return AccessibleWidget(
      description:
      '${tip.title}. ${tip.description}',
      onActivate: () => _tts.speak('${tip.title}. ${tip.description}'),
      child: Container(
        decoration: BoxDecoration(
          color: tip.color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.primary.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    tip.icon,
                    color: AppTheme.textOnPrimary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Consejo ${index + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary.withOpacity(0.7),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              tip.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tip.description,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textPrimary.withOpacity(0.85),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Modelo para los tips ────────────────────────────────────────────────────
class TipItem {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  TipItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}