import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format.dart';
import '../../data/allowance.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/pf.dart';

/// "Rs 1,480 a day for the 18 days left" — what is actually free to
/// spend, once the month's promises are taken off. Tapping it shows the
/// subtraction.
class SafeToSpendCard extends StatelessWidget {
  const SafeToSpendCard({super.key, required this.allowance});

  final Allowance allowance;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pf;
    final cur = allowance.currency;
    final short = allowance.short;
    return PfCard(
      padding: const EdgeInsets.all(18),
      onTap: () => showAllowanceSheet(context, allowance),
      child: Row(
        children: [
          PfIconTile(
            icon: short ? LucideIcons.triangleAlert : LucideIcons.wallet,
            background: short ? c.outSoft : c.soft,
            foreground: short ? c.cashOut : c.cashIn,
            size: 46,
            radius: 16,
            iconSize: 21,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  short
                      ? l.safeShortTitle(money(-allowance.free, cur))
                      : l.safeTitle,
                  style: pfText(12.5, weight: w800, color: c.sub),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    short
                        ? l.safeShortBody
                        : l.safePerDay(money(allowance.perDay, cur)),
                    style: pfText(
                      short ? 13.5 : 21,
                      weight: w900,
                      color: short ? c.ink : c.cashIn,
                    ),
                  ),
                ),
                if (!short) ...[
                  const SizedBox(height: 1),
                  Text(
                    l.safeDaysLeft(allowance.daysLeft),
                    style: pfText(12.5, weight: w700, color: c.sub),
                  ),
                ],
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, size: 18, color: c.mute),
        ],
      ),
    );
  }
}

/// The working: what is there, what is promised, what that leaves.
Future<void> showAllowanceSheet(BuildContext context, Allowance allowance) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _AllowanceSheet(allowance: allowance),
    );

class _AllowanceSheet extends StatelessWidget {
  const _AllowanceSheet({required this.allowance});

  final Allowance allowance;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pf;
    final cur = allowance.currency;
    Widget line(String label, String value, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: pfText(
                strong ? 15 : 14,
                weight: strong ? w900 : w700,
                color: strong ? c.ink : c.sub,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(value, style: pfText(strong ? 16 : 14.5, weight: w900)),
        ],
      ),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .85,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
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
            Text(l.safeWorkingTitle, style: pfText(19, weight: w900)),
            const SizedBox(height: 10),
            line(l.safeInAccounts, money(allowance.available, cur)),
            const PfDivider(),
            line(
              l.safeSpokenFor,
              allowance.committed == 0
                  ? money(0, cur)
                  : '− ${money(allowance.committed, cur)}',
            ),
            for (final item in allowance.lines)
              Padding(
                padding: const EdgeInsets.only(left: 14, bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: pfText(12.5, weight: w700, color: c.mute),
                      ),
                    ),
                    Text(
                      money(-item.amount, cur),
                      style: pfText(12.5, weight: w700, color: c.mute),
                    ),
                  ],
                ),
              ),
            if (allowance.lines.isEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 14, bottom: 4),
                child: Text(
                  l.safeNothingOwed,
                  style: pfText(12.5, weight: w700, color: c.mute),
                ),
              ),
            const PfDivider(),
            line(l.safeFree, money(allowance.free, cur), strong: true),
            line(
              l.safeOverDays(allowance.daysLeft),
              l.safePerDay(money(allowance.perDay, cur)),
              strong: true,
            ),
            const SizedBox(height: 14),
            if (allowance.spent > 0)
              PfNote(
                icon: LucideIcons.chartLine,
                text: l.safeSoFar(money(allowance.spentPerDaySoFar, cur)),
              ),
            const SizedBox(height: 10),
            PfNote(icon: LucideIcons.info, text: l.safeNote),
          ],
        ),
      ),
    );
  }
}
