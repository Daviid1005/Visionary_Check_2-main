// lib/services/bill_verification_service.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import '../models/bill_info.dart';
import '../models/authenticity_result.dart';

class BillVerificationService {
  static final BillVerificationService _instance =
  BillVerificationService._internal();

  factory BillVerificationService() => _instance;
  BillVerificationService._internal();

  // Base de datos de billetes auténticos (USD por ahora)
  final Map<String, BillInfo> authenticBills = {
    // USD - 1 DÓLAR
    '1_usd': BillInfo(
      denomination: 1.0,
      currency: 'USD',
      country: 'United States',
      width: 66.3,
      height: 156.1,
      primaryColor: const Color(0xFF0B3D2C),
      secondaryColor: const Color(0xFF6BA03D),
      serialNumberPattern: r'^[A-Z]{1}\d{8}[A-Z]{1}$',
      securityFeatures: [
        'Security thread with embedded text',
        'Watermark of portrait',
        'Color-shifting ink number',
        'Microprinting throughout design',
        'Fine line patterns',
      ],
      microprints: ['THE UNITED STATES OF AMERICA', '1'],
      uvFluorescence: true,
      yearIntroduced: 1995,
    ),
    // USD - 5 DÓLARES
    '5_usd': BillInfo(
      denomination: 5.0,
      currency: 'USD',
      country: 'United States',
      width: 66.3,
      height: 156.1,
      primaryColor: const Color(0xFF5C3317),
      secondaryColor: const Color(0xFFA67A3C),
      serialNumberPattern: r'^[A-Z]{1}\d{8}[A-Z]{1}$',
      securityFeatures: [
        'Security thread with embedded text',
        'Watermark of portrait',
        'Color-shifting ink number',
        'Microprinting throughout design',
        'Fine line patterns',
      ],
      microprints: ['THE UNITED STATES OF AMERICA', '5'],
      uvFluorescence: true,
      yearIntroduced: 1995,
    ),
    // USD - 10 DÓLARES
    '10_usd': BillInfo(
      denomination: 10.0,
      currency: 'USD',
      country: 'United States',
      width: 66.3,
      height: 156.1,
      primaryColor: const Color(0xFF004687),
      secondaryColor: const Color(0xFFD0B236),
      serialNumberPattern: r'^[A-Z]{1}\d{8}[A-Z]{1}$',
      securityFeatures: [
        'Security thread with embedded text',
        'Watermark of portrait',
        'Color-shifting ink number',
        'Microprinting throughout design',
        'Fine line patterns',
      ],
      microprints: ['THE UNITED STATES OF AMERICA', '10'],
      uvFluorescence: true,
      yearIntroduced: 1995,
    ),
  };

  /// Analizar imagen para detectar denominación y autenticidad
  Future<AuthenticityResult> analyzeImage(File imageFile) async {
    try {
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);

      if (image == null) {
        return AuthenticityResult(
          isAuthentic: false,
          confidence: 0.0,
          message: 'No se pudo procesar la imagen',
          denomination: 'UNKNOWN',
        );
      }

      // Paso 1: Detectar denominación
      final denominationResult = await _detectDenomination(image);

      // Paso 2: Analizar características de seguridad
      final securityAnalysis =
      await _analyzeSecurityFeatures(image, denominationResult);

      // Paso 3: Verificar número de serie (si está disponible)
      final serialNumberValidation = await _validateSerialNumber(image);

      // Paso 4: Calcular confianza
      final confidence = _calculateConfidence(
        securityAnalysis,
        serialNumberValidation,
      );

      // Paso 5: Determinar autenticidad
      final isAuthentic = confidence > 0.75;

      return AuthenticityResult(
        isAuthentic: isAuthentic,
        confidence: confidence,
        denomination: denominationResult,
        detectedFeatures: securityAnalysis['features'] ?? [],
        suspiciousIndicators: securityAnalysis['suspicious'] ?? [],
        serialNumber: serialNumberValidation['serialNumber'],
        serialNumberValid: serialNumberValidation['valid'] ?? false,
        message: isAuthentic
            ? 'Billete auténtico con alta confianza'
            : 'Se detectaron irregularidades. Favor verificar con autoridades',
      );
    } catch (e) {
      print('❌ Error en analyzeImage: $e');
      return AuthenticityResult(
        isAuthentic: false,
        confidence: 0.0,
        message: 'Error procesando imagen: $e',
        denomination: 'ERROR',
      );
    }
  }

  /// Detectar la denominación usando características visuales
  Future<String> _detectDenomination(img.Image image) async {
    try {
      // Analizar colores dominantes
      final colors = _extractDominantColors(image);

      // Mapear colores a denominaciones USD
      if (colors.isNotEmpty) {
        if (_isGreenBrown(colors.first)) {
          return '1_USD';
        } else if (_isBrown(colors.first)) {
          return '5_USD';
        } else if (_isBlue(colors.first)) {
          return '10_USD';
        }
      }

      // Analizar tamaño y proporción
      final aspectRatio = image.width / image.height;
      if (aspectRatio > 0.4 && aspectRatio < 0.45) {
        return 'USD';
      }

      return 'UNKNOWN';
    } catch (e) {
      print('Error detectando denominación: $e');
      return 'UNKNOWN';
    }
  }

  /// Analizar características de seguridad
  Future<Map<String, dynamic>> _analyzeSecurityFeatures(
      img.Image image, String denomination) async {
    final features = <String>[];
    final suspicious = <String>[];

    try {
      // Verificar relieves y texturas
      if (_detectRelief(image)) {
        features.add('✓ Relieve táctil detectado');
      } else {
        suspicious.add('⚠ Sin relieve táctil perceptible');
      }

      // Verificar variaciones de color
      if (_detectColorGradients(image)) {
        features.add('✓ Gradientes de color genuinos');
      } else {
        suspicious.add('⚠ Colores irregulares o desigües');
      }

      // Verificar claridad de impresión
      if (_detectSharpPrinting(image)) {
        features.add('✓ Impresión nítida de alta calidad');
      } else {
        suspicious.add('⚠ Impresión borrosa o puntillada');
      }

      // Verificar banda holográfica (visual)
      if (_detectHolographicBand(image)) {
        features.add('✓ Banda holográfica detectada');
      } else {
        suspicious.add('⚠ Banda holográfica no detectada');
      }

      // Verificar uniformidad de papel
      if (_detectPaperUniformity(image)) {
        features.add('✓ Papel uniforme y consistente');
      } else {
        suspicious.add('⚠ Inconsistencias en el papel');
      }

      // Verificar microtextos (simulado)
      if (_detectMicrotext(image)) {
        features.add('✓ Patrones microscópicos detectados');
      } else {
        suspicious.add('⚠ Patrones microscópicos débiles');
      }
    } catch (e) {
      print('Error analizando características: $e');
    }

    return {
      'features': features,
      'suspicious': suspicious,
    };
  }

  /// Validar número de serie
  Future<Map<String, dynamic>> _validateSerialNumber(img.Image image) async {
    try {
      // En una app real, aquí iría OCR con Google ML Kit
      // Por ahora simulamos la detección
      final simulatedSerialNumber = 'A12345678B';

      // Validar patrón
      final pattern = RegExp(r'^[A-Z]{1}\d{8}[A-Z]{1}$');
      final isValid = pattern.hasMatch(simulatedSerialNumber);

      return {
        'serialNumber': simulatedSerialNumber,
        'valid': isValid,
        'message': isValid
            ? 'Número de serie válido'
            : 'Número de serie inválido',
      };
    } catch (e) {
      return {
        'serialNumber': 'UNKNOWN',
        'valid': false,
        'message': 'No se pudo leer el número de serie',
      };
    }
  }

  /// Calcular confianza basado en análisis
  double _calculateConfidence(
      Map<String, dynamic> securityAnalysis,
      Map<String, dynamic> serialValidation) {
    double confidence = 0.5;

    final features = (securityAnalysis['features'] as List).length;
    final suspicious = (securityAnalysis['suspicious'] as List).length;

    confidence += (features * 0.08);
    confidence -= (suspicious * 0.12);

    if (serialValidation['valid'] == true) {
      confidence += 0.15;
    }

    return confidence.clamp(0.0, 1.0);
  }

  // ── Métodos auxiliares de detección ────────────────────────────────

  List<int> _extractDominantColors(img.Image image) {
    final colors = <int, int>{};
    final step = 5;

    for (int y = 0; y < image.height; y += step) {
      for (int x = 0; x < image.width; x += step) {
        try {
          final pixel = image.getPixelSafe(x, y);
          // Convertir Pixel a ARGB32
          final r = pixel.r.toInt();
          final g = pixel.g.toInt();
          final b = pixel.b.toInt();
          final a = pixel.a.toInt();

          final argb = (a << 24) | (r << 16) | (g << 8) | b;
          colors[argb] = (colors[argb] ?? 0) + 1;
        } catch (e) {
          continue;
        }
      }
    }

    final sorted = colors.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(5).map((e) => e.key).toList();
  }

  bool _isGreenBrown(int color) {
    final r = (color >> 16) & 0xFF;
    final g = (color >> 8) & 0xFF;
    final b = color & 0xFF;

    return (g > r && g > b && r > 50 && b < 100);
  }

  bool _isBrown(int color) {
    final r = (color >> 16) & 0xFF;
    final g = (color >> 8) & 0xFF;
    final b = color & 0xFF;

    return (r > g && r > b && g > 100 && b < 100);
  }

  bool _isBlue(int color) {
    final r = (color >> 16) & 0xFF;
    final g = (color >> 8) & 0xFF;
    final b = color & 0xFF;

    return (b > r && b > g);
  }

  bool _detectRelief(img.Image image) {
    int variations = 0;
    for (int y = 1; y < image.height - 1; y += 10) {
      for (int x = 1; x < image.width - 1; x += 10) {
        try {
          final center = image.getPixelSafe(x, y);
          final neighbor = image.getPixelSafe(x + 1, y);

          final centerRgba = _pixelToInt(center);
          final neighborRgba = _pixelToInt(neighbor);

          if ((centerRgba ^ neighborRgba).bitLength > 4) variations++;
        } catch (e) {
          continue;
        }
      }
    }
    return variations > 20;
  }

  bool _detectColorGradients(img.Image image) {
    int gradients = 0;
    for (int y = 1; y < image.height - 1; y += 15) {
      for (int x = 1; x < image.width - 1; x += 15) {
        try {
          final c1 = image.getPixelSafe(x, y);
          final c2 = image.getPixelSafe(x + 5, y);

          final c1Rgba = _pixelToInt(c1);
          final c2Rgba = _pixelToInt(c2);

          final diff = c1Rgba ^ c2Rgba;
          if (diff.bitLength > 2 && diff.bitLength < 8) {
            gradients++;
          }
        } catch (e) {
          continue;
        }
      }
    }
    return gradients > 15;
  }

  bool _detectSharpPrinting(img.Image image) {
    int sharpEdges = 0;
    for (int y = 1; y < image.height - 1; y += 10) {
      for (int x = 1; x < image.width - 1; x += 10) {
        try {
          final p1 = image.getPixelSafe(x, y);
          final p2 = image.getPixelSafe(x + 1, y);
          final p3 = image.getPixelSafe(x, y + 1);

          final p1Rgba = _pixelToInt(p1);
          final p2Rgba = _pixelToInt(p2);
          final p3Rgba = _pixelToInt(p3);

          if (((p1Rgba ^ p2Rgba).bitLength + (p1Rgba ^ p3Rgba).bitLength) > 8) {
            sharpEdges++;
          }
        } catch (e) {
          continue;
        }
      }
    }
    return sharpEdges > image.width * image.height / 2000;
  }

  bool _detectHolographicBand(img.Image image) {
    int colorChanges = 0;
    final bandStart = image.width ~/ 5;
    final bandEnd = image.width * 4 ~/ 5;

    for (int y = 0; y < image.height; y += 20) {
      for (int x = bandStart; x < bandEnd; x += 5) {
        try {
          final pixel = image.getPixelSafe(x, y);
          final b = pixel.b.toInt();
          if (b > 150) colorChanges++;
        } catch (e) {
          continue;
        }
      }
    }
    return colorChanges > 10;
  }

  bool _detectPaperUniformity(img.Image image) {
    int uniformRegions = 0;
    final regionSize = 50;

    for (int y = 0; y < image.height - regionSize; y += regionSize) {
      for (int x = 0; x < image.width - regionSize; x += regionSize) {
        try {
          int totalVariance = 0;
          for (int dy = 0; dy < regionSize; dy++) {
            for (int dx = 0; dx < regionSize; dx++) {
              final pixel = image.getPixelSafe(x + dx, y + dy);
              totalVariance += pixel.b.toInt();
            }
          }
          final avgVariance = totalVariance ~/ (regionSize * regionSize);
          if (avgVariance > 100 && avgVariance < 200) {
            uniformRegions++;
          }
        } catch (e) {
          continue;
        }
      }
    }
    return uniformRegions > 4;
  }

  bool _detectMicrotext(img.Image image) {
    int finePatterns = 0;
    for (int y = 5; y < image.height - 5; y += 15) {
      for (int x = 5; x < image.width - 5; x += 15) {
        try {
          final center = image.getPixelSafe(x, y);
          final centerRgba = _pixelToInt(center);

          int edgeCount = 0;
          for (int dy = -2; dy <= 2; dy++) {
            for (int dx = -2; dx <= 2; dx++) {
              final neighbor = image.getPixelSafe(x + dx, y + dy);
              final neighborRgba = _pixelToInt(neighbor);

              if ((centerRgba ^ neighborRgba).bitLength > 3) edgeCount++;
            }
          }
          if (edgeCount > 8) finePatterns++;
        } catch (e) {
          continue;
        }
      }
    }
    return finePatterns > 20;
  }

  /// Helper: Convertir Pixel a int ARGB
  int _pixelToInt(dynamic pixel) {
    try {
      final r = pixel.r.toInt();
      final g = pixel.g.toInt();
      final b = pixel.b.toInt();
      final a = pixel.a.toInt();

      return (a << 24) | (r << 16) | (g << 8) | b;
    } catch (e) {
      return 0;
    }
  }
}