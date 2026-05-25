class CashTotal {
  final List<CashItem> items;
  final DateTime createdAt;

  CashTotal({
    List<CashItem>? items,
    DateTime? createdAt,
  })  : items = items ?? [],
        createdAt = createdAt ?? DateTime.now();

  /// Total en moneda base
  double get total => items.fold(0, (sum, item) => sum + item.total);

  /// Contar billetes por denominación
  Map<String, int> get billCountByDenomination {
    final map = <String, int>{};
    for (final item in items) {
      final key = '${item.denomination} ${item.currency}';
      map[key] = (map[key] ?? 0) + item.quantity;
    }
    return map;
  }

  /// Agregar billete
  void addBill(double denomination, String currency, {int quantity = 1}) {
    final key = '$denomination $currency';
    final existing = items.firstWhere(
          (i) => i.denomination == denomination && i.currency == currency,
      orElse: () => CashItem(
        denomination: denomination,
        currency: currency,
        quantity: 0,
      ),
    );

    if (items.contains(existing)) {
      items[items.indexOf(existing)] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      items.add(CashItem(
        denomination: denomination,
        currency: currency,
        quantity: quantity,
      ));
    }
  }

  /// Remover billete
  void removeBill(double denomination, String currency, {int quantity = 1}) {
    final key = '$denomination $currency';
    final index = items.indexWhere(
          (i) => i.denomination == denomination && i.currency == currency,
    );

    if (index != -1) {
      final item = items[index];
      if (item.quantity > quantity) {
        items[index] = item.copyWith(quantity: item.quantity - quantity);
      } else {
        items.removeAt(index);
      }
    }
  }

  /// Limpiar todo
  void clear() => items.clear();

  /// Convertir a Map
  Map<String, dynamic> toMap() => {
    'items': items.map((i) => i.toMap()).toList(),
    'total': total,
    'createdAt': createdAt.toIso8601String(),
  };
}

class CashItem {
  final double denomination;
  final String currency;
  final int quantity;

  CashItem({
    required this.denomination,
    required this.currency,
    required this.quantity,
  });

  double get total => denomination * quantity;

  CashItem copyWith({
    double? denomination,
    String? currency,
    int? quantity,
  }) =>
      CashItem(
        denomination: denomination ?? this.denomination,
        currency: currency ?? this.currency,
        quantity: quantity ?? this.quantity,
      );

  Map<String, dynamic> toMap() => {
    'denomination': denomination,
    'currency': currency,
    'quantity': quantity,
    'total': total,
  };
}