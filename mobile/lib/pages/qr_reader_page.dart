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

class _QrReaderPage()
    extends State<QrReaderPage>
    with SingleTickerProviderStateMixin {
  final inputController = TextEditingController();

  List<TabOption> tabs = [
    TabOption(value: 1, label: "Analyze", selected: false),
    TabOption(value: 2, label: "Create", selected: true),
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
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("QR CODE", style: TextStyle(color: AppColors.text)),
          backgroundColor: AppColors.background,
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(48),
            child: PageTabComponent(tabOptions: tabs),
          ),
        ),
        backgroundColor: AppColors.background,
        body: TabBarView(
          children: [
            const Center(child: Text('Conteúdo da Aba 1')),
            Center(
              child: Column(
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
                    icon: Icon(Icons.content_paste_go),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
