import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/app_store.dart';
import '../../data/column_map.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/pf.dart';

/// The statement layouts the user has taught the importer, and a way to
/// forget one that was a mistake.
class ColumnMapsScreen extends StatelessWidget {
  const ColumnMapsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final l = context.l10n;
    final c = context.pf;
    final maps = store.columnMaps;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            PfHeader(title: l.settingsColumnMaps),
            const SizedBox(height: 14),
            if (maps.isEmpty)
              PfEmptyCard(
                icon: LucideIcons.tableProperties,
                title: l.mapKnownTitle,
                body: l.mapKnownBody,
              )
            else ...[
              Text(
                l.mapKnownBody,
                style: pfText(13.5, weight: w600, color: c.sub, height: 1.45),
              ),
              const SizedBox(height: 12),
              PfCard(
                radius: 22,
                child: Column(
                  children: [
                    for (final map in maps) ...[
                      if (map != maps.first) const PfDivider(),
                      _MapRow(map: map),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _MapRow extends StatelessWidget {
  const _MapRow({required this.map});

  final ColumnMap map;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    // The headings as the file writes them, so a layout is recognisable.
    final columns = map.signature
        .split('|')
        .where((part) => part.isNotEmpty)
        .take(4)
        .join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(map.name, style: pfText(15.5, weight: w800)),
                const SizedBox(height: 3),
                Text(
                  columns.isEmpty ? l.mapNoHeadings : columns,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: pfText(12.5, weight: w600, color: c.sub),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l.mapForget,
            onPressed: () => AppScope.read(context).deleteColumnMap(map.id),
            icon: Icon(LucideIcons.trash2, size: 18, color: c.cashOut),
          ),
        ],
      ),
    );
  }
}
