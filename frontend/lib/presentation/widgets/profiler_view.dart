import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/profiler_model.dart';
import '../../data/models/quote_model.dart';
import 'insight_card.dart';
import 'live_quote_card.dart';

class ProfilerView extends StatelessWidget {
  final ProfilerResponse data;
  final LiveQuoteResponse? liveQuote;
  final bool quoteLoading;
  final VoidCallback? onRefreshQuote;

  const ProfilerView({
    super.key,
    required this.data,
    this.liveQuote,
    this.quoteLoading = false,
    this.onRefreshQuote,
  });

  String _pct(double val) => '${(val * 100).toStringAsFixed(2)}%';

  @override
  Widget build(BuildContext context) {
    final m = data.metrics;
    final norm = data.normalityTest;
    final numberFmt = NumberFormat('#,##0.00', 'id_ID');
    final prefix = data.isBenchmark ? '' : 'Rp ';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Kartu Harga Near-Realtime (jika tersedia / sedang dimuat)
        if (onRefreshQuote != null) ...[
          LiveQuoteCard(
            quote: liveQuote,
            loading: quoteLoading,
            onRefresh: onRefreshQuote!,
          ),
          const SizedBox(height: 12),
        ],

        // Header Ringkasan Aset
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.shortName,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        '${data.companyName} • ${data.ticker}',
                        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${data.category} • Periode ${data.period} (${data.totalObservations} hari bursa)',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Data historis s.d. ${data.dataAsOf} • Diperbarui ${data.generatedAt}',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Penutupan Terakhir', style: TextStyle(fontSize: 11.5)),
                    Text(
                      '$prefix${numberFmt.format(data.lastClose)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Grid Metrik Statistik Deskriptif
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _MetricCard(title: 'Mean Return Harian', value: _pct(m.meanDailyReturn)),
            _MetricCard(title: 'Annualized Return', value: _pct(m.annualizedReturn)),
            _MetricCard(title: 'Volatilitas Harian', value: _pct(m.dailyVolatility)),
            _MetricCard(title: 'Annualized Volatility', value: _pct(m.annualizedVolatility)),
            _MetricCard(
              title: 'Sharpe Ratio (BI-Rate ${(data.riskFreeRate * 100).toStringAsFixed(2)}%)',
              value: m.sharpeRatio.toStringAsFixed(4),
            ),
            _MetricCard(title: 'Skewness', value: m.skewness.toStringAsFixed(4)),
            _MetricCard(title: 'Excess Kurtosis', value: m.kurtosis.toStringAsFixed(4)),
            _MetricCard(title: 'Return Terburuk', value: _pct(m.minReturn)),
            _MetricCard(title: 'Return Terbaik', value: _pct(m.maxReturn)),
            _MetricCard(
              title: 'Q1 / Median / Q3',
              value: '${_pct(m.q1Return)} / ${_pct(m.medianReturn)} / ${_pct(m.q3Return)}',
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Kartu Uji Normalitas
        Card(
          color: norm.isNormal ? Colors.green.shade50 : Colors.orange.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      norm.isNormal ? Icons.check_circle : Icons.warning_amber_rounded,
                      color: norm.isNormal ? Colors.green.shade700 : Colors.orange.shade800,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Uji Normalitas (${norm.testName})',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Statistic: ${norm.statistic.toStringAsFixed(4)}  |  p-value: ${norm.pValue.toStringAsFixed(6)}'),
                const SizedBox(height: 6),
                Text(norm.interpretation),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Kartu Interpretasi & Kesimpulan Otomatis
        if (data.insights.isNotEmpty) ...[
          InsightCard(
            headerTitle: 'Interpretasi & Kesimpulan Statistik',
            insights: data.insights,
          ),
          const SizedBox(height: 16),
        ],

        // Grafik 1: Riwayat Harga Historis
        if (data.priceHistory.isNotEmpty) ...[
          _buildPriceHistoryCard(context),
          const SizedBox(height: 16),
        ],

        // Grafik 2: Histogram Distribusi Return + Kurva Distribusi Normal
        if (data.histogram.isNotEmpty) ...[
          _buildHistogramCard(context),
          const SizedBox(height: 16),
        ],

        // Grafik 3: QQ-Plot Normalitas
        if (data.qqPlot.isNotEmpty) ...[
          _buildQQPlotCard(context),
          const SizedBox(height: 12),
        ],

        Text(
          data.disclaimer,
          style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  Widget _buildPriceHistoryCard(BuildContext context) {
    final spots = List.generate(
      data.priceHistory.length,
      (i) => FlSpot(i.toDouble(), data.priceHistory[i].close),
    );
    final labelStep = math.max(1, (data.priceHistory.length / 4).floor());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Grafik Harga Penutupan Historis',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 54),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: labelStep.toDouble(),
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= data.priceHistory.length) {
                            return const SizedBox.shrink();
                          }
                          final rawDate = data.priceHistory[idx].date;
                          final shortDate = rawDate.length >= 7 ? rawDate.substring(2, 7) : rawDate;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(shortDate, style: const TextStyle(fontSize: 10)),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: false,
                      color: Theme.of(context).colorScheme.primary,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistogramCard(BuildContext context) {
    final bins = data.histogram;
    final maxFreq = bins.map((b) => b.frequency.toDouble()).fold(0.0, math.max);
    final maxPdf = bins.map((b) => b.normalPdf).fold(0.0, math.max);
    final chartMaxY = math.max(1.0, math.max(maxFreq, maxPdf) * 1.15);

    final normalSpots = List.generate(
      bins.length,
      (i) => FlSpot(i.toDouble(), bins[i].normalPdf),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Distribusi Return Harian vs Kurva Normal Teoritis',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _LegendItem(color: Theme.of(context).colorScheme.primary, label: 'Frekuensi Return'),
                const SizedBox(width: 16),
                const _LegendItem(color: Colors.redAccent, label: 'Kurva Normal Teoritis'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 240,
              child: Stack(
                children: [
                  BarChart(
                    BarChartData(
                      maxY: chartMaxY,
                      minY: 0,
                      alignment: BarChartAlignment.spaceAround,
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: true, reservedSize: 36),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= bins.length || idx % 4 != 0) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  '${(bins[idx].binCenter * 100).toStringAsFixed(1)}%',
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(bins.length, (i) {
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: bins[i].frequency.toDouble(),
                              width: 10,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.75),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                  IgnorePointer(
                    child: LineChart(
                      LineChartData(
                        minX: -0.5,
                        maxX: bins.length - 0.5,
                        minY: 0,
                        maxY: chartMaxY,
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 36,
                              getTitlesWidget: (_, _) => const SizedBox.shrink(),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (_, _) => const SizedBox.shrink(),
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: normalSpots,
                            isCurved: true,
                            color: Colors.redAccent,
                            barWidth: 2.5,
                            dotData: const FlDotData(show: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQQPlotCard(BuildContext context) {
    final points = data.qqPlot;
    final spots = points
        .map((p) => FlSpot(p.theoreticalQuantile, p.sampleQuantile * 100))
        .toList();

    final minQ = points.first.theoreticalQuantile;
    final maxQ = points.last.theoreticalQuantile;
    final meanPct = data.metrics.meanDailyReturn * 100;
    final stdPct = data.metrics.dailyVolatility * 100;

    final referenceLine = [
      FlSpot(minQ, meanPct + stdPct * minQ),
      FlSpot(maxQ, meanPct + stdPct * maxQ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'QQ-Plot Normalitas Return Harian',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            const Row(
              children: [
                _LegendItem(color: Colors.indigo, label: 'Data Empiris'),
                SizedBox(width: 16),
                _LegendItem(color: Colors.redAccent, label: 'Garis Referensi Normal'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 230,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(show: true),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      axisNameWidget: const Text('Return (%)', style: TextStyle(fontSize: 11)),
                      sideTitles: const SideTitles(showTitles: true, reservedSize: 44),
                    ),
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Text('Kuantil Normal (Z)', style: TextStyle(fontSize: 11)),
                      sideTitles: const SideTitles(showTitles: true, reservedSize: 28),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: referenceLine,
                      isCurved: false,
                      color: Colors.redAccent,
                      barWidth: 2,
                      dashArray: [6, 4],
                      dotData: const FlDotData(show: false),
                    ),
                    LineChartBarData(
                      spots: spots,
                      isCurved: false,
                      color: Colors.transparent,
                      barWidth: 0,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                          radius: 2.5,
                          color: Colors.indigo,
                          strokeWidth: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;

  const _MetricCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 205,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              const SizedBox(height: 6),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
