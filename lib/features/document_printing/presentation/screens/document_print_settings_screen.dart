part of '../../document_printing_imports.dart';

class DocumentPrintSettingsScreen extends StatelessWidget {
  const DocumentPrintSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GetIt.instance<DocumentPrintSettingsBloc>()
            ..add(const DocumentPrintSettingsLoaded()),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AppBar(
          backgroundColor: AppColors.mainAppColor,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            'document_printing.settings_title'.tr(),
            style: AppTextTheme.titleSmallBold.copyWith(color: Colors.white),
          ),
        ),
        body:
            BlocConsumer<DocumentPrintSettingsBloc, DocumentPrintSettingsState>(
              listenWhen: (p, c) => c.saveFailed && p != c,
              listener: (context, _) => showCustomSnackBar(
                context,
                'document_printing.settings_save_failed'.tr(),
                type: AppSnackBarType.error,
              ),
              builder: (context, state) => _SettingsList(state: state),
            ),
      ),
    );
  }
}

class _SettingsList extends StatelessWidget {
  const _SettingsList({required this.state});

  final DocumentPrintSettingsState state;

  @override
  Widget build(BuildContext context) {
    const types = PrintableDocumentType.values;
    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: types.length + 2,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Text(
              'document_printing.auto_print_hint'.tr(),
              style: AppTextTheme.caption.copyWith(color: AppColors.grey),
            ),
          );
        }
        if (i == types.length + 1) return _TargetTile(target: state.target);
        final type = types[i - 1];
        return SwitchListTile(
          key: ValueKey('auto_print_${type.key}'),
          value: state.isAuto(type),
          title: Text(type.titleKey.tr()),
          subtitle: Text('document_printing.auto_print'.tr()),
          onChanged: (v) => context.read<DocumentPrintSettingsBloc>().add(
            DocumentAutoPrintToggled(type, v),
          ),
        );
      },
    );
  }
}

class _TargetTile extends StatelessWidget {
  const _TargetTile({required this.target});

  final DocumentPrinterTarget? target;

  String _label() => switch (target?.kind) {
    null => 'document_printing.no_default_printer'.tr(),
    DocumentPrinterKind.builtIn => 'printing.built_in_print'.tr(),
    DocumentPrinterKind.system => 'printing.pdf_print'.tr(),
    DocumentPrinterKind.bluetooth =>
      target!.name.isEmpty ? target!.mac : target!.name,
  };

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: const ValueKey('document_default_printer'),
      contentPadding: EdgeInsets.only(top: 12.h),
      leading: const Icon(Icons.print_outlined),
      title: Text('document_printing.default_printer'.tr()),
      subtitle: Text(_label()),
      trailing: target == null
          ? null
          : TextButton(
              onPressed: () => context.read<DocumentPrintSettingsBloc>().add(
                const DocumentPrinterTargetCleared(),
              ),
              child: Text('document_printing.forget_printer'.tr()),
            ),
    );
  }
}
