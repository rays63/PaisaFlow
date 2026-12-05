import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/date_picker.dart';
import '../../widgets/pf.dart';

/// Two dates the user picked, both days included.
typedef DateSpan = ({DateTime from, DateTime to});

/// Asks for a span of dates to read the trend over. Null when dismissed.
Future<DateSpan?> showRangeSheet(BuildContext context, {DateSpan? current}) =>
    showModalBottomSheet<DateSpan>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _RangeSheet(current: current),
    );

class _RangeSheet extends StatefulWidget {
  const _RangeSheet({this.current});

  final DateSpan? current;

  @override
  State<_RangeSheet> createState() => _RangeSheetState();
}

class _RangeSheetState extends State<_RangeSheet> {
  late DateTime from =
      widget.current?.from ??
      DateUtils.dateOnly(DateTime.now()).subtract(const Duration(days: 29));
  late DateTime to = widget.current?.to ?? DateUtils.dateOnly(DateTime.now());
  String? error;

  /// Both days counted, so a single day reads as one and not none.
  int get days => to.difference(from).inDays + 1;

  bool get backwards => to.isBefore(from);

  Future<void> _pick({required bool start}) async {
    final picked = await pickDate(
      context,
      initial: start ? from : to,
      first: DateTime(2000),
      last: DateTime.now().add(const Duration(days: 366)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (start) {
        from = picked;
        // Moving the start past the end drags the end with it, rather
        // than leaving a range that says nothing.
        if (to.isBefore(from)) to = from;
      } else {
        to = picked;
      }
      error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pf;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: c.line,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            Text(l.insightsRangePick, style: pfText(19, weight: w900)),
            const SizedBox(height: 14),
            PfCard(
              child: Column(
                children: [
                  PfPickerRow(
                    icon: LucideIcons.calendarArrowUp,
                    label: l.insightsRangeFrom,
                    value: dateText('d MMM y', from),
                    onTap: () => _pick(start: true),
                  ),
                  const PfDivider(),
                  PfPickerRow(
                    icon: LucideIcons.calendarArrowDown,
                    label: l.insightsRangeTo,
                    value: dateText('d MMM y', to),
                    onTap: () => _pick(start: false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (backwards)
              PfErrorBanner(l.insightsRangeBackwards)
            else
              Center(
                child: Text(
                  l.insightsRangeDays(days),
                  style: pfText(14, weight: w800, color: c.sub),
                ),
              ),
            const SizedBox(height: 14),
            PfButton(
              label: l.insightsRangeUse,
              onPressed: backwards
                  ? null
                  : () => Navigator.pop(context, (from: from, to: to)),
            ),
          ],
        ),
      ),
    );
  }
}
