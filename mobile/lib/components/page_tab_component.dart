import 'package:material_ui/material_ui.dart';
import 'package:mobile/AppConfig/app_colors.dart';

class TabOption {
  final int value;
  final String label;
  final bool selected;

  const TabOption({
    required this.value,
    required this.label,
    required this.selected,
  });
}

class PageTabComponent extends StatefulWidget {
  const PageTabComponent({super.key, required this.tabOptions});

  final List<TabOption> tabOptions;

  @override
  State<PageTabComponent> createState() => _PageTabComponent();
}

class _PageTabComponent extends State<PageTabComponent> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width: 230,
      decoration: BoxDecoration(
        color: AppColors.secundaryDark,
        borderRadius: BorderRadiusDirectional.all(Radius.circular(8)),
      ),
      child: Row(
        children: widget.tabOptions.map((option) {
          return Padding(
            padding: EdgeInsetsGeometry.all(3),
            child: InkWell(
              onTap: () => {
                
              },
              child: Container(
                height: 45,
                width: 109,
                decoration: BoxDecoration(
                  color: option.selected ? AppColors.secundary : null,
                  borderRadius: BorderRadiusDirectional.all(Radius.circular(8)),
                ),
                child: Center(
                  child: Text(
                    textAlign: TextAlign.center,
                    option.label,
                    style: TextStyle(
                      fontWeight: FontWeight(500),
                      color: option.selected
                          ? AppColors.primary
                          : AppColors.textDisabled,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
