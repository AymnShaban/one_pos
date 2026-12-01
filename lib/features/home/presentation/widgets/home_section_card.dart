import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/helper.dart';
import '../../../../core/widgets/state_views/state_views.dart';

const Color _homeSectionAccent = Color(0xff3B5BDB);
const Color _homeSectionTitleColor = Color(0xff1A1A1A);

abstract final class HomeCardDecoration {
  static BoxDecoration card() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20.r),
      boxShadow: [
        BoxShadow(
          color: AppColors.textDark.withValues(alpha: 0.035),
          blurRadius: 20.r,
          offset: Offset(0, 4.h),
        ),
      ],
    );
  }
}

class HomeSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Color accentColor;
  final Color titleColor;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.accentColor = _homeSectionAccent,
    this.titleColor = _homeSectionTitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 18.h,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class HomeSectionCountToggle extends StatelessWidget {
  final int count;
  final bool expanded;
  final VoidCallback? onToggle;

  const HomeSectionCountToggle({
    super.key,
    required this.count,
    required this.expanded,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$count ${'items'.tr()}',
          style: TextStyle(fontSize: 11.sp, color: AppColors.textMuted),
        ),
        SizedBox(width: 6.w),
        if (count > 0)
          InkWell(
            borderRadius: BorderRadius.circular(12.r),
            onTap: onToggle,
            child: Container(
              width: 36.w,
              height: 36.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: AnimatedRotation(
                turns: expanded ? 0 : 0.5,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xff8A8F99),
                  size: 24,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class HomeSectionRefreshButton extends StatelessWidget {
  final VoidCallback onTap;

  const HomeSectionRefreshButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        width: 36.w,
        height: 36.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(
          Icons.refresh_rounded,
          color: _homeSectionAccent,
          size: 20.sp,
        ),
      ),
    );
  }
}

class HomeSectionCard extends StatelessWidget {
  final Widget header;
  final Widget child;

  const HomeSectionCard({super.key, required this.header, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: HomeCardDecoration.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          SizedBox(height: 10.h),
          child,
        ],
      ),
    );
  }
}

class HomeSectionErrorCard extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;
  final Color accentColor;

  const HomeSectionErrorCard({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
    this.accentColor = _homeSectionAccent,
  });

  @override
  Widget build(BuildContext context) {
    return HomeSectionCard(
      header: HomeSectionHeader(
        title: title,
        accentColor: accentColor,
        titleColor: AppColors.textDark,
        trailing: HomeSectionRefreshButton(onTap: onRetry),
      ),
      child: AppErrorView(message: message),
    );
  }
}

class HomeSectionEmptyCard extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color accentColor;

  const HomeSectionEmptyCard({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.accentColor = _homeSectionAccent,
  });

  @override
  Widget build(BuildContext context) {
    return HomeSectionCard(
      header: HomeSectionHeader(
        title: title,
        accentColor: accentColor,
        titleColor: AppColors.textDark,
        trailing: const HomeSectionCountToggle(count: 0, expanded: false),
      ),
      child: AppEmptyView(title: message, icon: icon),
    );
  }
}
