import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';
import 'package:mobile/components/icon_component.dart';
import 'package:mobile/components/image_viewer_component.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class QrImageComponent extends StatefulWidget {
  const QrImageComponent({super.key, required this.textController});

  final TextEditingController textController;

  @override
  State<QrImageComponent> createState() => _QrImageComponent();
}

class _QrImageComponent extends State<QrImageComponent> {
  TextEditingController get textController => widget.textController;
  final GlobalKey _qrKey = GlobalKey();

  void _copyData() {
    Clipboard.setData(ClipboardData(text: textController.text));
  }

  Future<ImageProvider> _getQrCodeImage() async {
    RenderRepaintBoundary boundary =
        _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

    ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return MemoryImage(byteData!.buffer.asUint8List());
  }

  Future<void> _downloadQrCode() async {
    try {
      RenderRepaintBoundary boundary =
          _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);

      // Cria um canvas com fundo branco
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);

      canvas.drawColor(Colors.white, ui.BlendMode.src);

      // Desenha o QR Code sobre o fundo branco
      canvas.drawImage(image, ui.Offset.zero, ui.Paint());

      // Converte o canvas em uma nova imagem
      final finalImage = await recorder.endRecording().toImage(
        image.width,
        image.height,
      );

      ByteData? byteData = await finalImage.toByteData(
        format: ui.ImageByteFormat.png,
      );

      image.dispose();
      finalImage.dispose();

      if (byteData == null) return;

      Uint8List pngBytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );

      String imageName = textController.text.isEmpty
          ? "sem_nome"
          : textController.text;

      await Gal.putImageBytes(pngBytes, name: imageName);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QR Code saved to gallery!')),
        );
      }
    } catch (e) {
      debugPrint('Error saving QR code: $e');
    }
  }

  Future<void> _shareQrCode() async {
    try {
      RenderRepaintBoundary boundary =
          _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);

      // Cria um canvas com fundo branco
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);

      canvas.drawColor(Colors.white, ui.BlendMode.src);

      // Desenha o QR Code sobre o fundo branco
      canvas.drawImage(image, ui.Offset.zero, ui.Paint());

      // Converte o canvas em uma nova imagem
      final finalImage = await recorder.endRecording().toImage(
        image.width,
        image.height,
      );

      ByteData? byteData = await finalImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      final directory = await getTemporaryDirectory();
      final imagePath = await File('${directory.path}/qr_code.png').create();
      await imagePath.writeAsBytes(pngBytes);

      // 3. Open the native share dialog
      SharePlus.instance.share(ShareParams(files: [XFile(imagePath.path)]));
    } catch (e) {
      debugPrint('Error saving QR code: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.primaryWhite,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ValueListenableBuilder(
            valueListenable: textController,
            builder: ((context, value, child) {
              return InkWell(
                child: RepaintBoundary(
                  key: _qrKey,
                  child: QrImageView(
                    data: value.text,
                    version: QrVersions.auto,
                    size: 180.0,
                  ),
                ),
                onTap: () async {
                  final image = await _getQrCodeImage();
                  if (!context.mounted) return;

                  await Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => ImageViewerComponent(image: image),
                    ),
                  );
                },
              );
            }),
          ),
        ),
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 24,
          children: [
            IconComponent(
              icon: Icons.content_copy_outlined,
              text: "Copy",
              onTap: _copyData,
            ),
            IconComponent(
              icon: Icons.save_alt,
              text: "Save",
              onTap: _downloadQrCode,
            ),
            IconComponent(
              icon: Icons.share,
              text: "Share",
              onTap: _shareQrCode,
            ),
          ],
        ),
      ],
    );
  }
}
