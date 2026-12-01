import '../../utils/helper.dart';

class ToggleOption {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const ToggleOption({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });
}

class ToggleCard extends StatelessWidget {
  final List<ToggleOption> options;
  const ToggleCard({super.key, required this.options});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18.r),
      child: Column(
        children: List.generate(options.length, (i) {
          final o = options[i];
          return Column(
            children: [
              SwitchListTile.adaptive(
                value: o.value,
                onChanged: o.onChanged,
                activeThumbColor: AppColors.brand,
                dense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 8.w),
                title: Text(
                  o.title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: o.subtitle != null
                    ? Text(
                        o.subtitle!,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.textMuted,
                        ),
                      )
                    : null,
              ),
              if (i != options.length - 1)
                Divider(height: 1.h, color: AppColors.line),
            ],
          );
        }),
      ),
    );
  }
}
