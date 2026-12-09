import 'package:material_ui/material_ui.dart';

import 'core/constants/app_identity.dart';
import 'presentation/screens/cover_screen.dart';

void main() {
  runApp(const QuantStatApp());
}

class QuantStatApp extends StatelessWidget {
  const QuantStatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppIdentity.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const CoverScreen(),
    );
  }
}
