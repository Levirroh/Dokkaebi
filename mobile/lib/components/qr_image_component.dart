import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrImageComponent extends StatefulWidget {
  const QrImageComponent({super.key, required this.textController});

  final TextEditingController textController;

  @override
  State<QrImageComponent> createState() => _QrImageComponent();
}

class _QrImageComponent extends State<QrImageComponent> {
  TextEditingController get textController => widget.textController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(color: AppColors.primaryWhite, borderRadius: BorderRadius.circular(8)),
          child: ValueListenableBuilder(
            valueListenable: textController,
            builder: ((context, value, child) {
              return QrImageView(
                data: value.text,
                version: QrVersions.auto,
                size: 200.0,
              );
            }),
          ),
        ),
        Row(),
      ],
    );
  }
}
