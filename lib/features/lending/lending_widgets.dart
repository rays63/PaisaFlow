import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/lending.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/pf.dart';
import '../split/split_widgets.dart';

/// How much of a loan has come back, as a bar.
class LoanProgress extends StatelessWidget {
  const LoanProgress({super.key, required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final share = loan.amount <= 0
        ? 0.0
        : (loan.repaid / loan.amount).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: share,
        minHeight: 8,
        backgroundColor: c.card2,
        valueColor: AlwaysStoppedAnimation(loan.isLent ? c.cashIn : c.pri),
      ),
    );
  }
}

/// "3 days late", "Due in 5 days", or the date itself.
class LoanDueBadge extends StatelessWidget {
  const LoanDueBadge({super.key, required this.loan, this.now});

  final Loan loan;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pf;
    final days = loan.daysLeft(now);
    if (days == null) return const SizedBox.shrink();
    if (loan.settled) {
      return PfBadge(
        label: loan.writtenOffAt != null
            ? l.lendingWrittenOff
            : l.lendingSettled,
        background: c.card2,
        foreground: c.sub,
      );
    }
    if (days < 0) {
      return PfBadge(
        label: l.lendingOverdue(-days),
        background: c.outSoft,
        foreground: c.cashOut,
      );
    }
    if (days <= 7) {
      return PfBadge(
        label: l.lendingDueIn(days),
        background: c.goldSoft,
        foreground: c.gold,
      );
    }
    return PfBadge(
      label: l.lendingDueOn(dateText('d MMM', loan.dueOn!)),
      background: c.card2,
      foreground: c.sub,
    );
  }
}

/// One loan in a list: who, what is still out, and when it is due.
class LoanRow extends StatelessWidget {
  const LoanRow({super.key, required this.loan, required this.onTap});

  final Loan loan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final l = context.l10n;
    final c = context.pf;
    final name = store.friendById(loan.friendId)?.name ?? '';
    final settled = loan.settled;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Opacity(
              opacity: settled ? .45 : 1,
              child: PersonAvatar(
                name: name,
                color: personColor(store, loan.friendId),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loan.isLent
                        ? l.lendingLentTo(name)
                        : l.lendingBorrowedFrom(name),
                    style: pfText(
                      15,
                      weight: w800,
                      color: settled ? c.sub : c.ink,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        dateText('d MMM y', loan.at),
                        style: pfText(12.5, color: c.sub),
                      ),
                      if (loan.dueOn != null) ...[
                        const SizedBox(width: 8),
                        Flexible(child: LoanDueBadge(loan: loan)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  money(
                    settled ? loan.amount : loan.outstanding,
                    loan.currency,
                  ),
                  style: pfText(
                    16,
                    weight: w900,
                    color: settled
                        ? c.sub
                        : (loan.isLent ? c.cashIn : c.cashOut),
                  ),
                ),
                if (!settled && loan.repaid > 0)
                  Text(
                    l.lendingOf(money(loan.amount, loan.currency)),
                    style: pfText(11.5, color: c.mute),
                  ),
              ],
            ),
            Icon(LucideIcons.chevronRight, size: 18, color: c.mute),
          ],
        ),
      ),
    );
  }
}
