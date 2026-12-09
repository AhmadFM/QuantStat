class InsightItem {
  final String metric;
  final String title;
  final String text;
  final String level; // "positive" | "neutral" | "warning"

  const InsightItem({
    required this.metric,
    required this.title,
    required this.text,
    required this.level,
  });

  factory InsightItem.fromJson(Map<String, dynamic> json) {
    return InsightItem(
      metric: json['metric'] as String,
      title: json['title'] as String,
      text: json['text'] as String,
      level: json['level'] as String,
    );
  }
}
