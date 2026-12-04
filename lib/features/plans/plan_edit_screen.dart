import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/amount_input.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../data/plans.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/account_type.dart';
import '../../widgets/option_sheet.dart';
import '../../widgets/discard_guard.dart';
import '../../widgets/date_picker.dart';
import '../../widgets/pf.dart';

IconData planKindIcon(PlanKind kind) => switch (kind) {
  PlanKind.loanEmi => LucideIcons.handCoins,
  PlanKind.recurringDeposit => LucideIcons.piggyBank,
  PlanKind.sip => LucideIcons.trendingUp,
  PlanKind.fixedDeposit => LucideIcons.landmark,
  PlanKind.other => LucideIcons.calendarSync,
};

String planKindLabel(AppLocalizations l, PlanKind kind) => switch (kind) {
  PlanKind.loanEmi => l.planKindLoan,
  PlanKind.recurringDeposit => l.planKindRd,
  PlanKind.sip => l.planKindSip,
  PlanKind.fixedDeposit => l.planKindFd,
  PlanKind.other => l.planKindOther,
};

/// The kinds that make sense for an account: a loan is repaid, savings
/// mature, an investment is put in month by month.
List<PlanKind> planKindsFor(AccountType type) => switch (type) {
  AccountType.loan => const [PlanKind.loanEmi, PlanKind.other],
  AccountType.savings => const [
    PlanKind.recurringDeposit,
    PlanKind.fixedDeposit,
    PlanKind.other,
  ],
  AccountType.investment => const [PlanKind.sip, PlanKind.other],
  _ => const [PlanKind.other],
};

/// Sets up or edits the plan on an account.
class PlanEditScreen extends StatefulWidget {
  const PlanEditScreen({super.key, required this.bookId, this.existing});

  final String bookId;
  final Plan? existing;

  @override
  State<PlanEditScreen> createState() => _PlanEditScreenState();
}

class _PlanEditScreenState extends State<PlanEditScreen> {
  late final store = AppScope.read(context);
  late final List<PlanKind> kinds = planKindsFor(
    store.bookById(widget.bookId)?.accountType ?? AccountType.other,
  );
  late PlanKind kind = widget.existing?.kind ?? kinds.first;
  late final amount = TextEditingController(text: _startingAmount());

  /// A new loan plan starts from what the account says is owed.
  String _startingAmount() {
    if (widget.existing != null) {
      return widget.existing!.amount.toStringAsFixed(0);
    }
    final owed = -store.balanceFor(widget.bookId);
    return kinds.first == PlanKind.loanEmi && owed > 0
        ? owed.round().toString()
        : '';
  }

  late final rate = TextEditingController(
    text: (widget.existing?.rate ?? 0) == 0
        ? ''
        : widget.existing!.rate.toString(),
  );
  late final bank = TextEditingController(
    text: widget.existing?.maturityOverride?.toStringAsFixed(0) ?? '',
  );
  late int months = widget.existing?.months ?? 24;
  late DateTime start = DateUtils.dateOnly(
    widget.existing?.startDate ?? DateTime.now(),
  );
  late String? fromId = widget.existing?.fromBookId ?? _defaultFrom();
  String? error;

  bool get editing => widget.existing != null;

  /// A bank account in the same currency is the usual source.
  String? _defaultFrom() {
    final book = store.bookById(widget.bookId);
    final same = store.books.where(
      (b) => b.id != widget.bookId && b.currency == book?.currency,
    );
    return (same.where((b) => b.accountType == AccountType.bank).firstOrNull ??
            same.firstOrNull)
        ?.id;
  }

  @override
  void dispose() {
    amount.dispose();
    rate.dispose();
    bank.dispose();
    super.dispose();
  }

  Future<void> _pickMonths() async {
    final picked = await showOptionSheet<int>(
      context,
      title: context.l10n.planMonths,
      selected: months,
      options: () => [
        for (final m in const [6, 12, 18, 24, 36, 48, 60, 84, 120])
          SheetOption(m, context.l10n.planMonthsValue(m), LucideIcons.calendar),
      ],
    );
    if (picked != null) setState(() => months = picked);
  }

  Future<void> _pickFrom() async {
    final book = store.bookById(widget.bookId);
    final picked = await showOptionSheet<String>(
      context,
      title: context.l10n.planFrom,
      selected: fromId,
      options: () => [
        for (final b in store.books)
          if (b.id != widget.bookId && b.currency == book?.currency)
            SheetOption(b.id, b.name, accountTypeIcon(b.accountType)),
      ],
    );
    if (picked != null) setState(() => fromId = picked);
  }

  Future<void> _save() async {
    final l = context.l10n;
    final value = readAmount(amount.text);
    if (value.value == null) {
      setState(() => error = l.planErrAmount);
      return;
    }
    if (kind != PlanKind.sip && months <= 0) {
      setState(() => error = l.planErrMonths);
      return;
    }
    final plan = Plan(
      id: widget.existing?.id ?? AppStore.newId('plan'),
      bookId: widget.bookId,
      kind: kind,
      amount: value.value!,
      rate: double.tryParse(rate.text.trim()) ?? 0,
      months: kind == PlanKind.sip ? months : months,
      startDate: start,
      fromBookId: kind.isMonthly ? fromId : null,
      recurringId: widget.existing?.recurringId,
      paused: widget.existing?.paused ?? false,
      endedAt: widget.existing?.endedAt,
      maturityOverride: kind.hasMaturity
          ? double.tryParse(bank.text.replaceAll(',', '').trim())
          : null,
    );
    await store.savePlan(plan);
    if (!mounted) return;
    showPfToast(context, l.planSaved);
    Navigator.pop(context);
  }

  /// Anything typed that isn't saved yet.
  bool _dirty() =>
      amount.text.trim() != _startingAmount() ||
      rate.text.trim().isNotEmpty ||
      bank.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final c = context.pf;
    final l = context.l10n;
    final book = store.bookById(widget.bookId);
    final currency = book?.currency ?? 'NPR';
    final typed = readAmount(amount.text).value ?? 0;
    final years = double.tryParse(rate.text.trim()) ?? 0;
    final lump = kind == PlanKind.fixedDeposit;
    return DiscardGuard(
      dirty: _dirty,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: pagePadding,
            children: [
              PfHeader(
                title: editing ? l.planEdit : l.planNew,
                subtitle: book?.name,
              ),
              const SizedBox(height: 14),
              if (kinds.length > 1) ...[
                PfSectionLabel(l.planKindLabel),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in kinds)
                      PfChoiceChip(
                        label: planKindLabel(l, option),
                        icon: planKindIcon(option),
                        selected: option == kind,
                        onTap: () => setState(() => kind = option),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              PfCard(
                child: PfField(
                  label: switch (kind) {
                    PlanKind.loanEmi => l.planAmountLoan,
                    PlanKind.fixedDeposit => l.planAmountLump,
                    _ => l.planAmountMonthly,
                  },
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
                          autofocus: !editing,
                          keyboardType: TextInputType.number,
                          inputFormatters: const [
                            AmountInputFormatter(decimals: false),
                          ],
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
                    if (kind != PlanKind.sip) ...[
                      PfField(
                        label: l.planRate,
                        optional: true,
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: rate,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                onChanged: (_) => setState(() {}),
                                style: pfText(16, weight: w800, color: c.ink),
                                decoration: InputDecoration(
                                  hintText: l.planRateHint,
                                  hintStyle: pfText(
                                    15,
                                    weight: w700,
                                    color: c.mute,
                                  ),
                                ),
                              ),
                            ),
                            Text('%', style: pfText(16, weight: w900)),
                          ],
                        ),
                      ),
                      const PfDivider(),
                    ],
                    PfPickerRow(
                      icon: LucideIcons.calendarRange,
                      label: l.planMonths,
                      value: months > 0
                          ? l.planMonthsValue(months)
                          : l.planNoEnd,
                      onTap: _pickMonths,
                    ),
                    const PfDivider(),
                    PfPickerRow(
                      icon: LucideIcons.calendar,
                      label: lump ? l.planStartLump : l.planStart,
                      value: dateText('d MMM y', start),
                      onTap: () async {
                        final picked = await pickDate(
                          context,
                          initial: start,
                          first: DateTime(2000),
                          last: DateTime(2100),
                        );
                        if (picked != null) setState(() => start = picked);
                      },
                    ),
                    if (kind.isMonthly) ...[
                      const PfDivider(),
                      PfPickerRow(
                        icon: LucideIcons.wallet,
                        label: l.planFrom,
                        value:
                            store.bookById(fromId ?? '')?.name ?? l.planNoEnd,
                        onTap: _pickFrom,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // What the plan works out to, so the figures are visible before
              // saving.
              if (kind == PlanKind.loanEmi && typed > 0 && months > 0)
                _Figure(
                  label: l.planEmi,
                  value: money(
                    emiFor(typed, years, months).roundToDouble(),
                    currency,
                  ),
                  note: l.planPayoff(
                    dateText('MMM y', Cal.addMonths(start, months)),
                  ),
                )
              else if (kind.hasMaturity && typed > 0 && months > 0)
                _Figure(
                  label: bank.text.trim().isEmpty
                      ? l.planMaturityEst
                      : l.planMaturityBank,
                  value: money(
                    (double.tryParse(bank.text.replaceAll(',', '').trim()) ??
                            (kind == PlanKind.fixedDeposit
                                ? fdMaturity(typed, years, months)
                                : rdMaturity(typed, years, months)))
                        .roundToDouble(),
                    currency,
                  ),
                  note: l.planMaturityNote,
                )
              else if (kind == PlanKind.sip)
                _Figure(label: l.planKindSip, value: '', note: l.planSipNote),
              if (kind.hasMaturity) ...[
                const SizedBox(height: 12),
                PfCard(
                  child: PfField(
                    label: l.planMaturityOverride,
                    child: TextField(
                      controller: bank,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [
                        AmountInputFormatter(decimals: false),
                      ],
                      onChanged: (_) => setState(() {}),
                      style: pfText(16, weight: w800, color: c.ink),
                      decoration: InputDecoration(
                        hintText: Currency.of(currency).symbol,
                        hintStyle: pfText(15, weight: w700, color: c.mute),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              PfButton(
                label: l.save,
                icon: LucideIcons.check,
                onPressed: _save,
              ),
              if (editing) ...[
                const SizedBox(height: 10),
                PfButton(
                  label: l.planDelete,
                  icon: LucideIcons.trash2,
                  style: PfButtonStyle.outlineDanger,
                  height: 50,
                  onPressed: () async {
                    await store.deletePlan(widget.existing!.id);
                    if (!context.mounted) return;
                    showPfToast(context, l.planDeleted);
                    Navigator.pop(context);
                  },
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// A worked-out figure with a line explaining it.
class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, required this.note});

  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: pfText(12.5, weight: w800, color: c.sub),
          ),
          if (value.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              value,
              style: pfText(22, weight: w900, color: c.pri),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            note,
            style: pfText(12.5, weight: w700, color: c.sub),
          ),
        ],
      ),
    );
  }
}
