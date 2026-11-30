import 'package:flutter/widgets.dart';

class CurrencySymbolScope extends InheritedWidget {
  const CurrencySymbolScope({
    super.key,
    required this.symbol,
    required super.child,
  });

  final String symbol;

  static String of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<CurrencySymbolScope>();
    assert(scope != null, 'CurrencySymbolScope is missing above this context.');
    return scope?.symbol ?? '₺';
  }

  @override
  bool updateShouldNotify(CurrencySymbolScope oldWidget) =>
      symbol != oldWidget.symbol;
}
