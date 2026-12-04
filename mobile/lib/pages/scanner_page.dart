import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key, required this.scanController});
  final MobileScannerController scanController;

  @override
  State<ScannerPage> createState() => _ScannerPage();
}

class _ScannerPage extends State<ScannerPage> {
  bool hasScanned = false;
  void _onDetect(BarcodeCapture capture) {
    if (!hasScanned) {
      final String? code = capture.barcodes.firstOrNull?.rawValue;

      Navigator.pop(context, code);
      hasScanned = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: MobileScanner(
        controller: widget.scanController,
        onDetect: _onDetect,
      ),
    );
  }
}
