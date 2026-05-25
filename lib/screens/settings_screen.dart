import 'package:flutter/material.dart';
import '../widgets/accessible_widget.dart';
import '../widgets/custom_app_bar.dart';
import '../services/tts_service.dart';
import '../services/accessibility_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TTSService _tts = TTSService();
  final AccessibilityService _accessibility = AccessibilityService();
  final SettingsService _settings = SettingsService();

  bool _doubleClickEnabled = true;
  bool _ttsEnabled = true;
  bool _hapticsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final doubleClick = await _settings.isDoubleClickEnabled();
    final tts = await _settings.isTTSEnabled();
    final haptics = await _settings.isHapticsEnabled();

    setState(() {
      _doubleClickEnabled = doubleClick;
      _ttsEnabled = tts;
      _hapticsEnabled = haptics;
    });

    await _tts.speak('Configuración cargada');
  }

  Future<void> _toggleDoubleClick(bool value) async {
    await _settings.setDoubleClickEnabled(value);
    setState(() => _doubleClickEnabled = value);
    await _tts.speak(
      'Doble toque ${value ? 'habilitado' : 'deshabilitado'}. '
          'Ahora necesitas ${value ? 'dos toques' : 'un solo toque'} para activar.',
    );
  }

  Future<void> _toggleTTS(bool value) async {
    await _settings.setTTSEnabled(value);
    setState(() => _ttsEnabled = value);
    if (value) {
      await _tts.speak('Asistente de voz activado');
    }
  }

  Future<void> _toggleHaptics(bool value) async {
    await _settings.setHapticsEnabled(value);
    setState(() => _hapticsEnabled = value);
    await _tts.speak(
        'Vibración ${value ? 'activada' : 'desactivada'}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: 'Configuración',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Accesibilidad',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSettingTile(
                    title: 'Doble Toque para Activar',
                    description: _doubleClickEnabled
                        ? 'Se requieren dos toques para activar botones'
                        : 'Un solo toque activa los botones',
                    value: _doubleClickEnabled,
                    onChanged: _toggleDoubleClick,
                  ),
                  const SizedBox(height: 12),
                  Divider(
                    color: AppTheme.divider,
                    height: 1,
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    title: 'Asistente de Voz (TTS)',
                    description: _ttsEnabled
                        ? 'La aplicación te hablará'
                        : 'El audio está desactivado',
                    value: _ttsEnabled,
                    onChanged: _toggleTTS,
                  ),
                  const SizedBox(height: 12),
                  Divider(
                    color: AppTheme.divider,
                    height: 1,
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    title: 'Vibración (Hápticos)',
                    description: _hapticsEnabled
                        ? 'El teléfono vibrará en acciones'
                        : 'Las vibraciones están desactivadas',
                    value: _hapticsEnabled,
                    onChanged: _toggleHaptics,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primaryLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '💡 Consejos',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• Doble Toque: Protege contra activaciones accidentales. '
                        'Toca una vez para escuchar, dos veces para activar.\n\n'
                        '• Asistente de Voz: Ideal para personas con discapacidad visual. '
                        'La app te indicará qué hacer.\n\n'
                        '• Vibración: Proporciona retroalimentación táctil al interactuar con la app.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textPrimary.withOpacity(0.8),
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(
                children: [
                  const Text(
                    'Visionary Cash Check',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Versión 1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    required String description,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return AccessibleWidget(
      description: '$title. ${value ? "Activado" : "Desactivado"}',
      onActivate: () => onChanged(!value),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primary,
          ),
        ],
      ),
    );
  }
}