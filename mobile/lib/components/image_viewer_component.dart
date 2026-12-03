import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';

class ImageViewerComponent extends StatelessWidget {
  const ImageViewerComponent({super.key, required this.image});

  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        foregroundColor: AppColors.text,
        title: const Text(
          'Image Viewer',
          style: TextStyle(color: AppColors.text),
        ),
        backgroundColor: AppColors.background,
      ),
      body: Column(
        children: [
          Image(
            image: image,
            height: 440,
            width: 440,
            color: AppColors.primaryWhite,
          ),
        ],
      ),
    );
  }
}
