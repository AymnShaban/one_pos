import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/core/widgets/custom_snack_bar.dart';
import '../../../../core/keyboard/keyboard_focus.dart';
import '../../../../core/di/services_imports.dart';
import '../widgets/login_navigation.dart';
import '../manager/log_in_bloc/log_in_bloc.dart';
import '../manager/log_in_bloc/log_in_event.dart';
import '../widgets/auth_ui/auth_ui.dart';
import '../widgets/login/device_activated_badge.dart';
import '../widgets/login/login_footer.dart';
import '../widgets/login/login_password_field.dart';
import '../widgets/login/remember_me_row.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static Route<dynamic> route() => MaterialPageRoute(
    builder: (_) => BlocProvider(
      create: (_) => getIt<LoginBloc>(),
      child: const LoginScreen(),
    ),
  );

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = false;

  late final bool _isDeviceActivated =
      getIt<HiveServiceImpl>().getActivationCode() != null;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<LoginBloc>().add(
        LoginSubmitted(
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          rememberMe: _rememberMe,
        ),
      );
    }
  }

  void _onStateChanged(BuildContext context, BaseState<String> state) {
    if (state.status == Status.success) {
      showCustomSnackBar(
        context,
        'auth.login_success'.tr(),
        type: AppSnackBarType.success,
      );
      Navigator.pushAndRemoveUntil(context, mainShellRoute(), (_) => false);
    }
    if (state.status == Status.failure) {
      showCustomSnackBar(
        context,
        state.errorMessage == 'no_configuration_found'
            ? 'auth.no_configuration_found'.tr()
            : 'auth.please_check_your_phone_number_and_password'.tr(),
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authPageBg,
      body: BlocListener<LoginBloc, BaseState<String>>(
        listener: _onStateChanged,
        child: AuthLayout(
          header: AuthHeader(
            leading: const LanguageButton(),
            title: 'The One Ai',
            subtitle: _isDeviceActivated ? const DeviceActivatedBadge() : null,
          ),
          card: AuthFloatingCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'auth.welcome_back'.tr(),
                    style: AppTextTheme.heading2.copyWith(
                      color: AppColors.textDark,
                      fontSize: 22.sp,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'auth.shop_easily_and_enjoy_special_offers'.tr(),
                    style: AppTextTheme.body2.copyWith(
                      color: AppColors.textSubtle,
                      fontSize: 13.sp,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AuthTextField(
                    label: 'auth.username'.tr(),
                    controller: _phoneController,
                    hint: 'auth.enter_username_hint'.tr(),
                    icon: Icons.person_outline_rounded,
                    textInputAction: TextInputAction.next,
                    onEditingComplete: KeyboardFocus.nextOrDone,
                    validator: (v) => v == null || v.isEmpty
                        ? 'auth.enter_username'.tr()
                        : null,
                  ),
                  const SizedBox(height: 16),
                  LoginPasswordField(controller: _passwordController),
                  const SizedBox(height: 10),
                  RememberMeRow(
                    rememberMe: _rememberMe,
                    onChanged: (value) => setState(() => _rememberMe = value),
                  ),
                  const SizedBox(height: 14),
                  BlocSelector<LoginBloc, BaseState<String>, bool>(
                    selector: (state) => state.status == Status.loading,
                    builder: (context, isLoading) => GradientButton(
                      label: 'auth.log_in'.tr(),
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ),
          ),
          footer: const LoginFooter(),
        ),
      ),
    );
  }
}
