part of '../../settings_imports.dart';

Future<void> confirmSettingsLogout(BuildContext context) async {
  final ok = await AppDialog.confirm(
    context,
    title: 'common.logout_confirmation'.tr(),
    icon: Icons.logout_rounded,
    destructive: true,
  );
  if (ok) getIt<SessionManager>().logout();
}

Future<void> confirmSettingsResetActivation(BuildContext context) async {
  final bloc = context.read<SettingsBloc>();
  final ok = await AppDialog.confirm(
    context,
    title: 'settings.reset_activation_title'.tr(),
    message: 'settings.reset_activation_message'.tr(),
    confirmLabel: 'settings.reset'.tr(),
    icon: Icons.restart_alt_rounded,
    destructive: true,
  );
  if (ok) bloc.add(const ResetActivationRequested());
}

Route<void> settingsActivationRoute() => MaterialPageRoute<void>(
  builder: (_) => BlocProvider(
    create: (context) {
      final bloc = getIt<ActivationBloc>();
      bloc.initDevice(context);
      return bloc;
    },
    child: const ActivationScreen(),
  ),
);
