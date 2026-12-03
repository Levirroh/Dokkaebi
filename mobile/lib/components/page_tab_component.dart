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

class PageTabComponent extends StatefulWidget {
  const PageTabComponent({
    super.key,
    required this.tabOptions,
  });

  final List<TabOption> tabOptions;

  @override
  State<PageTabComponent> createState() => _PageTabComponent();
}

class _PageTabComponent extends State<PageTabComponent>
    with SingleTickerProviderStateMixin {

  late final TabController _controller;

  @override
  void initState() {
    super.initState();

    final selectedIndex = widget.tabOptions.indexWhere(
      (option) => option.selected,
    );

    _controller = TabController(
      length: widget.tabOptions.length,
      initialIndex: selectedIndex == -1 ? 0 : selectedIndex,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
        controller: _controller,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: AppColors.secundary,
          borderRadius: BorderRadius.circular(5),
        ),
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textDisabled,
        labelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        overlayColor: WidgetStateProperty.all(
          Colors.transparent,
        ),
        tabs: widget.tabOptions.map((option) {
          return Tab(text: option.label);
        }).toList(),
      ),
    );
  }
}