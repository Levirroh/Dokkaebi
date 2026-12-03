import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';
import 'package:mobile/components/page_tab_component.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrReaderPage extends StatefulWidget {
  const QrReaderPage({super.key});

  @override
  State<QrReaderPage> createState() => _QrReaderPage();
}

class _QrReaderPage() extends State<QrReaderPage> {
  final inputController = TextEditingController();

  List<TabOption> tabs =[ 
    TabOption(value: 1, label: "Analyze", selected: true),
    TabOption(value: 2, label: "Create", selected: false)
  ];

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
      appBar: AppBar(title: Text("QR CODE", style: TextStyle(color: AppColors.text),), backgroundColor: AppColors.background,),
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          PageTabComponent(tabOptions: tabs),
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
