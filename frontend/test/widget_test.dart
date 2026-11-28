import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quantstat_app/data/models/profiler_model.dart';
import 'package:quantstat_app/main.dart';
import 'package:quantstat_app/presentation/widgets/profiler_view.dart';

void main() {
  testWidgets('QuantStat app renders title and period choices', (WidgetTester tester) async {
    await tester.pumpWidget(const QuantStatApp());
    expect(find.text('QuantStat — Statistical & Risk Engine'), findsOneWidget);
    expect(find.text('Modul 1: Statistical Profiler'), findsOneWidget);
    expect(find.text('Modul 2: Risk & Monte Carlo'), findsOneWidget);
  });

  testWidgets('ProfilerResponse.fromJson parses backend payload and renders ProfilerView',
      (WidgetTester tester) async {
    final json = <String, dynamic>{
      'ticker': 'BBCA.JK',
      'period': '1y',
      'total_observations': 250,
      'last_close': 9850.0,
      'metrics': {
        'mean_daily_return': 0.0005,
        'annualized_return': 0.126,
        'daily_volatility': 0.015,
        'annualized_volatility': 0.2381,
        'sharpe_ratio': 0.2772,
        'skewness': -0.12,
        'kurtosis': 1.45,
        'min_return': -0.045,
        'max_return': 0.052,
        'q1_return': -0.008,
        'median_return': 0.0004,
        'q3_return': 0.009,
      },
      'normality_test': {
        'test_name': 'Shapiro-Wilk',
        'statistic': 0.985,
        'p_value': 0.123456,
        'is_normal': true,
        'interpretation': 'Data return harian cenderung berdistribusi normal (p >= 0.05).',
      },
      'histogram': [
        {'bin_center': -0.02, 'frequency': 5, 'normal_pdf': 4.2},
        {'bin_center': 0.0, 'frequency': 20, 'normal_pdf': 18.5},
        {'bin_center': 0.02, 'frequency': 6, 'normal_pdf': 4.1},
      ],
      'price_history': [
        {'date': '2025-01-02', 'close': 9500.0},
        {'date': '2025-06-02', 'close': 9700.0},
        {'date': '2025-12-30', 'close': 9850.0},
      ],
      'qq_plot': [
        {'theoretical_quantile': -1.5, 'sample_quantile': -0.022},
        {'theoretical_quantile': 0.0, 'sample_quantile': 0.0004},
        {'theoretical_quantile': 1.5, 'sample_quantile': 0.023},
      ],
      'disclaimer': 'Analisis ini bersifat edukatif dan statistik historis, bukan rekomendasi investasi.',
    };

    final parsed = ProfilerResponse.fromJson(json);
    expect(parsed.ticker, 'BBCA.JK');
    expect(parsed.lastClose, 9850.0);
    expect(parsed.metrics.sharpeRatio, 0.2772);
    expect(parsed.histogram.length, 3);
    expect(parsed.priceHistory.length, 3);
    expect(parsed.qqPlot.length, 3);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProfilerView(data: parsed)),
      ),
    );

    expect(find.text('Sharpe Ratio'), findsOneWidget);
    expect(find.text('0.2772'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Grafik Harga Penutupan Historis'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Grafik Harga Penutupan Historis'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Distribusi Return Harian vs Kurva Normal Teoritis'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Distribusi Return Harian vs Kurva Normal Teoritis'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('QQ-Plot Normalitas Return Harian'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('QQ-Plot Normalitas Return Harian'), findsOneWidget);
  });
}
