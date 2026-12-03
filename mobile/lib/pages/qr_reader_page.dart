import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrReaderPage extends StatefulWidget {
  const QrReaderPage({super.key});

  @override
  State<QrReaderPage> createState() => _QrReaderPage();
}

class _QrReaderPage() extends State<QrReaderPage> {
  final inputController = TextEditingController();

  Future<void> pasteText(TextEditingController textcontroller) async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data != null && data.text != null) {
      textcontroller.text = data.text ?? "";
    }
  }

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
          IconButton(
            onPressed: () {
              pasteText(inputController);
            },
            icon: const Icon(Icons.content_paste_go),
          ),
        ],
      ),
    );
  }
}
