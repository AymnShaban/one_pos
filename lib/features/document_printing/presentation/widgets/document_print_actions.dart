part of '../../document_printing_imports.dart';

typedef DocumentJobFactory = DocumentPrintJob Function(BuildContext context);

class DocumentPrintActions extends StatelessWidget {
  const DocumentPrintActions({
    super.key,
    required this.jobFactory,
    this.autoPrint = false,
    this.background,
  });

  final DocumentJobFactory jobFactory;

  final bool autoPrint;

  final Color? background;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GetIt.instance<DocumentPrintBloc>(),
    child: _DocumentPrintActionsView(
      jobFactory: jobFactory,
      autoPrint: autoPrint,
      background: background,
    ),
  );
}

class _DocumentPrintActionsView extends StatefulWidget {
  const _DocumentPrintActionsView({
    required this.jobFactory,
    required this.autoPrint,
    this.background,
  });

  final DocumentJobFactory jobFactory;

  final bool autoPrint;

  final Color? background;

  @override
  State<_DocumentPrintActionsView> createState() =>
      _DocumentPrintActionsViewState();
}

class _DocumentPrintActionsViewState extends State<_DocumentPrintActionsView> {
  DocumentPrintJob? _job;

  DocumentPrintJob get job => _job ??= widget.jobFactory(context);

  @override
  void initState() {
    super.initState();
    if (!widget.autoPrint) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DocumentPrintBloc>().add(
        DocumentAutoPrintRequested(
          job: job,
          rasterizer: OverlayDocumentRasterizer(context),
        ),
      );
    });
  }

  void _share(BuildContext buttonContext) {
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    context.read<DocumentPrintBloc>().add(
      DocumentShareRequested(
        job: job,
        rasterizer: OverlayDocumentRasterizer(context),
        origin: origin,
      ),
    );
  }

  void _openSheet() => DocumentPrintSheet.show(context, job);

  void _onState(BuildContext context, DocumentPrintState state) {
    if (state.needsPrinterChoice) {
      _openSheet();
      return;
    }
    if (state.status == Status.success &&
        state.action == DocumentPrintAction.autoPrint) {
      showCustomSnackBar(
        context,
        'printing.printed'.tr(),
        type: AppSnackBarType.success,
      );
    } else if (state.status == Status.failure) {
      AppSnackBar.show(
        context,
        state.error ?? DocumentPrintBloc.printFailedKey.tr(),
        type: AppSnackBarType.error,
        action: state.canRetry
            ? SnackBarAction(
                label: 'common.retry'.tr(),
                onPressed: () => this.context.read<DocumentPrintBloc>().add(
                  const DocumentRetryRequested(),
                ),
              )
            : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DocumentPrintBloc, DocumentPrintState>(
      listenWhen: (p, c) => p.seq != c.seq,
      listener: _onState,
      builder: (context, state) {
        final sharing =
            state.isBusy && state.action == DocumentPrintAction.share;
        final printing =
            state.isBusy && state.action == DocumentPrintAction.autoPrint;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Builder(
              builder: (b) => AppBarIconButton(
                background: widget.background,
                key: const ValueKey('document_share_action'),
                icon: sharing ? Icons.hourglass_top : Icons.share_outlined,
                onTap: state.isBusy ? () {} : () => _share(b),
              ),
            ),
            AppBarIconButton(
              background: widget.background,
              key: const ValueKey('document_print_action'),
              icon: printing
                  ? Icons.hourglass_top
                  : Icons.receipt_long_outlined,
              onTap: state.isBusy ? () {} : _openSheet,
            ),
          ],
        );
      },
    );
  }
}
