import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/format.dart';
import '../l10n/l10n.dart';
import '../theme/tokens.dart';
import 'month_grid.dart';
import 'pf.dart';

/// Picks a day in whichever calendar the app is reading in.
///
/// Gregorian gets Material's own picker, which people know. Bikram Sambat
/// has no Material picker, and showing January while the rest of the app
/// says Mangsir would be worse than useless — so it gets the app's own
/// month grid, which already counts in the right calendar.
Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) {
  final from = DateUtils.dateOnly(first);
  final until = DateUtils.dateOnly(last);
  final start = DateUtils.dateOnly(initial).isBefore(from)
      ? from
      : (DateUtils.dateOnly(initial).isAfter(until)
            ? until
            : DateUtils.dateOnly(initial));
  if (!inBikramSambat) {
    return showDatePicker(
      context: context,
      initialDate: start,
      firstDate: from,
      lastDate: until,
    );
  }
  return showModalBottomSheet<DateTime>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _BsDateSheet(initial: start, first: from, last: until),
  );
}

class _BsDateSheet extends StatefulWidget {
  const _BsDateSheet({
    required this.initial,
    required this.first,
    required this.last,
  });

  final DateTime initial;
  final DateTime first;
  final DateTime last;

  @override
  State<_BsDateSheet> createState() => _BsDateSheetState();
}

class _BsDateSheetState extends State<_BsDateSheet> {
  late DateTime selected = widget.initial;
  late DateTime month = Cal.month(widget.initial);

  bool _allows(DateTime date) =>
      !date.isBefore(widget.first) && !date.isAfter(widget.last);

  /// Null when stepping that way would leave the allowed range entirely.
  VoidCallback? _step(int delta) {
    final next = Cal.addMonths(month, delta);
    final lastDay = Cal.dayOf(next, Cal.length(next));
    if (lastDay.isBefore(widget.first) || next.isAfter(widget.last)) {
      return null;
    }
    return () => setState(() => month = next);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    final today = DateUtils.dateOnly(DateTime.now());
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              dateText('d MMMM y', selected),
              textAlign: TextAlign.center,
              style: pfText(20, weight: w900),
            ),
            const SizedBox(height: 14),
            MonthGrid(
              month: month,
              selected: selected,
              showOutsideDays: true,
              shortWeekdays: true,
              activity: (_) => (false, false),
              canSelect: _allows,
              onPrev: _step(-1),
              onNext: _step(1),
              onSelect: (date) => Navigator.pop(context, date),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: PfButton(
                    label: l.today,
                    icon: LucideIcons.calendarCheck,
                    style: PfButtonStyle.soft,
                    height: 48,
                    radius: 16,
                    fontSize: 15,
                    onPressed: _allows(today)
                        ? () => Navigator.pop(context, today)
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PfButton(
                    label: l.cancel,
                    style: PfButtonStyle.soft,
                    height: 48,
                    radius: 16,
                    fontSize: 15,
                    onPressed: () => Navigator.pop(context),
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
