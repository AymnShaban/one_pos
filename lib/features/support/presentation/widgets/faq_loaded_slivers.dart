import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/models/contact_channel.dart';
import '../../data/models/faq_item.dart';
import '../manager/faq_bloc.dart';
import 'faq_category_chips.dart';
import 'faq_empty_results.dart';
import 'faq_quote_cta.dart';
import 'faq_tile.dart';

class FaqLoadedSlivers extends StatelessWidget {
  const FaqLoadedSlivers({super.key});

  static bool _listChanged(FaqState previous, FaqState current) =>
      previous.items != current.items ||
      previous.query != current.query ||
      previous.category != current.category ||
      previous.expandedId != current.expandedId;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 32.h),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: BlocSelector<FaqBloc, FaqState, FaqCategory?>(
              selector: (state) => state.category,
              builder: (context, category) => FaqCategoryChips(
                selected: category,
                onSelected: (value) =>
                    context.read<FaqBloc>().add(FaqCategorySelected(value)),
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 16.h)),
          BlocBuilder<FaqBloc, FaqState>(
            buildWhen: _listChanged,
            builder: (context, state) {
              final visible = state.visibleItems;
              if (visible.isEmpty) {
                return SliverToBoxAdapter(
                  child: FaqEmptyResults(query: state.query),
                );
              }
              return SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final item = visible[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: FaqTile(
                      item: item,
                      expanded: state.expandedId == item.id,
                      onTap: () =>
                          context.read<FaqBloc>().add(FaqItemToggled(item.id)),
                    ),
                  );
                },
              );
            },
          ),
          SliverToBoxAdapter(child: SizedBox(height: 18.h)),
          SliverToBoxAdapter(
            child: BlocSelector<FaqBloc, FaqState, List<ContactChannel>>(
              selector: (state) => state.quoteChannels,
              builder: (context, channels) => FaqQuoteCta(channels: channels),
            ),
          ),
        ],
      ),
    );
  }
}
