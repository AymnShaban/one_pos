import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_system_ui.dart';
import 'auth_floating_card.dart';
import 'auth_header.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.header,
    required this.card,
    this.body = const [],
    this.footer,
  });

  final AuthHeader header;
  final Widget card;
  final List<Widget> body;
  final Widget? footer;

  static const double _maxContentWidth = 520;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.onBrand,
      child: ColoredBox(
        color: AppColors.authPageBg,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Stack(
                        children: [
                          header,
                          Padding(
                            padding: EdgeInsets.only(
                              left: 16,
                              right: 16,
                              top:
                                  header.height +
                                  MediaQuery.paddingOf(context).top -
                                  AuthFloatingCard.overlap,
                            ),
                            child: card,
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: body,
                        ),
                      ),
                      const Spacer(),
                      if (footer != null)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            16,
                            16,
                            12 + bottomInset,
                          ),
                          child: footer,
                        )
                      else
                        SizedBox(height: 16 + bottomInset),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
