part of "hive_service_impl.dart";

abstract interface class InvoiceCache {
  List<InvoiceProduct> getInvoiceLines();
  Future<void> putInvoiceLine(InvoiceProduct line);
  Future<void> deleteInvoiceLine(String id);
  Future<void> clearInvoice();
}
