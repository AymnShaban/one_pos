import '../../../main_reports/items_movement/data/models/item_movement_request_model.dart';
import '../../../main_reports/shared/data/datasources/reports_data_source.dart';
import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'tool_cards.dart';
import 'tool_dates.dart';
import 'tool_support.dart';
import 'tool_product_resolver.dart';

class ItemMovementTool implements AssistantTool {
  ItemMovementTool(this._reports, this._lookup);
  final MainReportsDataSource _reports;
  final ReportsLookupDataSource _lookup;

  @override
  String get name => 'get_item_movement';

  @override
  String get description =>
      'Movement history of ONE product over a date range: quantity in, '
      'quantity out, closing balance and the latest movements (sales, '
      'purchases, transfers). Use for "حركة صنف السكر", "how many sugar did we '
      'sell this month", "item movement". Requires a product name. Default: '
      'this month. For current stock / price lookups use search_products.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'product_name': {
        'type': 'string',
        'description': 'Product name, part of it, or code.',
        'minLength': 2,
        'maxLength': 60,
      },
      ...ToolDates.properties,
    },
    'required': ['product_name'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.monthStart);
    final product = await resolveToolProduct(
      _lookup,
      args['product_name'] as String,
      ctx.languageCode,
    );
    final res = ToolSupport.unwrap(
      await _reports.getItemMovementReport(
        ItemMovementRequestModel.create(
          fromDate: r.from,
          toDate: r.toEndOfDay,
          materialId: product.id,
          sources: const [],
          isGroup: false,
          zeroValueOnly: false,
          showQtyPrevBalance: false,
          isMaterialMotionAnalysis: false,
          isPriceRelatedTotalWeight: false,
          isCustomerMaterialMotion: false,
          showSerials: false,
          expireDate: false,
          explanationItem: false,
          maxPurchaseFromAdditions: false,
          arabic: ctx.languageCode == 'ar',
        ),
      ),
    );
    final item = res.items.firstOrNull;
    if (item == null) {
      return {
        'product': product.name,
        'from': ToolSupport.displayDate(r.from),
        'to': ToolSupport.displayDate(r.to),
        'movements': const [],
      };
    }
    return {
      'product': product.name,
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      'quantity_in': item.totalInQty ?? 0,
      'quantity_out': item.totalOutQty ?? 0,
      'closing_balance': item.finalBalance ?? 0,
      'movements': [
        for (final row in item.rows.reversed)
          {
            'date': row.date,
            'document': row.billName,
            if (row.number != null) 'number': row.number,
            'quantity': row.qty1 ?? 0,
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['movements']);
    if (rows.isEmpty && r['closing_balance'] == null) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_item_movement',
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    return EntityResult(
      titleKey: 'ai_assistant.card_item_movement',
      heading: '${r['product']}',
      icon: ResultIcon.product,
      fields: [
        StatItem(
          labelKey: 'ai_assistant.field.quantity_in',
          value: ToolCards.qty(r['quantity_in']),
          tone: ResultTone.success,
        ),
        StatItem(
          labelKey: 'ai_assistant.field.quantity_out',
          value: ToolCards.qty(r['quantity_out']),
          tone: ResultTone.danger,
        ),
        StatItem(
          labelKey: 'ai_assistant.field.closing_balance',
          value: ToolCards.qty(r['closing_balance']),
          emphasized: true,
        ),
      ],
      table: rows.isEmpty
          ? null
          : TableResult(
              titleKey: 'ai_assistant.card_latest_movements',
              columnKeys: const [
                'ai_assistant.col_document',
                'ai_assistant.col_date',
                'ai_assistant.col_qty',
              ],
              numericColumns: const {2},
              rows: [
                for (final m in rows)
                  [
                    '${m['document']}${m['number'] == null ? '' : ' #${m['number']}'}',
                    '${m['date']}',
                    ToolCards.qty(m['quantity']),
                  ],
              ],
            ),
    );
  }
}
