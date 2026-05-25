class SerialNumberService {
  static final SerialNumberService _instance =
  SerialNumberService._internal();

  factory SerialNumberService() => _instance;
  SerialNumberService._internal();

  /// Validar estructura de número de serie
  bool validateSerialStructure(String serial, String billType) {
    // Patrón USD: Una letra + 8 dígitos + una letra
    if (billType.contains('USD')) {
      final pattern = RegExp(r'^[A-Z]\d{8}[A-Z]$');
      return pattern.hasMatch(serial);
    }

    // Agregar más patrones según necesidad
    return false;
  }

  /// Analizar información del número de serie
  Map<String, String> parseSerialNumber(String serial, String billType) {
    if (billType.contains('USD')) {
      return {
        'prefix': serial.isNotEmpty ? serial[0] : '',
        'serial': serial.length > 10 ? serial.substring(1, 9) : '',
        'suffix': serial.isNotEmpty ? serial[serial.length - 1] : '',
        'type': billType,
      };
    }

    return {
      'error': 'Tipo de billete no soportado',
    };
  }

  /// Detectar si el número de serie es duplicado (contra DB)
  Future<bool> isSerialDuplicate(String serial) async {
    // Aquí conectarías con una base de datos
    // Para demo, retornamos false
    return false;
  }

  /// Generar número de serie válido (para testing)
  String generateValidSerial(String billType) {
    if (billType.contains('USD')) {
      final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
      final prefix = letters[DateTime.now().millisecond % 26];
      final suffix = letters[(DateTime.now().millisecond + 1) % 26];
      final numbers = DateTime.now().millisecondsSinceEpoch.toString().substring(0, 8);
      return '$prefix$numbers$suffix';
    }

    return 'INVALID';
  }
}