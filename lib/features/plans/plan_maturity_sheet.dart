import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/amount_input.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/plans.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/account_type.dart';
import '../../widgets/option_sheet.dart';
import '../../widgets/date_picker.dart';
import '../../widgets/pf.dart';

/// Asks what a deposit actually matured at. The difference from what the
/// account holds is recorded as interest, the money can move on to
/// another account, and the plan closes.
Future<void> showPlanMaturitySheet(BuildContext context, Plan plan) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PlanMaturitySheet(plan: plan),
  );
}

class _PlanMaturitySheet extends StatefulWidget {
  const _PlanMaturitySheet({required this.plan});

  final Plan plan;

  @override
  State<_PlanMaturitySheet> createState() => _PlanMaturitySheetState();
}

class _PlanMaturitySheetState extends State<_PlanMaturitySheet> {
  late final AppStore store = AppScope.read(context);
  late final TextEditingController amount = TextEditingController(
    text: _estimate,
  );
  late DateTime when = widget.plan.endsOn ?? DateTime.now();

  /// Where the money goes next; null means it stays in the account.
  String? toId;
  String? error;

  String get _estimate {
    final maturity = store.planMaturity(widget.plan);
    return maturity == null ? '' : maturity.round().toString();
  }

  @override
  void initState() {
    super.initState();
    if (when.isAfter(DateTime.now())) when = DateTime.now();
    toId = widget.plan.fromBookId;
  }

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  Future<void> _pickTo() async {
    final book = store.bookById(widget.plan.bookId);
    final l = context.l10n;
    final picked = await showOptionSheet<String>(
      context,
      title: l.planMaturityMove,
      selected: toId ?? '',
      options: () => [
        SheetOption('', l.planMaturityStay, LucideIcons.piggyBank),
        for (final b in store.books)
          if (b.id != widget.plan.bookId && b.currency == book?.currency)
            SheetOption(b.id, b.name, accountTypeIcon(b.accountType)),
      ],
    );
    if (picked != null) setState(() => toId = picked.isEmpty ? null : picked);
  }

  Future<void> _save() async {
    final l = context.l10n;
    final currency = store.bookById(widget.plan.bookId)?.currency ?? 'NPR';
    final read = readAmount(amount.text);
    if (read.value == null) {
      setState(
        () => error = switch (read.problem) {
          AmountProblem.tooLarge => l.amountTooLarge(
            money(maxAmount, currency),
          ),
          _ => l.planErrAmount,
        },
      );
      return;
    }
    await store.recordMaturity(
      widget.plan,
      total: read.value!,
      toBookId: toId,
      when: when,
    );
    if (!mounted) return;
    Navigator.pop(context);
    showPfToast(context, l.planMaturityDone);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    final book = store.bookById(widget.plan.bookId);
    final currency = book?.currency ?? 'NPR';
    final held = store.balanceFor(widget.plan.bookId);
    final typed = readAmount(amount.text).value;
    final interest = typed == null ? null : typed - held;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(l.planMatureRecord, style: pfText(19, weight: w900)),
          const SizedBox(height: 6),
          Text(
            l.planMatureNote,
            style: pfText(13.5, weight: w700, color: c.sub),
          ),
          const SizedBox(height: 14),
          PfCard(
            child: PfField(
              label: l.planMaturityReceived,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    Currency.of(currency).symbol,
                    style: pfText(20, weight: w900, color: c.sub),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: amount,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: const [AmountInputFormatter()],
                      onChanged: (_) => setState(() => error = null),
                      style: pfText(26, weight: w900, color: c.ink),
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: pfText(26, weight: w900, color: c.mute),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            PfErrorBanner(error!),
          ],
          const SizedBox(height: 12),
          PfCard(
            child: Column(
              children: [
                PfPickerRow(
                  icon: LucideIcons.calendar,
                  label: l.entryDateTime,
                  value: dateText('d MMM y', when),
                  onTap: () async {
                    final picked = await pickDate(
                      context,
                      initial: when,
                      first: widget.plan.startDate,
                      last: DateTime.now(),
                    );
                    if (picked != null) setState(() => when = picked);
                  },
                ),
                const PfDivider(),
                PfPickerRow(
                  icon: LucideIcons.arrowRightLeft,
                  label: l.planMaturityMove,
                  value: store.bookById(toId ?? '')?.name ?? l.planMaturityStay,
                  onTap: _pickTo,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // What the app will record, so nothing is a surprise.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: c.card2,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.trendingUp, size: 18, color: c.sub),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.planMaturityInterest(
                      signedMoney(interest ?? 0, currency),
                    ),
                    style: pfText(12.5, weight: w700, color: c.sub),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PfButton(label: l.save, icon: LucideIcons.check, onPressed: _save),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
