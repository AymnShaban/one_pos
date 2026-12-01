import 'package:flutter/material.dart';

import '../../../data/models/assistant_ui_result.dart';
import 'action_cards.dart';
import 'entity_card.dart';
import 'list_card.dart';
import 'stats_card.dart';
import 'table_card.dart';

export 'action_cards.dart';
export 'entity_card.dart';
export 'list_card.dart';
export 'list_row_tile.dart';
export 'result_card_parts.dart';
export 'stats_card.dart';
export 'table_card.dart';

class AssistantResultCard extends StatelessWidget {
  const AssistantResultCard({super.key, required this.result});

  final AssistantUiResult result;

  @override
  Widget build(BuildContext context) {
    return switch (result) {
      final StatsResult r => StatsCard(result: r),
      final ListResult r => ListCard(result: r),
      final TableResult r => TableCard(result: r),
      final EntityResult r => EntityCard(result: r),
      final EmptyResult r => EmptyCard(result: r),
      final ActionResult r => ActionCard(result: r),
      final KnowledgeResult r => KnowledgeCard(result: r),
    };
  }
}
