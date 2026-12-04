import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';
import 'package:mobile/components/page_tab_component.dart';
import 'package:mobile/components/qr_image_component.dart';
import 'package:mobile/pages/scanner_page.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';

class QrReaderPage extends StatefulWidget {
  const QrReaderPage({super.key});

  @override
  State<QrReaderPage> createState() => _QrReaderPage();
}

class _QrReaderPage()
    extends State<QrReaderPage>
    with SingleTickerProviderStateMixin {
  final inputController = TextEditingController();
  final scannerController = MobileScannerController(
    formats: [BarcodeFormat.qrCode],
  );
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

  void copyText() {
    Clipboard.setData(ClipboardData(text: inputController.text));
  }

  Future<void> openExternalUrl() async {
  final Uri url = Uri.parse(inputController.text);
  
  if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
    throw Exception('Could not launch $url');
  }
}


  @override
  void dispose() {
    inputController.dispose();
    scannerController.dispose();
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
                  SizedBox(height: 16),
                  QrImageComponent(textController: inputController),
                  SizedBox(height: 16),
                  TextButton(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ScannerPage(scanController: scannerController),
                        ),
                      );
                      if (!context.mounted || result == null) return;

                      setState(() {
                        inputController.text = result;
                      });
                    },
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          4,
                        ), // Set your desired radius
                      ),
                      minimumSize: Size(250, 50),
                      maximumSize: Size(290, 50),
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textDark,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 4,
                      children: [
                        Icon(Icons.qr_code_scanner_outlined, size: 32),
                        Text(
                          "Scan QR Code",
                          style: TextStyle(
                            color: AppColors.textDark,
                            fontWeight: FontWeight(700),
                            fontSize: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  Divider(
                    color: AppColors.secundary,
                    endIndent: 40,
                    indent: 40,
                    thickness: 2,
                  ),
                  SizedBox(height: 24),
                  SizedBox(
                    width: 300,
                    child: Text(
                      "Result",
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 24,
                        fontWeight: FontWeight(600),
                      ),
                      textAlign: TextAlign.left,
                    ),
                  ),
                  SizedBox(height: 24),
                  SizedBox(
                    width: 300,
                    child: TextField(
                      readOnly: true,
                      cursorColor: AppColors.secundary,
                      controller: inputController,
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight(600),
                      ),
                      onTap: openExternalUrl,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.secundaryDark,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide.none, // Remove a linha/borda mantendo o arredondado
                        ),
                        prefixStyle: TextStyle(
                          color: AppColors.textDisabled,
                          fontWeight: FontWeight(600),
                        ),
                        suffixIcon: IconButton(
                          onPressed: copyText,
                          icon: Icon(
                            Icons.content_paste_go,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    ),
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
                    width: 300,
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
