import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';

class IconComponent extends StatelessWidget {
  const IconComponent({
    super.key,
    required this.icon,
    required this.text,
    this.onTap,
  });

  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsetsGeometry.all(6),
        child: Column(
          children: [
            Icon(icon, color: AppColors.text),
            Text(text, style: TextStyle(color: AppColors.text)),
          ],
        ),
      ),
    );
  }
}
