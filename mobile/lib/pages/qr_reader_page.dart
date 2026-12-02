import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrReaderPage extends StatefulWidget {
  const QrReaderPage({super.key});

  @override
  State<QrReaderPage> createState() => _QrReaderPage();
}

class _QrReaderPage() extends State<QrReaderPage> {
  String qrData = "google.com"; 


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          QrImageView(
            data: qrData,
            version: QrVersions.auto,
            size: 200.0,
          ),
        ],
      ),
    );
  }
}
