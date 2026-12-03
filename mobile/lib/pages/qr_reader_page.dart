import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrReaderPage extends StatefulWidget {
  const QrReaderPage({super.key});

  @override
  State<QrReaderPage> createState() => _QrReaderPage();
}

class _QrReaderPage() extends State<QrReaderPage> {
  final inputController = TextEditingController();

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ValueListenableBuilder(
            valueListenable: inputController,
            builder: ((context, value, child) {
              return QrImageView(
                data: value.text,
                version: QrVersions.auto,
                size: 200.0,
              );
            }),
          ),
          TextField(controller: inputController),
        ],
      ),
    );
  }
}
