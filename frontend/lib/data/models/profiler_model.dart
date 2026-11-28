class DescriptiveMetrics {
  final double meanDailyReturn;
  final double annualizedReturn;
  final double dailyVolatility;
  final double annualizedVolatility;
  final double skewness;
  final double kurtosis;
  final double minReturn;
  final double maxReturn;

  DescriptiveMetrics({
    required this.meanDailyReturn,
    required this.annualizedReturn,
    required this.dailyVolatility,
    required this.annualizedVolatility,
    required this.skewness,
    required this.kurtosis,
    required this.minReturn,
    required this.maxReturn,
  });

  factory DescriptiveMetrics.fromJson(Map<String, dynamic> json) {
    return DescriptiveMetrics(
      meanDailyReturn: (json['mean_daily_return'] as num).toDouble(),
      annualizedReturn: (json['annualized_return'] as num).toDouble(),
      dailyVolatility: (json['daily_volatility'] as num).toDouble(),
      annualizedVolatility: (json['annualized_volatility'] as num).toDouble(),
      skewness: (json['skewness'] as num).toDouble(),
      kurtosis: (json['kurtosis'] as num).toDouble(),
      minReturn: (json['min_return'] as num).toDouble(),
      maxReturn: (json['max_return'] as num).toDouble(),
    );
  }
}

class NormalityTestResult {
  final String testName;
  final double statistic;
  final double pValue;
  final bool isNormal;
  final String interpretation;

  NormalityTestResult({
    required this.testName,
    required this.statistic,
    required this.pValue,
    required this.isNormal,
    required this.interpretation,
  });

  factory NormalityTestResult.fromJson(Map<String, dynamic> json) {
    return NormalityTestResult(
      testName: json['test_name'] as String,
      statistic: (json['statistic'] as num).toDouble(),
      pValue: (json['p_value'] as num).toDouble(),
      isNormal: json['is_normal'] as bool,
      interpretation: json['interpretation'] as String,
    );
  }
}

class HistogramBin {
  final double binStart;
  final double binEnd;
  final int count;
  final double density;

  HistogramBin({
    required this.binStart,
    required this.binEnd,
    required this.count,
    required this.density,
  });

  factory HistogramBin.fromJson(Map<String, dynamic> json) {
    return HistogramBin(
      binStart: (json['bin_start'] as num).toDouble(),
      binEnd: (json['bin_end'] as num).toDouble(),
      count: json['count'] as int,
      density: (json['density'] as num).toDouble(),
    );
  }
}

class ProfilerResponse {
  final String ticker;
  final String period;
  final int totalObservations;
  final double lastClose;
  final DescriptiveMetrics metrics;
  final NormalityTestResult normalityTest;
  final List<HistogramBin> histogram;

  ProfilerResponse({
    required this.ticker,
    required this.period,
    required this.totalObservations,
    required this.lastClose,
    required this.metrics,
    required this.normalityTest,
    required this.histogram,
  });

  factory ProfilerResponse.fromJson(Map<String, dynamic> json) {
    return ProfilerResponse(
      ticker: json['ticker'] as String,
      period: json['period'] as String,
      totalObservations: json['total_observations'] as int,
      lastClose: (json['last_close'] as num).toDouble(),
      metrics: DescriptiveMetrics.fromJson(json['metrics']),
      normalityTest: NormalityTestResult.fromJson(json['normality_test']),
      histogram: (json['histogram'] as List)
          .map((e) => HistogramBin.fromJson(e))
          .toList(),
    );
  }
}