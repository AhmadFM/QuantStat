import 'insight_model.dart';

class DescriptiveMetrics {
  final double meanDailyReturn;
  final double annualizedReturn;
  final double dailyVolatility;
  final double annualizedVolatility;
  final double sharpeRatio;
  final double skewness;
  final double kurtosis;
  final double minReturn;
  final double maxReturn;
  final double q1Return;
  final double medianReturn;
  final double q3Return;

  DescriptiveMetrics({
    required this.meanDailyReturn,
    required this.annualizedReturn,
    required this.dailyVolatility,
    required this.annualizedVolatility,
    required this.sharpeRatio,
    required this.skewness,
    required this.kurtosis,
    required this.minReturn,
    required this.maxReturn,
    required this.q1Return,
    required this.medianReturn,
    required this.q3Return,
  });

  factory DescriptiveMetrics.fromJson(Map<String, dynamic> json) {
    return DescriptiveMetrics(
      meanDailyReturn: (json['mean_daily_return'] as num).toDouble(),
      annualizedReturn: (json['annualized_return'] as num).toDouble(),
      dailyVolatility: (json['daily_volatility'] as num).toDouble(),
      annualizedVolatility: (json['annualized_volatility'] as num).toDouble(),
      sharpeRatio: (json['sharpe_ratio'] as num).toDouble(),
      skewness: (json['skewness'] as num).toDouble(),
      kurtosis: (json['kurtosis'] as num).toDouble(),
      minReturn: (json['min_return'] as num).toDouble(),
      maxReturn: (json['max_return'] as num).toDouble(),
      q1Return: (json['q1_return'] as num).toDouble(),
      medianReturn: (json['median_return'] as num).toDouble(),
      q3Return: (json['q3_return'] as num).toDouble(),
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
  final double binCenter;
  final int frequency;
  final double normalPdf;

  HistogramBin({
    required this.binCenter,
    required this.frequency,
    required this.normalPdf,
  });

  factory HistogramBin.fromJson(Map<String, dynamic> json) {
    return HistogramBin(
      binCenter: (json['bin_center'] as num).toDouble(),
      frequency: (json['frequency'] as num).toInt(),
      normalPdf: (json['normal_pdf'] as num).toDouble(),
    );
  }
}

class PricePoint {
  final String date;
  final double close;

  PricePoint({
    required this.date,
    required this.close,
  });

  factory PricePoint.fromJson(Map<String, dynamic> json) {
    return PricePoint(
      date: json['date'] as String,
      close: (json['close'] as num).toDouble(),
    );
  }
}

class QQPoint {
  final double theoreticalQuantile;
  final double sampleQuantile;

  QQPoint({
    required this.theoreticalQuantile,
    required this.sampleQuantile,
  });

  factory QQPoint.fromJson(Map<String, dynamic> json) {
    return QQPoint(
      theoreticalQuantile: (json['theoretical_quantile'] as num).toDouble(),
      sampleQuantile: (json['sample_quantile'] as num).toDouble(),
    );
  }
}

class ProfilerResponse {
  final String ticker;
  final String shortName;
  final String companyName;
  final String category;
  final bool isBenchmark;
  final String period;
  final int totalObservations;
  final double lastClose;
  final double riskFreeRate;
  final String dataAsOf;
  final String generatedAt;
  final DescriptiveMetrics metrics;
  final NormalityTestResult normalityTest;
  final List<HistogramBin> histogram;
  final List<PricePoint> priceHistory;
  final List<QQPoint> qqPlot;
  final List<InsightItem> insights;
  final String disclaimer;

  ProfilerResponse({
    required this.ticker,
    required this.shortName,
    required this.companyName,
    required this.category,
    required this.isBenchmark,
    required this.period,
    required this.totalObservations,
    required this.lastClose,
    required this.riskFreeRate,
    required this.dataAsOf,
    required this.generatedAt,
    required this.metrics,
    required this.normalityTest,
    required this.histogram,
    required this.priceHistory,
    required this.qqPlot,
    required this.insights,
    required this.disclaimer,
  });

  factory ProfilerResponse.fromJson(Map<String, dynamic> json) {
    return ProfilerResponse(
      ticker: json['ticker'] as String,
      shortName: (json['short_name'] as String?) ?? (json['ticker'] as String),
      companyName: (json['company_name'] as String?) ?? (json['ticker'] as String),
      category: (json['category'] as String?) ?? 'Saham Bank BEI',
      isBenchmark: (json['is_benchmark'] as bool?) ?? false,
      period: json['period'] as String,
      totalObservations: (json['total_observations'] as num).toInt(),
      lastClose: (json['last_close'] as num).toDouble(),
      riskFreeRate: (json['risk_free_rate'] as num?)?.toDouble() ?? 0.06,
      dataAsOf: (json['data_as_of'] as String?) ?? '-',
      generatedAt: (json['generated_at'] as String?) ?? '-',
      metrics: DescriptiveMetrics.fromJson(json['metrics']),
      normalityTest: NormalityTestResult.fromJson(json['normality_test']),
      histogram: (json['histogram'] as List)
          .map((e) => HistogramBin.fromJson(e))
          .toList(),
      priceHistory: (json['price_history'] as List)
          .map((e) => PricePoint.fromJson(e))
          .toList(),
      qqPlot: (json['qq_plot'] as List)
          .map((e) => QQPoint.fromJson(e))
          .toList(),
      insights: ((json['insights'] as List?) ?? const [])
          .map((e) => InsightItem.fromJson(e))
          .toList(),
      disclaimer: json['disclaimer'] as String,
    );
  }
}
