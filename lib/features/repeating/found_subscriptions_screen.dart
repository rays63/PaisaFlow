import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../data/subscriptions.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/category_icons.dart';
import '../../widgets/pf.dart';

/// What the app noticed repeating in entries that are already in the
/// ledger. Nothing is added until the user says so.
class FoundSubscriptionsScreen extends StatelessWidget {
  const FoundSubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final l = context.l10n;
    final c = context.pf;
    final found = store.foundSubscriptions();
    final cur = store.defaultCurrency;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            PfHeader(title: l.subsTitle),
            const SizedBox(height: 14),
            if (found.isEmpty)
              PfEmptyCard(
                icon: LucideIcons.repeat,
                title: l.subsNoneTitle,
                body: l.subsNoneBody,
              )
            else ...[
              PfCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.subsFoundTitle(found.length),
                      style: pfText(17, weight: w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.subsFoundBody,
                      style: pfText(
                        13,
                        weight: w600,
                        color: c.sub,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l.subsTotal(
                        money(monthlyCost(found), cur),
                        l.subsCount(found.length),
                      ),
                      style: pfText(15.5, weight: w900, color: c.cashOut),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final item in found) ...[
                _FoundCard(found: item, currency: cur),
                const SizedBox(height: 10),
              ],
            ],
            if (store.dismissedSubscriptions.isNotEmpty) ...[
              const SizedBox(height: 6),
              PfButton(
                label: l.subsRestore,
                icon: LucideIcons.rotateCcw,
                style: PfButtonStyle.soft,
                height: 50,
                radius: 18,
                fontSize: 15,
                onPressed: () async {
                  await store.restoreSubscriptions();
                  if (!context.mounted) return;
                  showPfToast(context, l.subsRestored);
                },
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _FoundCard extends StatelessWidget {
  const _FoundCard({required this.found, required this.currency});

  final FoundSubscription found;
  final String currency;

  String _every(AppLocalizations l) => switch (found.repeat) {
    Repeat.weekly => l.subsEveryWeek,
    Repeat.yearly => l.subsEveryYear,
    _ => l.subsEveryMonth,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pf;
    final store = AppScope.read(context);
    return PfCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PfIconTile(
                icon: categoryIcon(found.category),
                background: c.card2,
                foreground: c.sub,
                size: 42,
                radius: 14,
                iconSize: 19,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      found.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: pfText(16, weight: w900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_every(l)} · '
                      '${l.subsSince(l.subsSeen(found.times), dateText('MMM y', found.entries.first.occurredAt))}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: pfText(12.5, weight: w700, color: c.sub),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    money(found.amount, currency),
                    style: pfText(16, weight: w900, color: c.cashOut),
                  ),
                  if (!found.sameEveryTime)
                    Text(
                      l.subsVaries,
                      style: pfText(11, weight: w700, color: c.mute),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          PfBadge(
            label: l.subsNext(dateText('d MMM', found.nextExpected)),
            background: c.blueSoft,
            foreground: c.blue,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PfButton(
                  label: l.subsAdd,
                  icon: LucideIcons.plus,
                  height: 46,
                  radius: 16,
                  fontSize: 14,
                  onPressed: () async {
                    await store.adoptSubscription(found);
                    if (!context.mounted) return;
                    showPfToast(context, l.subsAdded(found.title));
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PfButton(
                  label: l.subsNotOne,
                  style: PfButtonStyle.neutral,
                  height: 46,
                  radius: 16,
                  fontSize: 14,
                  onPressed: () async {
                    await store.dismissSubscription(found.key);
                    if (!context.mounted) return;
                    showPfToast(context, l.subsDismissed);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
