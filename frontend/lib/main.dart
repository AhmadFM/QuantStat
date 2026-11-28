import 'package:material_ui/material_ui.dart';
import 'presentation/screens/dashboard_screen.dart';

void main() {
  runApp(const QuantStatApp());
}

class QuantStatApp extends StatelessWidget {
  const QuantStatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuantStat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}
