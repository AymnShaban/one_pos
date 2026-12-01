part of '../../settings_imports.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const LoadSettings());
  }

  static bool _shouldRebuild(
    BaseState<UserSettingsModel> previous,
    BaseState<UserSettingsModel> current,
  ) => previous.status != current.status || previous.items != current.items;

  void _onStateChanged(
    BuildContext context,
    BaseState<UserSettingsModel> state,
  ) {
    if (state.metadata['action'] == 'reset_activation') {
      Navigator.pushReplacement(context, settingsActivationRoute());
      showCustomSnackBar(
        context,
        'settings.reset_success'.tr(),
        type: AppSnackBarType.success,
      );
    }
    if (state.status == Status.failure &&
        state.metadata['action'] == SettingsBloc.resetFailedAction) {
      showCustomSnackBar(
        context,
        (state.errorMessage ?? 'common.error').tr(),
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: BlocConsumer<SettingsBloc, BaseState<UserSettingsModel>>(
          listener: _onStateChanged,
          buildWhen: _shouldRebuild,
          builder: (context, state) {
            if (state.status == Status.loading && state.items.isEmpty) {
              return const AppLoadingView();
            }
            if (state.status == Status.failure && state.items.isEmpty) {
              return AppErrorView(
                message: 'settings.load_error'.tr(),
                icon: Icons.error_outline_rounded,
                retryLabel: 'common.retry'.tr(),
                onRetry: () =>
                    context.read<SettingsBloc>().add(const LoadSettings()),
              );
            }
            final resetting =
                state.status == Status.loading &&
                state.metadata['action'] == SettingsBloc.resetInProgressAction;
            return Stack(
              children: [
                AbsorbPointer(
                  absorbing: resetting,
                  child: SettingsBody(
                    user: state.items.isNotEmpty
                        ? state.items.first
                        : const UserSettingsModel(),
                  ),
                ),
                if (resetting)
                  const Positioned.fill(
                    child: ColoredBox(
                      key: ValueKey('settings_reset_progress'),
                      color: Color(0x66000000),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
