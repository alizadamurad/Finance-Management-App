enum FinoCurrency {
  tryLira(code: 'TRY', symbol: '₺'),
  usd(code: 'USD', symbol: r'$'),
  eur(code: 'EUR', symbol: '€'),
  azn(code: 'AZN', symbol: '₼'),
  rub(code: 'RUB', symbol: '₽');

  const FinoCurrency({required this.code, required this.symbol});

  final String code;
  final String symbol;

  String get displayLabel => '$code ($symbol)';

  static FinoCurrency fromCode(String? code) => FinoCurrency.values.firstWhere(
    (currency) => currency.code == code,
    orElse: () => FinoCurrency.tryLira,
  );
}
