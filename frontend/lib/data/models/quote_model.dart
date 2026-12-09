class LiveQuoteResponse {
  final String ticker;
  final String shortName;
  final String companyName;
  final String category;
  final bool isBenchmark;
  final double lastPrice;
  final double previousClose;
  final double change;
  final double changePct;
  final double dayHigh;
  final double dayLow;
  final int volume;
  final List<double> sparkline;
  final String quoteTimeWib;
  final String fetchedAtWib;
  final String marketStatus;
  final String marketStatusLabel;
  final bool isDelayed;
  final String dataSource;

  const LiveQuoteResponse({
    required this.ticker,
    required this.shortName,
    required this.companyName,
    required this.category,
    required this.isBenchmark,
    required this.lastPrice,
    required this.previousClose,
    required this.change,
    required this.changePct,
    required this.dayHigh,
    required this.dayLow,
    required this.volume,
    required this.sparkline,
    required this.quoteTimeWib,
    required this.fetchedAtWib,
    required this.marketStatus,
    required this.marketStatusLabel,
    required this.isDelayed,
    required this.dataSource,
  });

  factory LiveQuoteResponse.fromJson(Map<String, dynamic> json) {
    return LiveQuoteResponse(
      ticker: json['ticker'] as String,
      shortName: json['short_name'] as String,
      companyName: json['company_name'] as String,
      category: json['category'] as String,
      isBenchmark: json['is_benchmark'] as bool,
      lastPrice: (json['last_price'] as num).toDouble(),
      previousClose: (json['previous_close'] as num).toDouble(),
      change: (json['change'] as num).toDouble(),
      changePct: (json['change_pct'] as num).toDouble(),
      dayHigh: (json['day_high'] as num).toDouble(),
      dayLow: (json['day_low'] as num).toDouble(),
      volume: (json['volume'] as num).toInt(),
      sparkline: (json['sparkline'] as List).map((e) => (e as num).toDouble()).toList(),
      quoteTimeWib: json['quote_time_wib'] as String,
      fetchedAtWib: json['fetched_at_wib'] as String,
      marketStatus: json['market_status'] as String,
      marketStatusLabel: json['market_status_label'] as String,
      isDelayed: json['is_delayed'] as bool,
      dataSource: json['data_source'] as String,
    );
  }
}
