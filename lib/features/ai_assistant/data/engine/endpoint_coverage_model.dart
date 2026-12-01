enum EndpointClass { readOnly, write, destructive }

class EndpointCoverage {
  const EndpointCoverage(
    this.cls, {
    this.tools = const [],
    this.excludedBecause,
  });

  final EndpointClass cls;

  final List<String> tools;

  final String? excludedBecause;
}

const String endpointWriteHelperReason =
    'configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data';
const String endpointFilterLookupReason =
    'internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists';
