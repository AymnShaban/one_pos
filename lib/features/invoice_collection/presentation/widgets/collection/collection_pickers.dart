part of '../../../invoice_collection_imports.dart';

class CollectionPickers {
  const CollectionPickers._();

  static Future<String?> pickCustomer(BuildContext context) async {
    final isAr = context.isArabic;
    final picked = await showDialog<CustomerAccountModel>(
      context: context,
      builder: (_) => const CustomerSearchDialog(),
    );
    if (picked == null || !context.mounted) return null;
    final name = picked.displayName(isAr);
    context.read<InvoiceCollectionBloc>().add(
      CollectionCustomerSearched(acId: picked.accountId, acName: name),
    );
    return name;
  }

  static Future<CollectionInvoiceRowModel?> pickInvoice(
    BuildContext context,
  ) async {
    final isAr = context.isArabic;
    final acId = context.read<InvoiceCollectionBloc>().state.acId;
    final initialCustomerId = acId == 0 ? -1 : acId.toInt();
    final searchBloc = GetIt.instance<InvoiceSearchBloc>();
    final row = await Navigator.push<CollectionInvoiceRowModel?>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: searchBloc..add(LoadAllInvoicesForCustomer(initialCustomerId)),
          child: InvoicePickerScreen(initialCustomerId: initialCustomerId),
        ),
      ),
    );
    if (row == null || !context.mounted) return null;
    context.read<InvoiceCollectionBloc>().add(
      CollectionInvoiceLinked(
        invoiceId: row.invoiceId,
        invoiceNo: row.invoiceNo,
        voucherValue: row.totalValue,
        customerName: isAr ? row.customerArName : row.customerEnName,
        acId: row.customerId,
      ),
    );
    return row;
  }
}
