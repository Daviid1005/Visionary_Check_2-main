import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OCRService {
  static final OCRService _instance = OCRService._internal();

  factory OCRService() => _instance;
  OCRService._internal();

  final TextRecognizer _textRecognizer = TextRecognizer();

  /// Detectar texto (números de serie) en imagen
  Future<String> detectSerialNumber(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      // Buscar patrones de número de serie
      final serialPattern = RegExp(r'[A-Z]\d{8}[A-Z]');

      for (final block in recognizedText.blocks) {
        for (final line in block.lines) {
          final text = line.text;
          final match = serialPattern.firstMatch(text);
          if (match != null) {
            return match.group(0) ?? '';
          }
        }
      }

      return '';
    } catch (e) {
      print('Error en OCR: $e');
      return '';
    }
  }

  /// Detectar todos los textos en la imagen
  Future<List<String>> detectAllText(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      final texts = <String>[];
      for (final block in recognizedText.blocks) {
        for (final line in block.lines) {
          texts.add(line.text);
        }
      }

      return texts;
    } catch (e) {
      print('Error en OCR: $e');
      return [];
    }
  }

  /// Validar número de serie contra patrón conocido
  bool validateSerialPattern(String serial, String billType) {
    final usdPattern = RegExp(r'^[A-Z]\d{8}[A-Z]$');

    if (billType.contains('USD')) {
      return usdPattern.hasMatch(serial);
    }

    return false;
  }

  /// Detectar posibles microimpresiones (áreas con texto pequeño)
  Future<List<String>> detectMicroprinting(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      final microprints = <String>[];

      for (final block in recognizedText.blocks) {
        for (final line in block.lines) {
          // Texto muy pequeño típicamente tiene alto número de caracteres
          if (line.text.length > 3 && line.text.length < 20) {
            microprints.add(line.text);
          }
        }
      }

      return microprints;
    } catch (e) {
      print('Error detectando microimpresiones: $e');
      return [];
    }
  }

  void dispose() {
    _textRecognizer.close();
  }
}