part of '../../home_imports.dart';

class HomeChartsSection extends StatelessWidget {
  const HomeChartsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
      child: const IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Expanded(child: HomeWeeklySalesSection())],
        ),
      ),
    );
  }
}
