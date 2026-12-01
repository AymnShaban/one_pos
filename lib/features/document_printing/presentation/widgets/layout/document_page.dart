part of '../../../document_printing_imports.dart';

class DocumentPage extends StatelessWidget {
  const DocumentPage({
    super.key,
    required this.context,
    required this.children,
  });

  final DocumentContext context;

  final List<Widget> children;

  @override
  Widget build(BuildContext buildContext) {
    final t = context.type;
    final media = MediaQuery.maybeOf(buildContext) ?? const MediaQueryData();
    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.noScaling),
      child: Directionality(
        textDirection: context.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: DefaultTextStyle(
          style: t.bodyStyle.copyWith(
            fontFamily: Theme.of(buildContext).textTheme.bodyMedium?.fontFamily,
          ),
          child: Container(
            width: context.width,
            color: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: t.padding,
              vertical: t.gap * 2,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class DocumentNumber extends StatelessWidget {
  const DocumentNumber(this.text, {super.key, this.style, this.align});

  final String text;

  final TextStyle? style;

  final TextAlign? align;

  static TextAlign endOf(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl
      ? TextAlign.left
      : TextAlign.right;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style,
    textAlign: align ?? endOf(context),
    textDirection: TextDirection.ltr,
    softWrap: true,
  );
}
