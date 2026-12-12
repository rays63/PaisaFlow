import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/amount_input.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/lending.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/date_picker.dart';
import '../../widgets/pf.dart';
import '../split/split_widgets.dart';

/// Lend money to someone, or write down that you borrowed some.
class LoanFormScreen extends StatefulWidget {
  const LoanFormScreen({super.key, this.loan});

  /// Null for a new loan.
  final Loan? loan;

  @override
  State<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends State<LoanFormScreen> {
  late final amountField = TextEditingController(
    text: widget.loan == null ? '' : plainAmount(widget.loan!.amount),
  );
  late final noteField = TextEditingController(text: widget.loan?.note ?? '');
  late LoanDirection direction =
      widget.loan?.direction ?? LoanDirection.lent;
  late String? friendId = widget.loan?.friendId;
  late DateTime when = widget.loan?.at ?? DateTime.now();
  late DateTime? dueOn = widget.loan?.dueOn;
  String? error;
  bool saving = false;

  bool get isNew => widget.loan == null;
  bool get lent => direction == LoanDirection.lent;

  double get amount =>
      double.tryParse(amountField.text.replaceAll(',', '').trim()) ?? 0;

  @override
  void dispose() {
    amountField.dispose();
    noteField.dispose();
    super.dispose();
  }

  Future<void> _pickWhen() async {
    final picked = await pickDate(
      context,
      initial: when,
      first: DateTime(2000),
      last: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => when = picked);
  }

  Future<void> _pickDue() async {
    final picked = await pickDate(
      context,
      initial: dueOn ?? when.add(const Duration(days: 30)),
      first: when,
      last: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => dueOn = picked);
  }

  Future<void> _save() async {
    final l = context.l10n;
    final store = AppScope.read(context);
    final problem = friendId == null
        ? l.lendingWhoRequired
        : amount <= 0
        ? l.lendingAmountRequired
        : null;
    if (problem != null) {
      setState(() => error = problem);
      return;
    }
    if (saving) return;

    // Only a new loan moves money; editing one corrects the record.
    RecordChoice? record;
    if (isNew) {
      record = await showRecordBookSheet(
        context,
        title: lent ? l.lendingRecordWhere : l.lendingRecordWhereIn,
        message: lent
            ? l.lendingRecordLentMessage(money(amount, store.defaultCurrency))
            : l.lendingRecordBorrowedMessage(
                money(amount, store.defaultCurrency),
              ),
        currency: store.defaultCurrency,
        cashIn: !lent,
      );
      if (record == null || !mounted) return;
    }
    setState(() => saving = true);
    await store.saveLoan(
      id: widget.loan?.id,
      friendId: friendId!,
      direction: direction,
      amount: amount,
      at: when,
      dueOn: dueOn,
      clearDueOn: dueOn == null,
      note: noteField.text,
      recordInBookId: record?.bookId,
    );
    if (!mounted) return;
    showPfToast(context, context.l10n.lendingSavedToast);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final l = context.l10n;
    final c = context.pf;
    final currency = widget.loan?.currency ?? store.defaultCurrency;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            PfHeader(title: isNew ? l.lendingNew : l.lendingEdit, close: true),
            const SizedBox(height: 16),
            PfSegment<LoanDirection>(
              value: direction,
              height: 46,
              fontSize: 15,
              onChanged: (value) => setState(() => direction = value),
              items: [
                (LoanDirection.lent, l.lendingLent, LucideIcons.arrowUpRight),
                (
                  LoanDirection.borrowed,
                  l.lendingBorrowed,
                  LucideIcons.arrowDownLeft,
                ),
              ],
            ),
            const SizedBox(height: 16),
            PfCard(
              child: PfField(
                label: l.lendingAmount,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      Currency.of(currency).symbol,
                      style: pfText(20, weight: w900, color: c.sub),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: amountField,
                        autofocus: isNew,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [const AmountInputFormatter()],
                        onChanged: (_) => setState(() => error = null),
                        style: pfText(30, weight: w900, color: c.ink),
                        decoration: InputDecoration(
                          hintText: '0',
                          hintStyle: pfText(30, weight: w900, color: c.mute),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            PfSectionLabel(l.lendingWho),
            const SizedBox(height: 10),
            PeoplePicker(
              ids: [for (final friend in store.friends) friend.id],
              isSelected: (id) => id == friendId,
              onTap: (id) => setState(() {
                friendId = id;
                error = null;
              }),
              onAdd: () async {
                final id = await addFriendDialog(context);
                if (id != null && mounted) {
                  setState(() {
                    friendId = id;
                    error = null;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            PfCard(
              child: Column(
                children: [
                  PfPickerRow(
                    icon: LucideIcons.calendar,
                    label: l.lendingWhen,
                    value: dateText('d MMM y', when),
                    onTap: _pickWhen,
                  ),
                  const PfDivider(),
                  PfPickerRow(
                    icon: LucideIcons.calendarClock,
                    label: l.lendingDue,
                    value: dueOn == null
                        ? l.lendingNoDue
                        : dateText('d MMM y', dueOn!),
                    onTap: _pickDue,
                  ),
                  if (dueOn != null) ...[
                    const PfDivider(),
                    PfPickerRow(
                      icon: LucideIcons.calendarX,
                      label: l.lendingClearDue,
                      value: '',
                      chevron: false,
                      onTap: () => setState(() => dueOn = null),
                    ),
                  ],
                  const PfDivider(),
                  PfField(
                    label: l.lendingNote,
                    optional: true,
                    child: TextField(
                      controller: noteField,
                      textCapitalization: TextCapitalization.sentences,
                      style: pfText(17, color: c.ink),
                      decoration: InputDecoration(
                        hintText: l.lendingNoteHint,
                        hintStyle: pfText(17, color: c.mute),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 16),
              PfErrorBanner(error!),
            ],
            const SizedBox(height: 16),
            PfButton(label: l.lendingSave, onPressed: saving ? null : _save),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
