import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/category_icons.dart';
import '../../widgets/pf.dart';

/// Reads entries imported before the rules knew these names through the
/// rules the app has now. It shows what would change first; nothing is
/// saved until the user taps the button, and one tap puts it back.
class RecategoriseScreen extends StatefulWidget {
  const RecategoriseScreen({super.key});

  @override
  State<RecategoriseScreen> createState() => _RecategoriseScreenState();
}

/// Entries listed under "a few of them" before saving.
const _sampleSize = 8;

class _RecategoriseScreenState extends State<RecategoriseScreen> {
  bool working = false;

  Future<void> _apply(AppStore store, RecategorisePlan plan) async {
    if (working) return;
    setState(() => working = true);
    final l = context.l10n;
    final moved = await store.applyRecategorise(plan);
    if (!mounted) return;
    setState(() => working = false);
    showPfToast(context, l.recatDone(moved));
  }

  Future<void> _undo(AppStore store) async {
    if (working) return;
    setState(() => working = true);
    final l = context.l10n;
    final put = await store.undoRecategorise();
    if (!mounted) return;
    setState(() => working = false);
    showPfToast(context, l.recatUndone(put));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final c = context.pf;
    final l = context.l10n;
    final plan = store.planRecategorise();
    final run = store.lastRecategorise;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            PfHeader(title: l.recatTitle),
            const SizedBox(height: 14),
            PfNote(icon: LucideIcons.wandSparkles, text: l.recatBody),
            const SizedBox(height: 16),
            if (plan.isEmpty)
              PfEmptyCard(
                icon: LucideIcons.checkCheck,
                title: l.recatNoneTitle,
                body: l.recatNoneBody,
              )
            else ...[
              PfCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.recatWillMove(plan.changes.length),
                      style: pfText(16, weight: w900, color: c.cashIn),
                    ),
                    if (plan.unnamed > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        l.recatStaysImported(plan.unnamed),
                        style: pfText(13, weight: w700, color: c.sub),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PfSectionLabel(l.recatWhereTheyGo),
              const SizedBox(height: 8),
              PfCard(
                child: Column(
                  children: [
                    for (final (i, entry) in plan.byCategory.indexed) ...[
                      if (i > 0) const PfDivider(),
                      _CategoryRow(name: entry.key, count: entry.value),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PfSectionLabel(l.recatSample),
              const SizedBox(height: 8),
              PfCard(
                child: Column(
                  children: [
                    for (final (i, change)
                        in plan.changes.take(_sampleSize).indexed) ...[
                      if (i > 0) const PfDivider(),
                      _ChangeRow(change: change),
                    ],
                    if (plan.changes.length > _sampleSize) ...[
                      const PfDivider(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l.recatSampleMore(
                              plan.changes.length - _sampleSize,
                            ),
                            style: pfText(13, weight: w700, color: c.mute),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PfButton(
                label: l.recatApply(plan.changes.length),
                icon: LucideIcons.wandSparkles,
                height: 56,
                onPressed: working ? null : () => _apply(store, plan),
              ),
            ],
            if (run != null) ...[
              const SizedBox(height: 18),
              PfSectionLabel(l.recatLastRun),
              const SizedBox(height: 8),
              PfCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.recatLastRunCount(run.moved.length),
                      style: pfText(14.5, weight: w900, color: c.ink),
                    ),
                    const SizedBox(height: 10),
                    PfSmallButton(
                      label: l.recatUndo,
                      icon: LucideIcons.undo2,
                      height: 40,
                      radius: 14,
                      background: c.card2,
                      foreground: c.ink,
                      onPressed: working ? null : () => _undo(store),
                    ),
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

/// "Chiya · 23 entries": a category the run would fill, and how many.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.name, required this.count});

  final String name;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          PfIconTile(
            icon: categoryIcon(name),
            background: c.card2,
            foreground: c.sub,
            size: 34,
            radius: 12,
            iconSize: 16,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: pfText(14.5, weight: w800, color: c.ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          PfBadge(label: '$count', fontSize: 12, pill: true),
        ],
      ),
    );
  }
}

/// One entry in the sample: its title, and the category it would take.
class _ChangeRow extends StatelessWidget {
  const _ChangeRow({required this.change});

  final RecategoriseChange change;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            change.entry.title,
            style: pfText(14, weight: w800, color: c.ink),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Text(
                'Imported',
                style: pfText(12.5, weight: w700, color: c.mute),
              ),
              const SizedBox(width: 6),
              Icon(LucideIcons.arrowRight, size: 13, color: c.mute),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  change.category,
                  style: pfText(12.5, weight: w900, color: c.cashIn),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
