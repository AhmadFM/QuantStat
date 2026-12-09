import 'insight_model.dart';

class VaRMetrics {
  final double confidenceLevel;
  final double historicalVarPct;
  final double historicalVarAmount;
  final double parametricVarPct;
  final double parametricVarAmount;
  final double cvarPct;
  final double cvarAmount;

  VaRMetrics({
    required this.confidenceLevel,
    required this.historicalVarPct,
    required this.historicalVarAmount,
    required this.parametricVarPct,
    required this.parametricVarAmount,
    required this.cvarPct,
    required this.cvarAmount,
  });

  factory VaRMetrics.fromJson(Map<String, dynamic> json) {
    return VaRMetrics(
      confidenceLevel: (json['confidence_level'] as num).toDouble(),
      historicalVarPct: (json['historical_var_pct'] as num).toDouble(),
      historicalVarAmount: (json['historical_var_amount'] as num).toDouble(),
      parametricVarPct: (json['parametric_var_pct'] as num).toDouble(),
      parametricVarAmount: (json['parametric_var_amount'] as num).toDouble(),
      cvarPct: (json['cvar_pct'] as num).toDouble(),
      cvarAmount: (json['cvar_amount'] as num).toDouble(),
    );
  }
}

class PercentileBand {
  final int day;
  final double p5;
  final double p50;
  final double p95;

  PercentileBand({
    required this.day,
    required this.p5,
    required this.p50,
    required this.p95,
  });

  factory PercentileBand.fromJson(Map<String, dynamic> json) {
    return PercentileBand(
      day: (json['day'] as num).toInt(),
      p5: (json['p5'] as num).toDouble(),
      p50: (json['p50'] as num).toDouble(),
      p95: (json['p95'] as num).toDouble(),
    );
  }
}

class MonteCarloSummary {
  final double lastClose;
  final int daysAhead;
  final int iterations;
  final double expectedFinalPrice;
  final double medianFinalPrice;
  final double worstCaseP5;
  final double bestCaseP95;
  final double probabilityOfProfit;
  final List<PercentileBand> percentileBands;

  MonteCarloSummary({
    required this.lastClose,
    required this.daysAhead,
    required this.iterations,
    required this.expectedFinalPrice,
    required this.medianFinalPrice,
    required this.worstCaseP5,
    required this.bestCaseP95,
    required this.probabilityOfProfit,
    required this.percentileBands,
  });

  factory MonteCarloSummary.fromJson(Map<String, dynamic> json) {
    return MonteCarloSummary(
      lastClose: (json['last_close'] as num).toDouble(),
      daysAhead: (json['days_ahead'] as num).toInt(),
      iterations: (json['iterations'] as num).toInt(),
      expectedFinalPrice: (json['expected_final_price'] as num).toDouble(),
      medianFinalPrice: (json['median_final_price'] as num).toDouble(),
      worstCaseP5: (json['worst_case_p5'] as num).toDouble(),
      bestCaseP95: (json['best_case_p95'] as num).toDouble(),
      probabilityOfProfit: (json['probability_of_profit'] as num).toDouble(),
      percentileBands: (json['percentile_bands'] as List)
          .map((e) => PercentileBand.fromJson(e))
          .toList(),
    );
  }
}

class RiskSimulationResponse {
  final String ticker;
  final String shortName;
  final String companyName;
  final String category;
  final bool isBenchmark;
  final String period;
  final double investmentAmount;
  final String dataAsOf;
  final String generatedAt;
  final VaRMetrics varMetrics;
  final MonteCarloSummary monteCarlo;
  final List<InsightItem> insights;
  final String disclaimer;

  RiskSimulationResponse({
    required this.ticker,
    required this.shortName,
    required this.companyName,
    required this.category,
    required this.isBenchmark,
    required this.period,
    required this.investmentAmount,
    required this.dataAsOf,
    required this.generatedAt,
    required this.varMetrics,
    required this.monteCarlo,
    required this.insights,
    required this.disclaimer,
  });

  factory RiskSimulationResponse.fromJson(Map<String, dynamic> json) {
    return RiskSimulationResponse(
      ticker: json['ticker'] as String,
      shortName: (json['short_name'] as String?) ?? (json['ticker'] as String),
      companyName: (json['company_name'] as String?) ?? (json['ticker'] as String),
      category: (json['category'] as String?) ?? 'Saham Bank BEI',
      isBenchmark: (json['is_benchmark'] as bool?) ?? false,
      period: json['period'] as String,
      investmentAmount: (json['investment_amount'] as num).toDouble(),
      dataAsOf: (json['data_as_of'] as String?) ?? '-',
      generatedAt: (json['generated_at'] as String?) ?? '-',
      varMetrics: VaRMetrics.fromJson(json['var_metrics']),
      monteCarlo: MonteCarloSummary.fromJson(json['monte_carlo']),
      insights: ((json['insights'] as List?) ?? const [])
          .map((e) => InsightItem.fromJson(e))
          .toList(),
      disclaimer: json['disclaimer'] as String,
    );
  }
}
