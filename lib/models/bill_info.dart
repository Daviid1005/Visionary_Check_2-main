import 'package:flutter/material.dart';

class BillInfo {
  final double denomination;
  final String currency;
  final String country;
  final double width; // mm
  final double height; // mm
  final Color primaryColor;
  final Color secondaryColor;
  final String serialNumberPattern;
  final List<String> securityFeatures;
  final List<String> microprints;
  final bool uvFluorescence;
  final int yearIntroduced;

  const BillInfo({
    required this.denomination,
    required this.currency,
    required this.country,
    required this.width,
    required this.height,
    required this.primaryColor,
    required this.secondaryColor,
    required this.serialNumberPattern,
    required this.securityFeatures,
    required this.microprints,
    required this.uvFluorescence,
    required this.yearIntroduced,
  });

  String get displayName => '$denomination $currency';

  @override
  String toString() => 'BillInfo($displayName)';
}