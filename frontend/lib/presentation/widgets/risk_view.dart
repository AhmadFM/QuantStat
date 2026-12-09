import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/risk_model.dart';
import 'insight_card.dart';

class RiskView extends StatelessWidget {
  final RiskSimulationResponse data;

  const RiskView({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final v = data.varMetrics;
    final mc = data.monteCarlo;
    final moneyFmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final priceFmt = NumberFormat('#,##0.00', 'id_ID');
    final prefix = data.isBenchmark ? '' : 'Rp ';

    final p5Spots = mc.percentileBands.map((b) => FlSpot(b.day.toDouble(), b.p5)).toList();
    final p50Spots = mc.percentileBands.map((b) => FlSpot(b.day.toDouble(), b.p50)).toList();
    final p95Spots = mc.percentileBands.map((b) => FlSpot(b.day.toDouble(), b.p95)).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header Identitas Bank & Stempel Waktu
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.shortName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${data.companyName} • ${data.ticker} • ${data.category}',
                  style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Modal: ${moneyFmt.format(data.investmentAmount)} • Data s.d. ${data.dataAsOf} • Diperbarui ${data.generatedAt}',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Ringkasan VaR & CVaR
        Text(
          'Value at Risk (VaR) & CVaR — Confidence ${(v.confidenceLevel * 100).toStringAsFixed(0)}%',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _RiskCard(
              title: 'Historical VaR (1 Hari)',
              pct: '${(v.historicalVarPct * 100).toStringAsFixed(2)}%',
              amount: moneyFmt.format(v.historicalVarAmount),
              accent: Colors.orange.shade800,
            ),
            _RiskCard(
              title: 'Parametric VaR (1 Hari)',
              pct: '${(v.parametricVarPct * 100).toStringAsFixed(2)}%',
              amount: moneyFmt.format(v.parametricVarAmount),
              accent: Colors.amber.shade900,
            ),
            _RiskCard(
              title: 'CVaR / Expected Shortfall',
              pct: '${(v.cvarPct * 100).toStringAsFixed(2)}%',
              amount: moneyFmt.format(v.cvarAmount),
              accent: Colors.red.shade700,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Interpretasi & Kesimpulan Risiko
        if (data.insights.isNotEmpty) ...[
          InsightCard(
            headerTitle: 'Interpretasi & Kesimpulan Risiko',
            insights: data.insights,
          ),
          const SizedBox(height: 16),
        ],

        // Ringkasan Proyeksi Monte Carlo
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Proyeksi Monte Carlo (${mc.daysAhead} Hari Ke Depan • ${mc.iterations} Simulasi)',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  children: [
                    _StatItem('Harga Awal', '$prefix${priceFmt.format(mc.lastClose)}'),
                    _StatItem('Expected Akhir (Mean)', '$prefix${priceFmt.format(mc.expectedFinalPrice)}'),
                    _StatItem('Median Akhir (P50)', '$prefix${priceFmt.format(mc.medianFinalPrice)}'),
                    _StatItem('Worst Case (P5)', '$prefix${priceFmt.format(mc.worstCaseP5)}'),
                    _StatItem('Best Case (P95)', '$prefix${priceFmt.format(mc.bestCaseP95)}'),
                    _StatItem(
                      'Probabilitas Profit',
                      '${(mc.probabilityOfProfit * 100).toStringAsFixed(1)}%',
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Legenda Grafik
                const Row(
                  children: [
                    _LegendDot(color: Colors.green, label: 'P95 (Optimis)'),
                    SizedBox(width: 16),
                    _LegendDot(color: Colors.blue, label: 'P50 (Median)'),
                    SizedBox(width: 16),
                    _LegendDot(color: Colors.red, label: 'P5 (Pesimis)'),
                  ],
                ),
                const SizedBox(height: 12),

                // Grafik Pita Persentil Monte Carlo
                SizedBox(
                  height: 260,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          axisNameWidget: const Text('Hari Ke-', style: TextStyle(fontSize: 12)),
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 24,
                            interval: (mc.daysAhead / 5).ceilToDouble().clamp(1, 50),
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: p95Spots,
                          isCurved: true,
                          color: Colors.green,
                          barWidth: 2.5,
                          dotData: const FlDotData(show: false),
                        ),
                        LineChartBarData(
                          spots: p50Spots,
                          isCurved: true,
                          color: Colors.blue,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                        ),
                        LineChartBarData(
                          spots: p5Spots,
                          isCurved: true,
                          color: Colors.red,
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
        ),
        const SizedBox(height: 12),
        Text(
          data.disclaimer,
          style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey.shade700),
        ),
      ],
    );
  }
}

class _RiskCard extends StatelessWidget {
  final String title;
  final String pct;
  final String amount;
  final Color accent;

  const _RiskCard({
    required this.title,
    required this.pct,
    required this.amount,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              const SizedBox(height: 6),
              Text(pct, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: accent)),
              const SizedBox(height: 4),
              Text('Potensi Rugi: $amount', style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
