import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quantstat_app/core/network/dio_client.dart';
import 'package:quantstat_app/data/models/bank_model.dart';
import 'package:quantstat_app/data/models/profiler_model.dart';
import 'package:quantstat_app/data/models/sector_model.dart';
import 'package:quantstat_app/data/repositories/quant_repository.dart';
import 'package:quantstat_app/presentation/screens/cover_screen.dart';
import 'package:quantstat_app/presentation/widgets/profiler_view.dart';

class _FakeQuantRepository extends QuantRepository {
  _FakeQuantRepository() : super(DioClient());

  @override
  Future<bool> checkHealth() async => true;

  @override
  Future<BankListResponse?> getCachedBanks() async => null;

  @override
  Future<BankListResponse> fetchBanks() async => const BankListResponse(
        totalBanks: 29,
        totalBenchmarks: 3,
        riskFreeRate: 0.06,
        assets: BankListResponse.defaultAssets,
      );

  @override
  Future<SectorOverviewResponse?> getCachedSectorOverview(String period) async => null;

  @override
  Future<SectorOverviewResponse> fetchSectorOverview({String period = '1y'}) async =>
      const SectorOverviewResponse(
        period: '1y',
        riskFreeRate: 0.06,
        totalLoaded: 1,
        marketStatus: 'OPEN',
        marketStatusLabel: 'Bursa BEI Buka (Sesi 1)',
        generatedAt: '2026-12-09 11:00 WIB',
        items: [
          SectorBankSummary(
            ticker: 'BBCA.JK',
            shortName: 'Bank BCA',
            companyName: 'PT Bank Central Asia Tbk',
            category: 'Swasta Nasional',
            isBenchmark: false,
            lastClose: 9850.0,
            dailyChangePct: 0.012,
            annualizedReturn: 0.14,
            annualizedVolatility: 0.21,
            sharpeRatio: 0.38,
            historicalVar95Pct: 0.022,
            dataAsOf: '2026-12-08',
          ),
        ],
        disclaimer: 'Edukasi',
      );
}

void main() {
  testWidgets('CoverScreen renders identity and navigates to DashboardScreen',
      (WidgetTester tester) async {
    final fakeRepo = _FakeQuantRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: CoverScreen(repository: fakeRepo),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('QuantStat Bank'), findsOneWidget);
    expect(find.text('Mulai Analisis'), findsOneWidget);
    expect(find.text('Tentang & Metodologi'), findsOneWidget);

    await tester.ensureVisible(find.text('Mulai Analisis'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai Analisis'));
    await tester.pumpAndSettle();

    expect(find.text('QuantStat Bank — Perbankan Indonesia'), findsOneWidget);
    expect(find.text('Ringkasan Sektor Bank'), findsOneWidget);
    expect(find.text('Modul 1: Profiler Bank'), findsOneWidget);
    expect(find.text('Modul 2: VaR & Monte Carlo'), findsOneWidget);
    expect(find.text('Bank BCA'), findsOneWidget);
  });

  testWidgets('ProfilerResponse.fromJson parses backend payload and renders ProfilerView',
      (WidgetTester tester) async {
    final json = <String, dynamic>{
      'ticker': 'BBCA.JK',
      'short_name': 'Bank BCA',
      'company_name': 'PT Bank Central Asia Tbk',
      'category': 'Swasta Nasional',
      'is_benchmark': false,
      'period': '1y',
      'total_observations': 250,
      'last_close': 9850.0,
      'risk_free_rate': 0.06,
      'data_as_of': '2026-12-08',
      'generated_at': '2026-12-09 11:00 WIB',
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
        'interpretation': 'Data return harian cenderung berdistribusi normal (p >= 0,05).',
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
      'insights': [
        {
          'metric': 'volatility',
          'title': 'Tingkat Risiko (Volatilitas)',
          'text': 'Volatilitas tahunan Bank BCA tergolong SEDANG.',
          'level': 'neutral',
        },
      ],
      'disclaimer': 'Analisis ini bersifat edukatif dan statistik historis perbankan Indonesia.',
    };

    final parsed = ProfilerResponse.fromJson(json);
    expect(parsed.ticker, 'BBCA.JK');
    expect(parsed.shortName, 'Bank BCA');
    expect(parsed.insights.length, 1);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProfilerView(data: parsed)),
      ),
    );

    expect(find.text('Bank BCA'), findsOneWidget);
    expect(find.text('0.2772'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Interpretasi & Kesimpulan Statistik'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Interpretasi & Kesimpulan Statistik'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Grafik Harga Penutupan Historis'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Grafik Harga Penutupan Historis'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('QQ-Plot Normalitas Return Harian'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('QQ-Plot Normalitas Return Harian'), findsOneWidget);
  });
}
