import 'package:flutter/services.dart';
import 'settings_service.dart';

class HapticFeedbackService {
  static final HapticFeedbackService _instance = HapticFeedbackService._internal();

  factory HapticFeedbackService() => _instance;
  HapticFeedbackService._internal();

  final SettingsService _settingsService = SettingsService();
  bool _isEnabled = true;

  bool get isEnabled => _isEnabled;

  /// Inicializa el estado del servicio sincronizándolo con las preferencias del usuario
  Future<void> init() async {
    try {
      _isEnabled = await _settingsService.isHapticsEnabled();
    } catch (e) {
      _isEnabled = true; // Valor por defecto si falla el almacenamiento local
      print('⚠️ No se pudo inicializar HapticFeedbackService desde SharedPreferences: $e');
    }
  }

  /// Refresca dinámicamente el estado leyendo las preferencias actuales
  Future<void> refreshSettings() async {
    _isEnabled = await _settingsService.isHapticsEnabled();
  }

  /// Vibración simple (Taps estándar)
  Future<void> tap() async {
    if (!_isEnabled) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (e) {
      print('⚠️ Haptic feedback no disponible: $e');
    }
  }

  /// Vibración doble (Confirmaciones de acciones secundarias)
  Future<void> doubleTap() async {
    if (!_isEnabled) return;
    try {
      await HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 80));
      await HapticFeedback.mediumImpact();
    } catch (e) {
      print('⚠️ Haptic feedback no disponible: $e');
    }
  }

  /// Vibración de éxito (Detección o verificación correcta)
  Future<void> success() async {
    if (!_isEnabled) return;
    try {
      // Patrón de confirmación agradable: Ligero seguido de uno Pesado instantáneo
      await HapticFeedback.lightImpact();
      await Future.delayed(const Duration(milliseconds: 60));
      await HapticFeedback.heavyImpact();
    } catch (e) {
      print('⚠️ Haptic feedback no disponible: $e');
    }
  }

  /// Vibración de error (Billete sospechoso o error de hardware)
  Future<void> error() async {
    if (!_isEnabled) return;
    try {
      // Tres impactos pesados consecutivos y rápidos (sensación de alerta)
      for (int i = 0; i < 3; i++) {
        await HapticFeedback.heavyImpact();
        await Future.delayed(const Duration(milliseconds: 100));
      }
    } catch (e) {
      print('⚠️ Haptic feedback no disponible: $e');
    }
  }

  /// Patrón de denominación mejorado (Identificación táctil inequívoca)
  /// Diseñado estratégicamente variando intensidad, cantidad de pulsos y pausas.
  Future<void> playDenominationPattern(String denomination) async {
    if (!_isEnabled) return;

    try {
      // Normalizamos el string por si viene en diferentes formatos
      final cleanDenomination = denomination.toUpperCase().trim();

      switch (cleanDenomination) {
        case '1_USD':
        case '1 USD':
        case '1':
        // $1: Un solo pulso ligero (Rápido y discreto)
          await HapticFeedback.lightImpact();
          break;

        case '5_USD':
        case '5 USD':
        case '5':
        // $5: Dos pulsos medios intermitentes (Ritmo: tan-tan)
          await HapticFeedback.mediumImpact();
          await Future.delayed(const Duration(milliseconds: 150));
          await HapticFeedback.mediumImpact();
          break;

        case '10_USD':
        case '10 USD':
        case '10':
        // $10: Tres pulsos firmes con pausa estándar (Ritmo: tan-tan-tan)
          for (int i = 0; i < 3; i++) {
            await HapticFeedback.heavyImpact();
            if (i < 2) await Future.delayed(const Duration(milliseconds: 160));
          }
          break;

        case '20_USD':
        case '20 USD':
        case '20':
        // $20: Ráfaga rápida (Súper distinguible: trrrr)
          for (int i = 0; i < 4; i++) {
            await HapticFeedback.mediumImpact();
            if (i < 3) await Future.delayed(const Duration(milliseconds: 60));
          }
          break;

        case '50_USD':
        case '50 USD':
        case '50':
        // $50: Patrón sincopado (Dos pulsos rápidos, pausa larga, uno fuerte: ta-ta... ¡TAN!)
          await HapticFeedback.lightImpact();
          await Future.delayed(const Duration(milliseconds: 80));
          await HapticFeedback.lightImpact();
          await Future.delayed(const Duration(milliseconds: 250));
          await HapticFeedback.heavyImpact();
          break;

        case '100_USD':
        case '100 USD':
        case '100':
        // $100: Impactos continuos en crescendo táctil (Súper masivo)
          await HapticFeedback.mediumImpact();
          await Future.delayed(const Duration(milliseconds: 100));
          await HapticFeedback.heavyImpact();
          await Future.delayed(const Duration(milliseconds: 100));
          await HapticFeedback.heavyImpact();
          await Future.delayed(const Duration(milliseconds: 100));
          await HapticFeedback.heavyImpact();
          break;

        default:
        // Moneda desconocida o error de lectura: Vibración cíclica suave de advertencia
          await HapticFeedback.selectionClick();
      }
    } catch (e) {
      print('⚠️ Error al reproducir el patrón háptico de denominación: $e');
    }
  }

  /// Vibración de advertencia (Límites de cámara, mala iluminación, etc.)
  Future<void> warning() async {
    if (!_isEnabled) return;
    try {
      await HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 120));
      await HapticFeedback.lightImpact();
    } catch (e) {
      print('⚠️ Haptic feedback no disponible: $e');
    }
  }

  /// Selección (Navegación de UI en sliders o elementos accesibles)
  Future<void> selection() async {
    if (!_isEnabled) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (e) {
      print('⚠️ Haptic feedback no disponible: $e');
    }
  }

  /// Actualiza de forma interactiva y persiste el cambio en SharedPreferences
  Future<void> setEnabled(bool enabled) async {
    _isEnabled = enabled;
    await _settingsService.setHapticsEnabled(enabled);
    if (enabled) {
      await success();
    }
  }
}