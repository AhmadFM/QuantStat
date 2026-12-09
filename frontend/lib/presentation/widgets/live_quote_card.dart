import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/quote_model.dart';

class LiveQuoteCard extends StatelessWidget {
  final LiveQuoteResponse? quote;
  final bool loading;
  final VoidCallback onRefresh;

  const LiveQuoteCard({
    super.key,
    required this.quote,
    required this.loading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (quote == null) {
      if (!loading) return const SizedBox.shrink();
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Row(
            children: [
              SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              SizedBox(width: 10),
              Text('Memuat harga pasar near-realtime (WIB)...', style: TextStyle(fontSize: 12.5)),
            ],
          ),
        ),
      );
    }

    final q = quote!;
    final priceFmt = NumberFormat('#,##0.00', 'id_ID');
    final volFmt = NumberFormat.compact(locale: 'id_ID');
    final isUp = q.change >= 0;
    final deltaColor = isUp ? Colors.green.shade700 : Colors.red.shade700;
    final prefix = q.isBenchmark ? '' : 'Rp ';

    final badgeColor = q.marketStatus == 'OPEN'
        ? Colors.green.shade700
        : (q.marketStatus == 'BREAK' ? Colors.orange.shade800 : Colors.grey.shade700);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${q.marketStatusLabel} • Data per ${q.quoteTimeWib}',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: badgeColor),
                  ),
                ),
                if (loading)
                  const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                else
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 18),
                    tooltip: 'Perbarui harga near-realtime',
                    visualDensity: VisualDensity.compact,
                    onPressed: onRefresh,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$prefix${priceFmt.format(q.lastPrice)}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${isUp ? '+' : ''}${priceFmt.format(q.change)} (${isUp ? '+' : ''}${(q.changePct * 100).toStringAsFixed(2)}%)',
                        style: TextStyle(fontWeight: FontWeight.w600, color: deltaColor, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'High: $prefix${priceFmt.format(q.dayHigh)}  •  Low: $prefix${priceFmt.format(q.dayLow)}  •  Vol: ${volFmt.format(q.volume)}',
                        style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
                if (q.sparkline.length >= 2)
                  SizedBox(
                    width: 110,
                    height: 48,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineTouchData: const LineTouchData(enabled: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: List.generate(
                              q.sparkline.length,
                              (i) => FlSpot(i.toDouble(), q.sparkline[i]),
                            ),
                            isCurved: true,
                            color: deltaColor,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${q.dataSource} • Auto-refresh 60 dtk',
              style: TextStyle(fontSize: 10.5, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
