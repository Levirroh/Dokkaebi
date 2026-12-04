import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';
import 'package:mobile/components/page_tab_component.dart';
import 'package:mobile/components/qr_image_component.dart';
import 'package:mobile/pages/scanner_page.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pasteboard/pasteboard.dart';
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
    formats: [BarcodeFormat.all],
  );
  final ImagePicker _picker = ImagePicker();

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

  Future<XFile?> invertImageColors(XFile imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final originalImage = frame.image;

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final paint = ui.Paint()
      ..colorFilter = const ui.ColorFilter.matrix([
        -1,
        0,
        0,
        0,
        255,
        0,
        -1,
        0,
        0,
        255,
        0,
        0,
        -1,
        0,
        255,
        0,
        0,
        0,
        1,
        0,
      ]);

    canvas.drawImage(originalImage, ui.Offset.zero, paint);
    final invertedImage = await recorder.endRecording().toImage(
      originalImage.width,
      originalImage.height,
    );

    final byteData = await invertedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (byteData == null) return null;

    // Grava na pasta temporária do sistema para gerar um .path válido
    final tempFile = File(
      '${Directory.systemTemp.path}/inv_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await tempFile.writeAsBytes(byteData.buffer.asUint8List());

    return XFile(tempFile.path);
  }

  Future<void> pasteImage() async {
    final Uint8List? imageBytes = await Pasteboard.image;

    // Grava na pasta temporária do sistema para gerar um .path válido
    final tempFile = File(
      '${Directory.systemTemp.path}/inv_${DateTime.now().millisecondsSinceEpoch}.png',
    );

    if(imageBytes == null) return;

    await tempFile.writeAsBytes(imageBytes);

    readQrCodeFromImage(XFile(tempFile.path));
  }

  Future<void> scanFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    readQrCodeFromImage(image);
  }

  void readQrCodeFromImage(XFile image) async {
    final BarcodeCapture? capture = await scannerController.analyzeImage(
      image.path,
    );
    final String? value = capture?.barcodes.firstOrNull?.rawValue;

    if (value != null) {
      inputController.text = value;
      return;
    } else {
      // Tenta com a imagem invertida
      final XFile? invertedImage = await invertImageColors(image);
      if (invertedImage == null) return;

      try {
        final BarcodeCapture? capture = await scannerController.analyzeImage(
          invertedImage.path,
        );
        final String? value = capture?.barcodes.firstOrNull?.rawValue;

        if (value != null) {
          inputController.text = value;
          return;
        }
      } finally {
        final file = File(invertedImage.path);
        if (await file.exists()) {
          await file.delete();
        }
      }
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
                  SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 4,
                    children: [
                      SizedBox(
                        width: 146,
                        child: TextButton(
                          onPressed: scanFromGallery,
                          style: TextButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                4,
                              ), // Set your desired radius
                            ),
                            minimumSize: Size(130, 50),
                            maximumSize: Size(140, 50),
                            backgroundColor: AppColors.secundary,
                            foregroundColor: AppColors.text,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 4,
                            children: [
                              Icon(
                                Icons.upload_file,
                                size: 32,
                                color: AppColors.text,
                              ),
                              Text(
                                "Import",
                                style: TextStyle(
                                  color: AppColors.text,
                                  fontWeight: FontWeight(700),
                                  fontSize: 24,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 140,
                        child: TextButton(
                          onPressed: pasteImage,
                          style: TextButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                4,
                              ), // Set your desired radius
                            ),
                            minimumSize: Size(130, 50),
                            maximumSize: Size(140, 50),
                            backgroundColor: AppColors.secundary,
                            foregroundColor: AppColors.text,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 4,
                            children: [
                              Icon(
                                Icons.content_paste_go,
                                size: 32,
                                color: AppColors.text,
                              ),
                              Text(
                                "Paste",
                                style: TextStyle(
                                  color: AppColors.text,
                                  fontWeight: FontWeight(700),
                                  fontSize: 24,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
                          icon: Icon(Icons.content_copy, color: AppColors.text),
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
                        suffixIcon: IconButton(
                          onPressed: () => {pasteText(inputController)},
                          icon: Icon(
                            Icons.content_paste_go,
                            color: AppColors.text,
                          ),
                        ),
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
