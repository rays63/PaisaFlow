import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/recap.dart';
import '../../data/recap_pdf.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/category_icons.dart';
import '../../widgets/pf.dart';

/// The month read back in sentences: what came in, where it went, the
/// places and days it went on, anything unusual, and how the month's
/// commitments turned out. Shareable as an image or a PDF.
class RecapScreen extends StatefulWidget {
  const RecapScreen({super.key, required this.month, this.bookId});

  final DateTime month;

  /// One account, or null for every account in the home currency.
  final String? bookId;

  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

/// The poster is drawn at this width whatever the phone is, so a shared
/// recap looks the same from any device.
const _posterWidth = 390.0;

class _RecapScreenState extends State<RecapScreen> {
  final _poster = GlobalKey();
  late DateTime month = DateTime(widget.month.year, widget.month.month);
  bool sharing = false;

  void _shiftMonth(int delta) =>
      setState(() => month = DateTime(month.year, month.month + delta));

  /// The poster as it is painted, at three times the screen's resolution
  /// so it stays sharp wherever it lands.
  Future<Uint8List> _render() async {
    final boundary =
        _poster.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  String get _stem => 'Paisa Flow · ${dateText('MMMM y', month)}';

  Future<void> _share({required bool pdf}) async {
    if (sharing) return;
    setState(() => sharing = true);
    final l = context.l10n;
    try {
      // Let the button's spinner paint before the frame is captured.
      await Future<void>.delayed(const Duration(milliseconds: 32));
      final png = await _render();
      if (pdf) {
        await Printing.sharePdf(
          bytes: await recapPdf(png),
          filename: '$_stem.pdf',
        );
      } else {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile.fromData(png, mimeType: 'image/png')],
            fileNameOverrides: ['$_stem.png'],
            subject: _stem,
          ),
        );
      }
    } catch (problem) {
      if (mounted) showPfToast(context, l.recapShareFailed('$problem'));
    } finally {
      if (mounted) setState(() => sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final c = context.pf;
    final l = context.l10n;
    final scope = widget.bookId == null ? null : {widget.bookId!};
    final recap = store.monthRecap(month, scope: scope);
    final book = widget.bookId == null ? null : store.bookById(widget.bookId!);
    return Scaffold(
      body: SafeArea(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ListView(
              padding: pagePadding,
              children: [
                PfHeader(
                  title: l.recapTitle,
                  subtitle: book?.name,
                  actions: [
                    PfIconButton(
                      icon: LucideIcons.chevronLeft,
                      tooltip: l.insightsPrevMonth,
                      onPressed: () => _shiftMonth(-1),
                    ),
                    PfIconButton(
                      icon: LucideIcons.chevronRight,
                      tooltip: l.insightsNextMonth,
                      onPressed: () => _shiftMonth(1),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                RecapSheet(recap: recap),
                if (!recap.isEmpty) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: PfButton(
                          label: sharing ? l.recapSharing : l.recapShareImage,
                          icon: LucideIcons.image,
                          height: 52,
                          fontSize: 15,
                          onPressed: sharing ? null : () => _share(pdf: false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PfButton(
                          label: l.recapSharePdf,
                          icon: LucideIcons.fileText,
                          style: PfButtonStyle.neutral,
                          height: 52,
                          fontSize: 15,
                          onPressed: sharing ? null : () => _share(pdf: true),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 30),
              ],
            ),
            // Painted off to the side at a fixed width: what gets shared.
            Positioned(
              left: -_posterWidth - 40,
              top: 0,
              child: RepaintBoundary(
                key: _poster,
                child: Container(
                  width: _posterWidth,
                  color: c.bg,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: RecapSheet(
                    recap: recap,
                    heading: book?.name,
                    branded: true,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The recap itself: the same widget on screen and in the picture that is
/// shared, so what the user sends is what they read.
class RecapSheet extends StatelessWidget {
  const RecapSheet({
    super.key,
    required this.recap,
    this.heading,
    this.branded = false,
  });

  final MonthRecap recap;

  /// The account name, when the recap covers only one.
  final String? heading;

  /// Adds the app's name and the month as a title, for the shared picture.
  final bool branded;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    final monthName = dateText('MMMM y', recap.month);
    if (recap.isEmpty) {
      return PfEmptyCard(
        icon: LucideIcons.bookOpen,
        title: l.recapEmptyTitle,
        body: l.recapEmptyBody(monthName),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (branded) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  monthName,
                  style: pfText(22, weight: w900, color: c.ink),
                ),
              ),
              Text(
                l.appName,
                style: pfText(12, weight: w900, color: c.mute),
              ),
            ],
          ),
          if (heading != null)
            Text(
              heading!,
              style: pfText(12.5, weight: w800, color: c.sub),
            ),
          const SizedBox(height: 12),
        ] else ...[
          Text(
            monthName,
            style: pfText(22, weight: w900, color: c.ink),
          ),
          const SizedBox(height: 12),
        ],
        _Headline(recap: recap),
        const SizedBox(height: 14),
        _Section(
          label: l.recapWhereLabel,
          child: _Movers(recap: recap),
        ),
        if (recap.places.isNotEmpty) ...[
          const SizedBox(height: 14),
          _Section(
            label: l.recapPlacesLabel,
            child: _Places(recap: recap),
          ),
        ],
        if (recap.days.isNotEmpty) ...[
          const SizedBox(height: 14),
          _Section(
            label: l.recapDaysLabel,
            child: _Days(recap: recap),
          ),
        ],
        if (recap.notes.isNotEmpty) ...[
          const SizedBox(height: 14),
          _Section(
            label: l.recapNoticedLabel,
            child: _Notes(recap: recap),
          ),
        ],
        if (recap.commitments.isNotEmpty) ...[
          const SizedBox(height: 14),
          _Section(
            label: l.recapCommitLabel,
            child: _Commitments(recap: recap),
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PfSectionLabel(label),
      const SizedBox(height: 8),
      PfCard(child: child),
    ],
  );
}

/// In, out, kept, and how that sits against the month before.
class _Headline extends StatelessWidget {
  const _Headline({required this.recap});

  final MonthRecap recap;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    final currency = recap.currency;
    final last = dateText(
      'MMMM',
      DateTime(recap.month.year, recap.month.month - 1),
    );
    final change = recap.spendingChange;
    // A difference under a twentieth of the month is not worth a sentence.
    final same =
        recap.lastSpending > 0 && change.abs() < recap.lastSpending * .05;
    return PfCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            recap.income > 0
                ? l.recapHeadline(
                    money(recap.income, currency),
                    money(recap.spending, currency),
                  )
                : l.recapHeadlineOutOnly(money(recap.spending, currency)),
            style: pfText(17, weight: w900, color: c.ink, height: 1.35),
          ),
          const SizedBox(height: 6),
          Text(
            recap.kept >= 0 && recap.keptShare != null
                ? l.recapKept(
                    money(recap.kept, currency),
                    ((recap.keptShare ?? 0) * 100).round().toString(),
                  )
                : l.recapOverspent(money(recap.kept.abs(), currency)),
            style: pfText(
              14.5,
              weight: w800,
              color: recap.kept >= 0 ? c.cashIn : c.cashOut,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            !recap.hasPrevious
                ? l.recapVsLastNone
                : same
                ? l.recapVsLastSame(last)
                : change > 0
                ? l.recapVsLastMore(money(change, currency), last)
                : l.recapVsLastLess(money(-change, currency), last),
            style: pfText(13.5, weight: w800, color: c.sub),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              PfBadge(label: l.recapEntryCount(recap.entries), fontSize: 11.5),
              const SizedBox(width: 8),
              Flexible(
                child: PfBadge(
                  label: l.recapQuietDays(recap.quietDays),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Spending by category, with the move on last month.
class _Movers extends StatelessWidget {
  const _Movers({required this.recap});

  final MonthRecap recap;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    final biggest = recap.movers.isEmpty ? 0.0 : recap.movers.first.amount;
    return Column(
      children: [
        for (final (i, mover) in recap.movers.indexed) ...[
          if (i > 0) const PfDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
            child: Row(
              children: [
                PfIconTile(
                  icon: categoryIcon(mover.category),
                  background: c.card2,
                  foreground: c.sub,
                  size: 32,
                  radius: 11,
                  iconSize: 15,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mover.category,
                        style: pfText(14, weight: w800, color: c.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // A bar against the biggest category, so the shape
                      // of the month reads at a glance.
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: biggest <= 0 ? 0 : mover.amount / biggest,
                          minHeight: 5,
                          backgroundColor: c.card2,
                          valueColor: AlwaysStoppedAnimation(c.cashIn),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money(mover.amount, recap.currency),
                      style: pfText(14, weight: w900, color: c.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mover.previous <= 0
                          ? l.recapMoverNew
                          : mover.change.abs() < mover.previous * .05
                          ? l.recapMoverSame
                          : mover.change > 0
                          ? l.recapMoverUp(money(mover.change, recap.currency))
                          : l.recapMoverDown(
                              money(-mover.change, recap.currency),
                            ),
                      style: pfText(
                        11.5,
                        weight: w800,
                        color: mover.previous <= 0
                            ? c.blue
                            : mover.change > 0
                            ? c.cashOut
                            : c.sub,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Places extends StatelessWidget {
  const _Places({required this.recap});

  final MonthRecap recap;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    return Column(
      children: [
        for (final (i, place) in recap.places.indexed) ...[
          if (i > 0) const PfDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              place.name,
                              style: pfText(14, weight: w800, color: c.ink),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (place.isNew) ...[
                            const SizedBox(width: 6),
                            PfBadge(
                              label: l.recapPlaceNew,
                              fontSize: 10,
                              background: c.blueSoft,
                              foreground: c.blue,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l.recapPlaceTimes(place.count),
                        style: pfText(12, weight: w700, color: c.sub),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  money(place.amount, recap.currency),
                  style: pfText(14, weight: w900, color: c.ink),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Days extends StatelessWidget {
  const _Days({required this.recap});

  final MonthRecap recap;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    return Column(
      children: [
        for (final (i, day) in recap.days.indexed) ...[
          if (i > 0) const PfDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateText('EEEE d MMMM', day.date),
                        style: pfText(14, weight: w800, color: c.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l.recapEntryCount(day.count),
                        style: pfText(12, weight: w700, color: c.sub),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  money(day.amount, recap.currency),
                  style: pfText(14, weight: w900, color: c.ink),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Notes extends StatelessWidget {
  const _Notes({required this.recap});

  final MonthRecap recap;

  static IconData _icon(RecapNoteKind kind) => switch (kind) {
    RecapNoteKind.budget => LucideIcons.triangleAlert,
    RecapNoteKind.spike => LucideIcons.trendingUp,
    RecapNoteKind.quiet => LucideIcons.moon,
    RecapNoteKind.newPlace => LucideIcons.sparkles,
    RecapNoteKind.biggest => LucideIcons.receiptText,
  };

  String _text(AppLocalizations l, RecapNote note) {
    final currency = recap.currency;
    return switch (note.kind) {
      RecapNoteKind.budget when note.subject.isEmpty => l.recapNoteBudgetAll(
        money(note.amount, currency),
        money(note.reference, currency),
      ),
      RecapNoteKind.budget => l.recapNoteBudget(
        note.subject,
        money(note.amount, currency),
        money(note.reference, currency),
      ),
      RecapNoteKind.spike => l.recapNoteSpike(
        note.subject,
        money(note.amount, currency),
        money(note.reference, currency),
      ),
      RecapNoteKind.quiet => l.recapNoteQuiet(
        note.subject,
        money(note.reference, currency),
      ),
      RecapNoteKind.newPlace when note.count > 1 => l.recapNoteNewPlaceTimes(
        note.subject,
        note.count,
        money(note.amount, currency),
      ),
      RecapNoteKind.newPlace => l.recapNoteNewPlace(
        note.subject,
        money(note.amount, currency),
      ),
      RecapNoteKind.biggest => l.recapNoteBiggest(
        note.subject,
        money(note.amount, currency),
        (note.reference * 100).round().toString(),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    return Column(
      children: [
        for (final (i, note) in recap.notes.indexed) ...[
          if (i > 0) const PfDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _icon(note.kind),
                  size: 16,
                  color: note.kind == RecapNoteKind.budget ? c.gold : c.sub,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _text(l, note),
                    style: pfText(
                      13.5,
                      weight: w700,
                      color: c.ink,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Commitments extends StatelessWidget {
  const _Commitments({required this.recap});

  final MonthRecap recap;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    // Nothing is late until the month is over.
    final missed = recap.running
        ? const <RecapCommitment>[]
        : recap.commitmentsMissed;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.recapCommitPaid(
              money(recap.commitmentsPaid, recap.currency),
              money(recap.commitmentsDue, recap.currency),
            ),
            style: pfText(14, weight: w800, color: c.ink, height: 1.35),
          ),
          const SizedBox(height: 6),
          if (recap.running)
            Text(
              l.recapCommitStillRunning,
              style: pfText(13, weight: w800, color: c.sub),
            )
          else if (missed.isEmpty)
            Text(
              l.recapCommitAllMet,
              style: pfText(13, weight: w800, color: c.cashIn),
            )
          else ...[
            Text(
              l.recapCommitMissedLabel,
              style: pfText(12.5, weight: w800, color: c.mute),
            ),
            const SizedBox(height: 4),
            for (final item in missed)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Row(
                  children: [
                    Icon(LucideIcons.circleDashed, size: 13, color: c.gold),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        item.title,
                        style: pfText(13, weight: w800, color: c.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      money(item.due, recap.currency),
                      style: pfText(13, weight: w900, color: c.gold),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
