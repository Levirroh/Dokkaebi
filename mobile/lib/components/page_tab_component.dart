import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';

class TabOption {
  final int value;
  final String label;
  final bool selected;

  const TabOption({
    required this.value,
    required this.label,
    this.selected = false,
  });
}

class PageTabComponent extends StatelessWidget {
  const PageTabComponent({super.key, required this.tabOptions});

  final List<TabOption> tabOptions;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.secundaryDark,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TabBar(
        dividerColor: Colors.transparent,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textDisabled,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          shape: BoxShape.rectangle,
          color: AppColors.secundary,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        tabs: [
          Tab(text: "Analyze"),
          Tab(text: "Create"),
        ],
      ),
    );
  }
}
