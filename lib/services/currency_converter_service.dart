import 'package:http/http.dart' as http;
import 'dart:convert';

class CurrencyConverterService {
  static final CurrencyConverterService _instance =
  CurrencyConverterService._internal();

  factory CurrencyConverterService() => _instance;
  CurrencyConverterService._internal();

  // Tasas de cambio simuladas (en una app real, consumirías una API)
  final Map<String, double> exchangeRates = {
    'USD_to_EUR': 0.92,
    'USD_to_GBP': 0.79,
    'USD_to_MXN': 17.05,
    'USD_to_JPY': 149.50,
    'USD_to_CAD': 1.36,
    'USD_to_AUD': 1.52,
    'USD_to_INR': 83.12,
    'USD_to_CNY': 7.24,
  };

  /// Convertir valor entre divisas
  Future<Map<String, double>> convertCurrency(
      double amount,
      String fromCurrency,
      List<String> toCurrencies,
      ) async {
    final result = <String, double>{};

    try {
      for (final toCurrency in toCurrencies) {
        final key = '${fromCurrency}_to_$toCurrency';
        final rate = exchangeRates[key] ?? 1.0;
        result[toCurrency] = amount * rate;
      }

      return result;
    } catch (e) {
      print('Error convirtiendo moneda: $e');
      return {};
    }
  }

  /// Obtener todas las conversiones disponibles
  List<String> getAvailableCurrencies() {
    return ['EUR', 'GBP', 'MXN', 'JPY', 'CAD', 'AUD', 'INR', 'CNY'];
  }

  /// Obtener tasa de cambio en tiempo real (opcional - con API externa)
  Future<double> getExchangeRate(
      String fromCurrency, String toCurrency) async {
    // En producción, aquí iría una llamada a una API como:
    // https://api.exchangerate-api.com/v4/latest/USD
    // Por ahora retornamos el valor simulado
    final key = '${fromCurrency}_to_$toCurrency';
    return exchangeRates[key] ?? 1.0;
  }
}