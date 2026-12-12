import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/column_map.dart';
import '../../data/import_parser.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/option_sheet.dart';
import '../../widgets/pf.dart';

/// Teaching the importer a bank it does not know: tap a column, say what
/// it holds, watch the rows appear underneath, give the layout a name.
///
/// Pops the [ParsedStatement] it read, or null if the user backs out.
class MapColumnsScreen extends StatefulWidget {
  const MapColumnsScreen({
    super.key,
    required this.bookId,
    required this.fileName,
    required this.rows,
  });

  final String bookId;
  final String fileName;
  final List<List<String>> rows;

  @override
  State<MapColumnsScreen> createState() => _MapColumnsScreenState();
}

class _MapColumnsScreenState extends State<MapColumnsScreen> {
  late ColumnMap map;
  late final TextEditingController name;
  String? error;

  /// Widest row in the file: some rows are short, the header rarely is.
  late final int width = widget.rows.fold<int>(
    0,
    (widest, row) => row.length > widest ? row.length : widest,
  );

  @override
  void initState() {
    super.initState();
    map = ImportParser.suggestMap(widget.rows);
    name = TextEditingController(text: map.name);
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  ParsedStatement get _read => ImportParser.readMapped(
    fileName: widget.fileName,
    bookId: widget.bookId,
    rows: widget.rows,
    map: map,
    source: name.text,
  );

  void _set(ColumnMap next) => setState(() {
    map = next;
    error = null;
  });

  Future<void> _pickRole(int column) async {
    final l = context.l10n;
    final picked = await showOptionSheet<ColumnRole>(
      context,
      title: l.mapPickRole,
      selected: map.roleOf(column),
      options: () => [
        for (final role in ColumnRole.values)
          SheetOption(role, _roleName(l, role), _roleIcon(role)),
      ],
    );
    if (picked == null) return;
    _set(
      picked == ColumnRole.ignore
          ? map.assign(map.roleOf(column), null)
          : map.assign(picked, column),
    );
  }

  Future<void> _pickHeaderRow() async {
    final l = context.l10n;
    final picked = await showOptionSheet<int>(
      context,
      title: l.mapHeadingsPick,
      selected: map.headerRow,
      options: () => [
        SheetOption(-1, l.mapNoHeadings, LucideIcons.minus),
        for (var row = 0; row < widget.rows.length && row < 12; row++)
          SheetOption(
            row,
            '${l.mapHeadingsRow(row + 1)} · '
            '${widget.rows[row].where((c) => c.trim().isNotEmpty).take(3).join(', ')}',
            LucideIcons.tableProperties,
          ),
      ],
    );
    if (picked == null) return;
    _set(
      map.copyWith(
        headerRow: picked,
        signature: signatureOf(widget.rows, picked),
      ),
    );
  }

  Future<void> _use() async {
    final l = context.l10n;
    if (map.date < 0) {
      setState(() => error = l.mapNeedDate);
      return;
    }
    if (!map.usable) {
      setState(() => error = l.mapNeedAmount);
      return;
    }
    final statement = _read;
    if (statement.rows.isEmpty) {
      setState(() => error = l.mapNothingRead);
      return;
    }
    final store = AppScope.read(context);
    final saved = await store.saveColumnMap(map.copyWith(name: name.text));
    if (!mounted) return;
    showPfToast(context, l.mapSaved(saved.name));
    Navigator.pop(context, statement);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pf;
    final statement = map.usable && map.date >= 0 ? _read : null;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            PfHeader(title: l.mapTitle, subtitle: widget.fileName, close: true),
            const SizedBox(height: 12),
            Text(
              l.mapIntro,
              style: pfText(13.5, weight: w600, color: c.sub, height: 1.45),
            ),
            const SizedBox(height: 14),
            _Grid(
              rows: widget.rows,
              width: width,
              map: map,
              roleName: (role) => _roleName(l, role),
              onTapColumn: _pickRole,
            ),
            const SizedBox(height: 14),
            PfCard(
              child: Column(
                children: [
                  PfPickerRow(
                    icon: LucideIcons.tableProperties,
                    label: l.mapHeadings,
                    value: map.headerRow < 0
                        ? l.mapNoHeadings
                        : l.mapHeadingsRow(map.headerRow + 1),
                    onTap: _pickHeaderRow,
                  ),
                  if (map.amount != null) ...[
                    const PfDivider(),
                    PfPickerRow(
                      icon: LucideIcons.arrowDownUp,
                      label: l.mapSignTitle,
                      value: map.outIsNegative
                          ? l.mapSignMinusOut
                          : l.mapSignPlusOut,
                      chevron: false,
                      onTap: () =>
                          _set(map.copyWith(outIsNegative: !map.outIsNegative)),
                    ),
                  ],
                  const PfDivider(),
                  PfField(
                    label: l.mapName,
                    child: TextField(
                      controller: name,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => setState(() {}),
                      style: pfText(17, color: c.ink),
                      decoration: InputDecoration(
                        hintText: l.mapNameHint,
                        hintStyle: pfText(17, color: c.mute),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (statement != null) _Preview(statement: statement),
            if (error != null) ...[
              const SizedBox(height: 14),
              PfErrorBanner(error!),
            ],
            const SizedBox(height: 16),
            PfButton(label: l.mapUse, onPressed: _use),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

String _roleName(AppLocalizations l, ColumnRole role) => switch (role) {
  ColumnRole.date => l.mapRoleDate,
  ColumnRole.description => l.mapRoleDescription,
  ColumnRole.debit => l.mapRoleDebit,
  ColumnRole.credit => l.mapRoleCredit,
  ColumnRole.amount => l.mapRoleAmount,
  ColumnRole.balance => l.mapRoleBalance,
  ColumnRole.reference => l.mapRoleReference,
  ColumnRole.ignore => l.mapRoleIgnore,
};

IconData _roleIcon(ColumnRole role) => switch (role) {
  ColumnRole.date => LucideIcons.calendar,
  ColumnRole.description => LucideIcons.text,
  ColumnRole.debit => LucideIcons.arrowUpRight,
  ColumnRole.credit => LucideIcons.arrowDownLeft,
  ColumnRole.amount => LucideIcons.arrowDownUp,
  ColumnRole.balance => LucideIcons.scale,
  ColumnRole.reference => LucideIcons.hash,
  ColumnRole.ignore => LucideIcons.minus,
};

/// The file as it is, with a tappable role chip over every column.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.rows,
    required this.width,
    required this.map,
    required this.roleName,
    required this.onTapColumn,
  });

  final List<List<String>> rows;
  final int width;
  final ColumnMap map;
  final String Function(ColumnRole role) roleName;
  final void Function(int column) onTapColumn;

  static const _cell = 132.0;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final shown = rows.take(9).toList();
    Color tint(ColumnRole role) => switch (role) {
      ColumnRole.ignore => c.card2,
      ColumnRole.debit => c.outSoft,
      ColumnRole.credit => c.soft,
      _ => c.blueSoft,
    };
    Color ink(ColumnRole role) => switch (role) {
      ColumnRole.ignore => c.mute,
      ColumnRole.debit => c.cashOut,
      ColumnRole.credit => c.cashIn,
      _ => c.blue,
    };
    return PfCard(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (var column = 0; column < width; column++)
                  Padding(
                    padding: const EdgeInsets.only(right: 6, bottom: 8),
                    child: SizedBox(
                      width: _cell,
                      child: Material(
                        color: tint(map.roleOf(column)),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => onTapColumn(column),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    roleName(map.roleOf(column)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: pfText(
                                      12,
                                      weight: w900,
                                      color: ink(map.roleOf(column)),
                                    ),
                                  ),
                                ),
                                Icon(
                                  LucideIcons.chevronDown,
                                  size: 14,
                                  color: ink(map.roleOf(column)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (var index = 0; index < shown.length; index++)
              Row(
                children: [
                  for (var column = 0; column < width; column++)
                    Padding(
                      padding: const EdgeInsets.only(right: 6, bottom: 4),
                      child: SizedBox(
                        width: _cell,
                        child: Text(
                          column < shown[index].length
                              ? shown[index][column]
                              : '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: pfText(
                            12.5,
                            weight: index == map.headerRow ? w900 : w600,
                            color: index < map.firstDataRow ? c.sub : c.ink,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// What comes out of the file as it stands.
class _Preview extends StatelessWidget {
  const _Preview({required this.statement});

  final ParsedStatement statement;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pf;
    return PfCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l.mapPreview(statement.rows.length)}'
            '${l.mapSkipped(statement.ignored.length)}',
            style: pfText(14.5, weight: w900),
          ),
          const SizedBox(height: 10),
          for (final row in statement.rows.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 78,
                    child: Text(
                      dateText('d MMM', row.occurredAt),
                      style: pfText(12.5, weight: w700, color: c.sub),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: pfText(13.5, weight: w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    signedMoney(row.signedAmount),
                    style: pfText(
                      13.5,
                      weight: w900,
                      color: c.amount(row.type == TransactionType.cashIn),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
