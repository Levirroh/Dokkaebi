import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';
import 'package:mobile/components/page_tab_component.dart';
import 'package:mobile/components/qr_image_component.dart';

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
            Center(
              child: Column(
                children: [
                  Text('Conteúdo da Aba 1'),
                  IconButton(
                    onPressed: () {
                      pasteText(inputController);
                    },
                    icon: Icon(Icons.content_paste_go),
                  ),
                ],
              ),
            ),
            Center(
              child: Column(
                children: [
                  SizedBox(height: 16),
                  QrImageComponent(textController: inputController),
                  SizedBox(height: 12),
                  SizedBox(
                    width: 220,
                    child: TextField(
                      cursorColor: AppColors.secundary,
                      controller: inputController,
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight(600),
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.secundaryDark,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide.none, // Remove a linha/borda mantendo o arredondado
                        ),
                        prefixText: "https://",
                        prefixStyle: TextStyle(
                          color: AppColors.textDisabled,
                          fontWeight: FontWeight(600),
                        ),
                      ),
                    ),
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
