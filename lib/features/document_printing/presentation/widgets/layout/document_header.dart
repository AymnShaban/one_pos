part of '../../../document_printing_imports.dart';

class DocumentHeader extends StatelessWidget {
  const DocumentHeader({
    super.key,
    required this.context,
    required this.title,
    this.subtitle,
  });

  final DocumentContext context;

  final String title;

  final String? subtitle;

  @override
  Widget build(BuildContext buildContext) {
    final t = context.type;
    final company = context.company;
    final logo = context.logo;
    final contact = [
      company.address,
      company.phone,
    ].where((s) => s.trim().isNotEmpty).join('  •  ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (logo != null)
          Padding(
            padding: EdgeInsets.only(bottom: t.gap),
            child: SizedBox(
              height: t.logoHeight,
              child: Image(
                image: logo,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        if (company.name.trim().isNotEmpty)
          Text(
            company.name,
            textAlign: TextAlign.center,
            style: t.headingStyle,
          ),
        if (contact.isNotEmpty)
          Text(contact, textAlign: TextAlign.center, style: t.smallStyle),
        if (company.taxNumber.trim().isNotEmpty)
          Text(
            '${'document_printing.tax_number'.tr()}: ${company.taxNumber}',
            textAlign: TextAlign.center,
            style: t.smallStyle,
          ),
        SizedBox(height: t.gap),
        DocumentDivider(context: context, solid: true),
        SizedBox(height: t.gap),
        Text(title, textAlign: TextAlign.center, style: t.titleStyle),
        if (subtitle != null && subtitle!.trim().isNotEmpty)
          Text(subtitle!, textAlign: TextAlign.center, style: t.bodyBold),
        SizedBox(height: t.gap / 2),
        DocumentInfoRow(
          context: context,
          label: 'document_printing.generated_at'.tr(),
          value: context.generatedAtText,
          numeric: true,
          small: true,
        ),
      ],
    );
  }
}
