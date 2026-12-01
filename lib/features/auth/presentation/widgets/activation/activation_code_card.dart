import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/bloc/paginated_bloc/paginated_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/activation_model.dart';
import '../../manager/activation_bloc/activation_bloc.dart';
import '../activation_key_field.dart';
import '../auth_button.dart';
import 'activation_code_inputs.dart';
import 'activation_code_status_text.dart';
import 'activation_paste_chip.dart';

typedef _ActivationFailure = ({String? errorKey, String? failedCode});

class ActivationCodeCard extends StatelessWidget {
  const ActivationCodeCard({
    super.key,
    required this.onPaste,
    required this.onSubmit,
  });

  final VoidCallback onPaste;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ActivationBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'auth.enter_activation_code'.tr(),
          style: AppTextTheme.heading2.copyWith(
            color: AppColors.textDark,
            fontSize: 20.sp,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'auth.activation_hint'.tr(),
          style: AppTextTheme.body2.copyWith(
            color: AppColors.textSubtle,
            fontSize: 13.sp,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        BlocSelector<
          ActivationBloc,
          BaseState<ActivationModel>,
          _ActivationFailure
        >(
          selector: (state) => (
            errorKey: state.isFailure
                ? (state.errorMessage ?? 'common.error')
                : null,
            failedCode: bloc.failedCodeOf(state),
          ),
          builder: (context, failure) => ListenableBuilder(
            listenable: Listenable.merge(bloc.keyControllers),
            builder: (context, _) => _CodeBody(
              bloc: bloc,
              failure: failure,
              onPaste: onPaste,
              onSubmit: onSubmit,
            ),
          ),
        ),
      ],
    );
  }
}

class _CodeBody extends StatelessWidget {
  const _CodeBody({
    required this.bloc,
    required this.failure,
    required this.onPaste,
    required this.onSubmit,
  });

  final ActivationBloc bloc;
  final _ActivationFailure failure;
  final VoidCallback onPaste;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final isComplete = bloc.isCodeComplete;
    final errorKey = failure.errorKey;
    final hasError = errorKey != null && failure.failedCode == bloc.currentCode;
    final fieldState = hasError
        ? ActivationCodeFieldState.error
        : isComplete
        ? ActivationCodeFieldState.complete
        : ActivationCodeFieldState.normal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ActivationCodeInputs(bloc: bloc, state: fieldState, hasError: hasError),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ActivationCodeStatusText(
                state: fieldState,
                errorMessage: hasError ? errorKey.tr() : null,
              ),
            ),
            const SizedBox(width: 8),
            ActivationPasteChip(onTap: onPaste),
          ],
        ),
        const SizedBox(height: 16),
        BlocSelector<ActivationBloc, BaseState<ActivationModel>, bool>(
          selector: (state) => state.isLoading,
          builder: (context, isLoading) => GradientButton(
            label:
                (hasError ? 'auth.retry_activation' : 'auth.confirm_activation')
                    .tr(),
            isLoading: isLoading,
            onPressed: isComplete && !isLoading ? onSubmit : null,
          ),
        ),
      ],
    );
  }
}
