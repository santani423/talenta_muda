import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/responsive_center.dart';
import '../../navigation/app_routes.dart';
import 'history_filter.dart';
import 'widgets/history_card.dart';
import 'widgets/history_filter_bar.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryFilter _filter = HistoryFilter.all;

  @override
  Widget build(BuildContext context) {
    final history = AppScope.of(context).history;
    final items = history.where(_filter.matches).toList();
    final counts = {
      for (final f in HistoryFilter.values) f: history.where(f.matches).length,
    };

    return Scaffold(
      appBar: const AppTopBar(title: 'Riwayat Ujian', showBack: false),
      body: Column(
        children: [
          ResponsiveCenter(
            child: HistoryFilterBar(
              selected: _filter,
              counts: counts,
              onSelected: (f) => setState(() => _filter = f),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: items.isEmpty
                  ? EmptyState(
                      key: ValueKey('empty-$_filter'),
                      icon: LucideIcons.inbox,
                      title: 'Belum ada riwayat',
                      message: _filter == HistoryFilter.all
                          ? 'Riwayat ujian Anda akan muncul di sini.'
                          : 'Tidak ada ujian dengan status '
                                '"${_filter.label}".',
                    )
                  : ListView.separated(
                      key: ValueKey(_filter),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        AppSpacing.sm,
                        AppSpacing.page,
                        AppSpacing.xxl,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) => ResponsiveCenter(
                        child: HistoryCard(
                          result: items[index],
                          onDetail: () => Navigator.of(context).pushNamed(
                            AppRoutes.resultDetail,
                            arguments: items[index],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
