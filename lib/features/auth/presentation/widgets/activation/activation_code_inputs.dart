import 'package:flutter/material.dart';

import '../activation_paste_formatter.dart';
import '../../manager/activation_bloc/activation_bloc.dart';
import '../activation_key_field.dart';

class ActivationCodeInputs extends StatelessWidget {
  const ActivationCodeInputs({
    super.key,
    required this.bloc,
    required this.state,
    required this.hasError,
  });

  final ActivationBloc bloc;
  final ActivationCodeFieldState state;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return ActivationCodeField(
      state: state,
      errorSegments: hasError ? const {0, 1, 2, 3} : const {},
      segments: [
        ActivationCodeSegment(
          controller: bloc.key1Controller,
          focusNode: bloc.focusNode1,
          hint: 'KEY 1',
          inputFormatters: const [ActivationPasteFormatter()],
          onChanged: (v) {
            if (v.contains('-')) {
              bloc.pasteFullCode(v);
            } else {
              bloc.moveToNextField(v, bloc.focusNode1, bloc.focusNode2);
            }
          },
        ),
        ActivationCodeSegment(
          controller: bloc.key2Controller,
          focusNode: bloc.focusNode2,
          hint: 'KEY 2',
          onChanged: (v) =>
              bloc.moveToNextField(v, bloc.focusNode2, bloc.focusNode3),
        ),
        ActivationCodeSegment(
          controller: bloc.key3Controller,
          focusNode: bloc.focusNode3,
          hint: 'KEY 3',
          onChanged: (v) =>
              bloc.moveToNextField(v, bloc.focusNode3, bloc.focusNode4),
        ),
        ActivationCodeSegment(
          controller: bloc.key4Controller,
          focusNode: bloc.focusNode4,
          hint: 'KEY 4',
          onChanged: (_) {},
        ),
      ],
    );
  }
}
