import 'dart:io';
import 'dart:typed_data';
import 'dart:math'; // ← AGREGAR ESTA LÍNEA
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import '../models/bill_scan_analysis.dart';

class AdvancedVisionService {
  static final AdvancedVisionService _instance =
  AdvancedVisionService._internal();

  factory AdvancedVisionService() => _instance;
  AdvancedVisionService._internal();

  /// Analizar billete con enfoque en características de seguridad
  Future<BillScanAnalysis> analyzeBillSecurity(
      File imageFile,
      String billType,
      String serialNumber,
      ) async {
    try {
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);

      if (image == null) {
        return _createFailedAnalysis();
      }

      // Detectar cada característica de seguridad
      final microprinting = _analyzeMicroprinting(image);
      final watermark = _analyzeWatermark(image);
      final securityThread = _analyzeSecurityThread(image);
      final relief = _analyzeRelief(image);
      final colorShift = _analyzeColorShift(image);
      final paperTexture = _analyzePaperTexture(image);

      final features = [
        microprinting,
        watermark,
        securityThread,
        relief,
        colorShift,
        paperTexture,
      ];

      // Análisis detallado por aspecto
      final detailedAnalysis = [
        _analyzeColors(image),
        _analyzeClarity(image),
        _analyzePatterns(image),
        _analyzeEdges(image),
      ];

      // Calcular confianza general
      final averageConfidence = features.fold<double>(
        0,
            (sum, feature) => sum + feature.confidence,
      ) / features.length;

      return BillScanAnalysis(
        billType: billType,
        serialNumber: serialNumber,
        serialNumberValid: _validateSerialNumber(serialNumber, billType),
        securityFeatures: features,
        detailedAnalysis: detailedAnalysis,
        overallConfidence: averageConfidence,
      );
    } catch (e) {
      print('Error en análisis avanzado: $e');
      return _createFailedAnalysis();
    }
  }

  /// Detectar microimpresiones
  SecurityFeatureDetection _analyzeMicroprinting(img.Image image) {
    try {
      final sharpness = _calculateSharpness(image);
      final thinLines = _detectThinLines(image);

      final detected = sharpness > 0.7 && thinLines > 50;
      final confidence = (sharpness + (thinLines / 100).clamp(0.0, 1.0)) / 2;

      return SecurityFeatureDetection(
        featureName: 'microprinting',
        detected: detected,
        confidence: confidence,
        location: 'full',
        description: detected
            ? 'Microimpresiones nítidas detectadas en todo el billete'
            : 'Microimpresiones no claras o borrosas',
        tips: [
          'Usa zoom máximo de tu cámara',
          'Ilumina con luz LED blanca',
          'Busca textos pequeños nítidos como "USA" o números',
          'En falsificaciones, el texto se ve borroso o pixelado',
        ],
      );
    } catch (e) {
      return SecurityFeatureDetection(
        featureName: 'microprinting',
        detected: false,
        confidence: 0.0,
        location: 'unknown',
        description: 'Error analizando microimpresiones',
        tips: [],
      );
    }
  }

  /// Detectar marca de agua
  SecurityFeatureDetection _analyzeWatermark(img.Image image) {
    try {
      final lightVariation = _detectLightVariation(image);
      final pattern = _detectWatermarkPattern(image);

      final detected = lightVariation > 0.6 && pattern > 0.5;
      final confidence = (lightVariation + pattern) / 2;

      return SecurityFeatureDetection(
        featureName: 'watermark',
        detected: detected,
        confidence: confidence,
        location: 'center',
        description: detected
            ? 'Marca de agua visible detectada'
            : 'Marca de agua débil o no detectada',
        tips: [
          'Coloca el billete a contraluz',
          'Usa linterna de otro teléfono detrás del billete',
          'La marca debe coincidir con el personaje del retrato',
          'Busca variaciones sutiles de luz, no manchas oscuras',
        ],
      );
    } catch (e) {
      return SecurityFeatureDetection(
        featureName: 'watermark',
        detected: false,
        confidence: 0.0,
        location: 'unknown',
        description: 'Error analizando marca de agua',
        tips: [],
      );
    }
  }

  /// Detectar hilo de seguridad
  SecurityFeatureDetection _analyzeSecurityThread(img.Image image) {
    try {
      final verticalElements = _detectVerticalLines(image);
      final embeddedPattern = _detectEmbeddedPattern(image);

      final detected = verticalElements > 0.6 && embeddedPattern > 0.5;
      final confidence = (verticalElements + embeddedPattern) / 2;

      return SecurityFeatureDetection(
        featureName: 'security_thread',
        detected: detected,
        confidence: confidence,
        location: 'full',
        description: detected
            ? 'Hilo de seguridad incrustado detectado'
            : 'Hilo de seguridad no detectado o sospechoso',
        tips: [
          'Mira el billete a trasluz (contraluz)',
          'Busca una franja vertical que cruce el billete',
          'En dólares, debe tener texto con el valor del billete',
          'Si está pintada sobre el papel, es falsa',
          'El hilo debe estar incrustado dentro del papel',
        ],
      );
    } catch (e) {
      return SecurityFeatureDetection(
        featureName: 'security_thread',
        detected: false,
        confidence: 0.0,
        location: 'unknown',
        description: 'Error analizando hilo de seguridad',
        tips: [],
      );
    }
  }

  /// Detectar relieves
  SecurityFeatureDetection _analyzeRelief(img.Image image) {
    try {
      final textureVariation = _detectTextureVariation(image);
      final edgeSharpness = _detectEdgeSharpness(image);

      final detected = textureVariation > 0.6 && edgeSharpness > 0.6;
      final confidence = (textureVariation + edgeSharpness) / 2;

      return SecurityFeatureDetection(
        featureName: 'relief',
        detected: detected,
        confidence: confidence,
        location: 'center',
        description: detected
            ? 'Relieves detectados en el retrato'
            : 'Relieves no detectados',
        tips: [
          'Toca el billete con tus dedos en el retrato',
          'Debe sentirse rugosidad sutil pero notable',
          'Usa luz lateral (rasante) para ver el relieve',
          'En falsificaciones, es completamente liso',
        ],
      );
    } catch (e) {
      return SecurityFeatureDetection(
        featureName: 'relief',
        detected: false,
        confidence: 0.0,
        location: 'unknown',
        description: 'Error analizando relieves',
        tips: [],
      );
    }
  }

  /// Detectar cambio de color (Color-shifting ink)
  SecurityFeatureDetection _analyzeColorShift(img.Image image) {
    try {
      final colorVariation = _detectColorVariation(image);
      final shiftingArea = _detectShiftingAreas(image);

      final detected = colorVariation > 0.7 && shiftingArea > 0.5;
      final confidence = (colorVariation + shiftingArea) / 2;

      return SecurityFeatureDetection(
        featureName: 'color_shift',
        detected: detected,
        confidence: confidence,
        location: 'center',
        description: detected
            ? 'Tinta variable detectada'
            : 'Sin cambio de color detectado',
        tips: [
          'Rota el billete bajo luz',
          'Busca un número que cambie de color',
          'Típicamente en la esquina inferior derecha',
          'El color debe variar según el ángulo de visión',
        ],
      );
    } catch (e) {
      return SecurityFeatureDetection(
        featureName: 'color_shift',
        detected: false,
        confidence: 0.0,
        location: 'unknown',
        description: 'Error analizando color variable',
        tips: [],
      );
    }
  }

  /// Detectar textura del papel
  SecurityFeatureDetection _analyzePaperTexture(img.Image image) {
    try {
      final uniformity = _detectPaperUniformity(image);
      final clothContent = _detectClothContent(image);

      final detected = uniformity > 0.7 && clothContent > 0.6;
      final confidence = (uniformity + clothContent) / 2;

      return SecurityFeatureDetection(
        featureName: 'paper_texture',
        detected: detected,
        confidence: confidence,
        location: 'full',
        description: detected
            ? 'Textura de papel genuine detectada'
            : 'Textura de papel sospechosa',
        tips: [
          'Siente el billete: debe ser áspero',
          'El papel debe ser de algodón y lino (no papel común)',
          'Toca los bordes: deben estar deshilachados naturalmente',
          'El papel genuine es resistente al agua',
        ],
      );
    } catch (e) {
      return SecurityFeatureDetection(
        featureName: 'paper_texture',
        detected: false,
        confidence: 0.0,
        location: 'unknown',
        description: 'Error analizando textura de papel',
        tips: [],
      );
    }
  }

  // ── Análisis detallado por aspecto ──────────────────────────────

  DetailAnalysis _analyzeColors(img.Image image) {
    try {
      final dominantColors = _extractDominantColors(image);
      final colorBalance = _analyzeColorBalance(image);

      final isGenuine = colorBalance > 0.65;

      return DetailAnalysis(
        aspect: 'Colores',
        observation: dominantColors.isNotEmpty
            ? 'Colores detectados: ${dominantColors.join(", ")}'
            : 'No se detectaron colores claros',
        isGenuine: isGenuine,
        confidence: colorBalance,
        recommendation: isGenuine
            ? 'Los colores parecen auténticos y bien distribuidos'
            : 'Los colores parecen desigües o artificiales',
      );
    } catch (e) {
      return DetailAnalysis(
        aspect: 'Colores',
        observation: 'Error analizando colores',
        isGenuine: false,
        confidence: 0.0,
        recommendation: 'Error en análisis',
      );
    }
  }

  DetailAnalysis _analyzeClarity(img.Image image) {
    try {
      final sharpness = _calculateSharpness(image);
      final contrast = _analyzeContrast(image);

      final isGenuine = sharpness > 0.7 && contrast > 0.6;
      final confidence = (sharpness + contrast) / 2;

      return DetailAnalysis(
        aspect: 'Nitidez',
        observation:
        'Nitidez: ${(sharpness * 100).toStringAsFixed(0)}%, Contraste: ${(contrast * 100).toStringAsFixed(0)}%',
        isGenuine: isGenuine,
        confidence: confidence,
        recommendation: isGenuine
            ? 'La impresión es clara y de alta calidad'
            : 'La impresión parece borrosa o pixelada',
      );
    } catch (e) {
      return DetailAnalysis(
        aspect: 'Nitidez',
        observation: 'Error analizando nitidez',
        isGenuine: false,
        confidence: 0.0,
        recommendation: 'Error en análisis',
      );
    }
  }

  DetailAnalysis _analyzePatterns(img.Image image) {
    try {
      final finLines = _detectThinLines(image);
      final complexity = _analyzePatternComplexity(image);

      final isGenuine = finLines > 30 && complexity > 0.6;
      final confidence = (finLines / 100).clamp(0.0, 1.0) * complexity;

      return DetailAnalysis(
        aspect: 'Patrones',
        observation:
        'Líneas finas detectadas: $finLines, Complejidad: ${(complexity * 100).toStringAsFixed(0)}%',
        isGenuine: isGenuine,
        confidence: confidence,
        recommendation: isGenuine
            ? 'Los patrones son complejos y detallados'
            : 'Los patrones parecen simples o inconsistentes',
      );
    } catch (e) {
      return DetailAnalysis(
        aspect: 'Patrones',
        observation: 'Error analizando patrones',
        isGenuine: false,
        confidence: 0.0,
        recommendation: 'Error en análisis',
      );
    }
  }

  DetailAnalysis _analyzeEdges(img.Image image) {
    try {
      final edgeQuality = _detectEdgeQuality(image);
      final alignment = _detectAlignment(image);

      final isGenuine = edgeQuality > 0.65 && alignment > 0.7;
      final confidence = (edgeQuality + alignment) / 2;

      return DetailAnalysis(
        aspect: 'Bordes y Alineación',
        observation:
        'Calidad de bordes: ${(edgeQuality * 100).toStringAsFixed(0)}%, Alineación: ${(alignment * 100).toStringAsFixed(0)}%',
        isGenuine: isGenuine,
        confidence: confidence,
        recommendation: isGenuine
            ? 'Los bordes están bien alineados'
            : 'Los bordes o alineación parecen desiguales',
      );
    } catch (e) {
      return DetailAnalysis(
        aspect: 'Bordes y Alineación',
        observation: 'Error analizando bordes',
        isGenuine: false,
        confidence: 0.0,
        recommendation: 'Error en análisis',
      );
    }
  }

  // ── Métodos auxiliares de detección ────────────────────────────────

  double _calculateSharpness(img.Image image) {
    try {
      int sharpPixels = 0;
      int totalPixels = 0;

      for (int y = 1; y < image.height - 1; y += 5) {
        for (int x = 1; x < image.width - 1; x += 5) {
          final center = _getPixelValue(image, x, y);
          final neighbor = _getPixelValue(image, x + 1, y);

          if ((center - neighbor).abs() > 20) {
            sharpPixels++;
          }
          totalPixels++;
        }
      }

      return totalPixels > 0
          ? (sharpPixels / totalPixels).clamp(0.0, 1.0)
          : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  int _detectThinLines(img.Image image) {
    try {
      int thinLines = 0;

      for (int y = 1; y < image.height - 1; y += 10) {
        for (int x = 1; x < image.width - 1; x += 10) {
          final curr = _getPixelValue(image, x, y);
          final right = _getPixelValue(image, x + 1, y);
          final down = _getPixelValue(image, x, y + 1);

          if ((curr - right).abs() > 30 && (curr - down).abs() > 30) {
            thinLines++;
          }
        }
      }

      return thinLines;
    } catch (e) {
      return 0;
    }
  }

  double _detectLightVariation(img.Image image) {
    try {
      int variations = 0;
      int total = 0;

      for (int y = 0; y < image.height; y += 10) {
        for (int x = 0; x < image.width; x += 10) {
          final value = _getPixelValue(image, x, y);
          if (value > 80 && value < 180) {
            variations++;
          }
          total++;
        }
      }

      return total > 0 ? (variations / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _detectWatermarkPattern(img.Image image) {
    try {
      int patterns = 0;
      int total = 0;

      // Buscar gradientes suaves característicos de marcas de agua
      for (int y = 10; y < image.height - 10; y += 15) {
        for (int x = 10; x < image.width - 10; x += 15) {
          final center = _getPixelValue(image, x, y);
          final surround = [
            _getPixelValue(image, x - 5, y),
            _getPixelValue(image, x + 5, y),
            _getPixelValue(image, x, y - 5),
            _getPixelValue(image, x, y + 5),
          ];

          final avg = surround.fold(0, (a, b) => a + b) ~/ 4;
          if ((center - avg).abs() > 10 && (center - avg).abs() < 50) {
            patterns++;
          }
          total++;
        }
      }

      return total > 0 ? (patterns / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _detectVerticalLines(img.Image image) {
    try {
      int verticalLines = 0;
      int total = 0;

      for (int y = 0; y < image.height - 1; y += 10) {
        for (int x = 0; x < image.width; x += 10) {
          final top = _getPixelValue(image, x, y);
          final bottom = _getPixelValue(image, x, y + 1);

          if ((top - bottom).abs() > 20) {
            verticalLines++;
          }
          total++;
        }
      }

      return total > 0 ? (verticalLines / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _detectEmbeddedPattern(img.Image image) {
    try {
      int embedded = 0;
      int total = 0;

      // Buscar variaciones que indiquen patrón incrustado
      for (int y = 0; y < image.height - 2; y += 10) {
        for (int x = 0; x < image.width - 2; x += 10) {
          final p1 = _getPixelValue(image, x, y);
          final p2 = _getPixelValue(image, x + 1, y);
          final p3 = _getPixelValue(image, x + 2, y);

          if ((p1 - p2).abs() > 15 && (p2 - p3).abs() > 15) {
            embedded++;
          }
          total++;
        }
      }

      return total > 0 ? (embedded / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _detectTextureVariation(img.Image image) {
    try {
      int variations = 0;
      int total = 0;

      for (int y = 5; y < image.height - 5; y += 20) {
        for (int x = 5; x < image.width - 5; x += 20) {
          final center = _getPixelValue(image, x, y);
          final neighbors = [
            _getPixelValue(image, x - 5, y),
            _getPixelValue(image, x + 5, y),
            _getPixelValue(image, x, y - 5),
            _getPixelValue(image, x, y + 5),
          ];

          int differences = 0;
          for (final neighbor in neighbors) {
            if ((center - neighbor).abs() > 10) {
              differences++;
            }
          }

          if (differences > 2) {
            variations++;
          }
          total++;
        }
      }

      return total > 0 ? (variations / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _detectEdgeSharpness(img.Image image) {
    try {
      int sharpEdges = 0;
      int total = 0;

      for (int y = 1; y < image.height - 1; y += 10) {
        for (int x = 1; x < image.width - 1; x += 10) {
          final center = _getPixelValue(image, x, y);
          final neighbors = [
            _getPixelValue(image, x - 1, y),
            _getPixelValue(image, x + 1, y),
            _getPixelValue(image, x, y - 1),
            _getPixelValue(image, x, y + 1),
          ];

          int sharpCount = 0;
          for (final neighbor in neighbors) {
            if ((center - neighbor).abs() > 30) {
              sharpCount++;
            }
          }

          if (sharpCount > 2) {
            sharpEdges++;
          }
          total++;
        }
      }

      return total > 0 ? (sharpEdges / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _detectColorVariation(img.Image image) {
    try {
      final colors = _extractColorMap(image);
      return (colors.length / 100).clamp(0.0, 1.0);
    } catch (e) {
      return 0.0;
    }
  }

  double _detectShiftingAreas(img.Image image) {
    try {
      int shiftingAreas = 0;
      int total = 0;

      for (int y = 0; y < image.height - 10; y += 20) {
        for (int x = 0; x < image.width - 10; x += 20) {
          final c1 = _getPixelColor(image, x, y);
          final c2 = _getPixelColor(image, x + 10, y);

          if (_colorDistance(c1, c2) > 30) {
            shiftingAreas++;
          }
          total++;
        }
      }

      return total > 0 ? (shiftingAreas / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _detectPaperUniformity(img.Image image) {
    try {
      int uniformRegions = 0;
      int total = 0;

      for (int y = 0; y < image.height - 50; y += 50) {
        for (int x = 0; x < image.width - 50; x += 50) {
          int variance = 0;
          int count = 0;

          for (int dy = 0; dy < 50; dy += 5) {
            for (int dx = 0; dx < 50; dx += 5) {
              variance += _getPixelValue(image, x + dx, y + dy);
              count++;
            }
          }

          final avg = count > 0 ? variance ~/ count : 0;
          if (avg > 80 && avg < 200) {
            uniformRegions++;
          }
          total++;
        }
      }

      return total > 0 ? (uniformRegions / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _detectClothContent(img.Image image) {
    try {
      int clothPixels = 0;
      int total = 0;

      // El algodón y lino tienen una textura característica
      for (int y = 5; y < image.height - 5; y += 10) {
        for (int x = 5; x < image.width - 5; x += 10) {
          final pixelValue = _getPixelValue(image, x, y);
          final variance = _getLocalVariance(image, x, y);

          if (variance > 10 && variance < 50) {
            clothPixels++;
          }
          total++;
        }
      }

      return total > 0 ? (clothPixels / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _analyzeColorBalance(img.Image image) {
    try {
      final colors = _extractColorMap(image);
      int balancedColors = 0;

      for (final count in colors.values) {
        if (count > 100 && count < 10000) {
          balancedColors++;
        }
      }

      return (balancedColors / colors.length).clamp(0.0, 1.0);
    } catch (e) {
      return 0.0;
    }
  }

  double _analyzeContrast(img.Image image) {
    try {
      int highContrast = 0;
      int total = 0;

      for (int y = 1; y < image.height - 1; y += 10) {
        for (int x = 1; x < image.width - 1; x += 10) {
          final center = _getPixelValue(image, x, y);
          final neighbors = [
            _getPixelValue(image, x - 1, y),
            _getPixelValue(image, x + 1, y),
            _getPixelValue(image, x, y - 1),
            _getPixelValue(image, x, y + 1),
          ];

          for (final neighbor in neighbors) {
            if ((center - neighbor).abs() > 40) {
              highContrast++;
            }
          }
          total += 4;
        }
      }

      return total > 0 ? (highContrast / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  int _analyzePatternComplexity(img.Image image) {
    try {
      int complexity = 0;

      for (int y = 5; y < image.height - 5; y += 15) {
        for (int x = 5; x < image.width - 5; x += 15) {
          int transitions = 0;

          for (int dy = -2; dy <= 2; dy++) {
            for (int dx = -2; dx <= 2; dx++) {
              if (dy == 0 && dx == 0) continue;

              final center = _getPixelValue(image, x, y);
              final neighbor =
              _getPixelValue(image, x + dx, y + dy);

              if ((center - neighbor).abs() > 15) {
                transitions++;
              }
            }
          }

          if (transitions > 8) {
            complexity++;
          }
        }
      }

      return complexity;
    } catch (e) {
      return 0;
    }
  }

  double _detectEdgeQuality(img.Image image) {
    try {
      int qualityEdges = 0;
      int total = 0;

      // Verificar bordes del billete
      for (int y = 5; y < image.height - 5; y += 50) {
        final left = _getPixelValue(image, 5, y);
        final right = _getPixelValue(image, image.width - 5, y);

        if (left < 50 || right < 50) {
          qualityEdges++;
        }
        total++;
      }

      return total > 0 ? (qualityEdges / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _detectAlignment(img.Image image) {
    try {
      int aligned = 0;
      int total = 0;

      // Verificar alineación vertical y horizontal
      for (int y = 0; y < image.height - 1; y += 100) {
        for (int x = 0; x < image.width - 1; x += 100) {
          final topLeft = _getPixelValue(image, x, y);
          final topRight = _getPixelValue(image, image.width - 1 - x, y);
          final bottomLeft = _getPixelValue(image, x, image.height - 1 - y);
          final bottomRight = _getPixelValue(image, image.width - 1 - x,
              image.height - 1 - y);

          if ((topLeft - topRight).abs() < 20 &&
              (bottomLeft - bottomRight).abs() < 20) {
            aligned++;
          }
          total++;
        }
      }

      return total > 0 ? (aligned / total).clamp(0.0, 1.0) : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  List<String> _extractDominantColors(img.Image image) {
    try {
      final colorMap = _extractColorMap(image);
      final sorted = colorMap.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return sorted
          .take(3)
          .map((e) => _colorToString(e.key))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Map<int, int> _extractColorMap(img.Image image) {
    final colors = <int, int>{};

    for (int y = 0; y < image.height; y += 5) {
      for (int x = 0; x < image.width; x += 5) {
        try {
          final pixel = image.getPixelSafe(x, y);
          final r = pixel.r.toInt();
          final g = pixel.g.toInt();
          final b = pixel.b.toInt();
          final color = ((r & 0xFF) << 16) | ((g & 0xFF) << 8) | (b & 0xFF);
          colors[color] = (colors[color] ?? 0) + 1;
        } catch (e) {
          continue;
        }
      }
    }

    return colors;
  }

  int _getPixelValue(img.Image image, int x, int y) {
    try {
      final pixel = image.getPixelSafe(
        x.clamp(0, image.width - 1),
        y.clamp(0, image.height - 1),
      );
      return pixel.luminance.toInt();
    } catch (e) {
      return 128;
    }
  }

  List<int> _getPixelColor(img.Image image, int x, int y) {
    try {
      final pixel = image.getPixelSafe(
        x.clamp(0, image.width - 1),
        y.clamp(0, image.height - 1),
      );
      return [pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt()];
    } catch (e) {
      return [128, 128, 128];
    }
  }

  int _getLocalVariance(img.Image image, int x, int y) {
    try {
      int sum = 0;
      int count = 0;

      for (int dy = -2; dy <= 2; dy++) {
        for (int dx = -2; dx <= 2; dx++) {
          sum += _getPixelValue(image, x + dx, y + dy);
          count++;
        }
      }

      return count > 0 ? (sum ~/ count) : 0;
    } catch (e) {
      return 0;
    }
  }

  int _colorDistance(List<int> c1, List<int> c2) {
    final dr = (c1[0] - c2[0]).toDouble();
    final dg = (c1[1] - c2[1]).toDouble();
    final db = (c1[2] - c2[2]).toDouble();

    final distanceSquared = dr * dr + dg * dg + db * db;
    return sqrt(distanceSquared).toInt();
  }

  String _colorToString(int color) {
    final r = (color >> 16) & 0xFF;
    final g = (color >> 8) & 0xFF;
    final b = color & 0xFF;

    if (r > 150 && g > 150 && b > 150) return 'Blanco';
    if (r < 100 && g < 100 && b < 100) return 'Negro';
    if (r > g && r > b) return 'Rojo/Marrón';
    if (g > r && g > b) return 'Verde';
    if (b > r && b > g) return 'Azul';

    return 'Otro';
  }

  bool _validateSerialNumber(String serial, String billType) {
    if (billType.contains('USD')) {
      final pattern = RegExp(r'^[A-Z]\d{8}[A-Z]$');
      return pattern.hasMatch(serial);
    }
    return false;
  }

  BillScanAnalysis _createFailedAnalysis() {
    return BillScanAnalysis(
      billType: 'UNKNOWN',
      serialNumber: 'UNKNOWN',
      serialNumberValid: false,
      securityFeatures: [],
      detailedAnalysis: [],
      overallConfidence: 0.0,
    );
  }
}