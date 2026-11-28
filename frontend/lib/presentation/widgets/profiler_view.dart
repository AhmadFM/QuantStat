import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/profiler_model.dart';

class ProfilerView extends StatelessWidget {
  final ProfilerResponse data;

  const ProfilerView({super.key, required this.data});

  String _pct(double val) => '${(val * 100).toStringAsFixed(2)}%';

  @override
  Widget build(BuildContext context) {
    final m = data.metrics;
    final norm = data.normalityTest;
    final numberFmt = NumberFormat('#,##0.00', 'id_ID');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header Ringkasan Aset
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.ticker,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text('Periode: ${data.period} • ${data.totalObservations} hari bursa'),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Harga Penutupan Terakhir', style: TextStyle(fontSize: 12)),
                    Text(
                      numberFmt.format(data.lastClose),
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
            _MetricCard(title: 'Skewness', value: m.skewness.toStringAsFixed(4)),
            _MetricCard(title: 'Excess Kurtosis', value: m.kurtosis.toStringAsFixed(4)),
            _MetricCard(title: 'Return Terburuk', value: _pct(m.minReturn)),
            _MetricCard(title: 'Return Terbaik', value: _pct(m.maxReturn)),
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

        // Grafik Histogram Distribusi Return
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Distribusi Frekuensi Return Harian (Histogram)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 240,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= data.histogram.length || idx % 4 != 0) {
                                return const SizedBox.shrink();
                              }
                              final mid = (data.histogram[idx].binStart + data.histogram[idx].binEnd) / 2;
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  '${(mid * 100).toStringAsFixed(1)}%',
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(data.histogram.length, (i) {
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: data.histogram[i].count.toDouble(),
                              width: 12,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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
      width: 180,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              const SizedBox(height: 6),
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}