class SectorBankSummary {
  final String ticker;
  final String shortName;
  final String companyName;
  final String category;
  final bool isBenchmark;
  final double lastClose;
  final double dailyChangePct;
  final double annualizedReturn;
  final double annualizedVolatility;
  final double sharpeRatio;
  final double historicalVar95Pct;
  final String dataAsOf;

  const SectorBankSummary({
    required this.ticker,
    required this.shortName,
    required this.companyName,
    required this.category,
    required this.isBenchmark,
    required this.lastClose,
    required this.dailyChangePct,
    required this.annualizedReturn,
    required this.annualizedVolatility,
    required this.sharpeRatio,
    required this.historicalVar95Pct,
    required this.dataAsOf,
  });

  factory SectorBankSummary.fromJson(Map<String, dynamic> json) {
    return SectorBankSummary(
      ticker: json['ticker'] as String,
      shortName: json['short_name'] as String,
      companyName: json['company_name'] as String,
      category: json['category'] as String,
      isBenchmark: json['is_benchmark'] as bool,
      lastClose: (json['last_close'] as num).toDouble(),
      dailyChangePct: (json['daily_change_pct'] as num).toDouble(),
      annualizedReturn: (json['annualized_return'] as num).toDouble(),
      annualizedVolatility: (json['annualized_volatility'] as num).toDouble(),
      sharpeRatio: (json['sharpe_ratio'] as num).toDouble(),
      historicalVar95Pct: (json['historical_var_95_pct'] as num).toDouble(),
      dataAsOf: json['data_as_of'] as String,
    );
  }
}

class SectorOverviewResponse {
  final String period;
  final double riskFreeRate;
  final int totalLoaded;
  final String marketStatus;
  final String marketStatusLabel;
  final String generatedAt;
  final List<SectorBankSummary> items;
  final String disclaimer;

  const SectorOverviewResponse({
    required this.period,
    required this.riskFreeRate,
    required this.totalLoaded,
    required this.marketStatus,
    required this.marketStatusLabel,
    required this.generatedAt,
    required this.items,
    required this.disclaimer,
  });

  factory SectorOverviewResponse.fromJson(Map<String, dynamic> json) {
    return SectorOverviewResponse(
      period: json['period'] as String,
      riskFreeRate: (json['risk_free_rate'] as num).toDouble(),
      totalLoaded: (json['total_loaded'] as num).toInt(),
      marketStatus: json['market_status'] as String,
      marketStatusLabel: json['market_status_label'] as String,
      generatedAt: json['generated_at'] as String,
      items: (json['items'] as List).map((e) => SectorBankSummary.fromJson(e)).toList(),
      disclaimer: json['disclaimer'] as String,
    );
  }
}
