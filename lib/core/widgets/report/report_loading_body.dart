import '../../utils/helper.dart';
import '../state_views/app_loading_overlay.dart';

class ReportLoadingBody<B extends StateStreamable<S>, S>
    extends StatelessWidget {
  const ReportLoadingBody({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  final bool Function(S state) isLoading;
  final Widget child;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        BlocSelector<B, S, bool>(
          selector: isLoading,
          builder: (_, loading) => loading
              ? Positioned.fill(child: AppLoadingOverlay(message: message))
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
