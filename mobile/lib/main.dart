import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';
import 'package:mobile/pages/qr_reader_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: AppColors.backgroundBlack,
        body: SafeArea(
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border.all(color: Colors.black, width: 6),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(16),
            child: QrReaderPage(),
          ),
        ),
      ),
    );
  }
}
