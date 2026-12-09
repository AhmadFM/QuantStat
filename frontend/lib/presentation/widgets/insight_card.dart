import 'package:material_ui/material_ui.dart';
import '../../data/models/insight_model.dart';

class InsightCard extends StatelessWidget {
  final String headerTitle;
  final List<InsightItem> insights;

  const InsightCard({
    super.key,
    required this.headerTitle,
    required this.insights,
  });

  @override
  Widget build(BuildContext context) {
    if (insights.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  headerTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...insights.map((item) => _InsightRow(item: item)),
          ],
        ),
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  final InsightItem item;
  const _InsightRow({required this.item});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color iconColor;
    IconData icon;

    switch (item.level) {
      case 'positive':
        bg = Colors.green.shade50;
        iconColor = Colors.green.shade700;
        icon = Icons.check_circle_outline;
        break;
      case 'warning':
        bg = Colors.orange.shade50;
        iconColor = Colors.orange.shade800;
        icon = Icons.warning_amber_rounded;
        break;
      default:
        bg = Colors.blueGrey.shade50;
        iconColor = Colors.blueGrey.shade700;
        icon = Icons.info_outline;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                ),
                const SizedBox(height: 4),
                Text(
                  item.text,
                  style: const TextStyle(fontSize: 12.5, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
