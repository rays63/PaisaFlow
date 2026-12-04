import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/amount_input.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/lending.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/pf.dart';
import '../split/split_widgets.dart';
import 'loan_form_screen.dart';
import 'lending_widgets.dart';

/// One loan: how much is still out, what has come back, and what you can
/// do about it.
class LoanDetailScreen extends StatelessWidget {
  const LoanDetailScreen({super.key, required this.loanId});

  final String loanId;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final l = context.l10n;
    final c = context.pf;
    final loan = store.loanById(loanId);
    if (loan == null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: pagePadding,
            child: PfHeader(title: l.lendingTitle, close: true),
          ),
        ),
      );
    }
    final name = store.friendById(loan.friendId)?.name ?? '';
    final cur = loan.currency;
    final written = loan.writtenOffAt != null;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            PfHeader(
              title: loan.isLent
                  ? l.lendingLentTo(name)
                  : l.lendingBorrowedFrom(name),
              subtitle: dateText('d MMM y', loan.at),
              close: true,
            ),
            const SizedBox(height: 16),
            PfCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PersonAvatar(
                        name: name,
                        color: personColor(store, loan.friendId),
                        size: 44,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loan.settled
                                  ? (written
                                        ? l.lendingWrittenOff
                                        : l.lendingSettled)
                                  : l.lendingOutstanding,
                              style: pfText(12.5, color: c.sub),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                money(
                                  loan.settled ? loan.amount : loan.outstanding,
                                  cur,
                                ),
                                style: pfText(
                                  30,
                                  weight: w900,
                                  color: loan.settled
                                      ? c.sub
                                      : (loan.isLent ? c.cashIn : c.cashOut),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!loan.settled && loan.repaid > 0) ...[
                    const SizedBox(height: 14),
                    LoanProgress(loan: loan),
                    const SizedBox(height: 8),
                    Text(
                      '${l.lendingRepaidSoFar(money(loan.repaid, cur))} · '
                      '${l.lendingOf(money(loan.amount, cur))}',
                      style: pfText(13, color: c.sub),
                    ),
                  ],
                  if (loan.dueOn != null) ...[
                    const SizedBox(height: 12),
                    LoanDueBadge(loan: loan),
                  ],
                  if (loan.note.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(loan.note, style: pfText(14.5, color: c.ink)),
                  ],
                ],
              ),
            ),
            if (!loan.settled) ...[
              const SizedBox(height: 16),
              PfButton(
                label: l.lendingRecordRepayment,
                icon: LucideIcons.handCoins,
                onPressed: () => _repay(context, store, loan, name),
              ),
            ],
            if (loan.payments.isNotEmpty) ...[
              const SizedBox(height: 20),
              PfSectionLabel(l.lendingRepayments),
              const SizedBox(height: 10),
              PfCard(
                radius: 22,
                child: Column(
                  children: [
                    for (final payment in loan.payments.reversed) ...[
                      if (payment != loan.payments.last) const PfDivider(),
                      _PaymentRow(
                        loanId: loan.id,
                        payment: payment,
                        currency: cur,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: PfButton(
                    label: l.lendingEdit,
                    icon: LucideIcons.pencil,
                    style: PfButtonStyle.soft,
                    height: 52,
                    radius: 18,
                    fontSize: 15,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LoanFormScreen(loan: loan),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PfButton(
                    label: written ? l.lendingWriteOffUndo : l.lendingWriteOff,
                    icon: written
                        ? LucideIcons.rotateCcw
                        : LucideIcons.circleSlash,
                    style: PfButtonStyle.neutral,
                    height: 52,
                    radius: 18,
                    fontSize: 15,
                    onPressed: () async {
                      if (written) {
                        await store.writeOffLoan(loan.id, undo: true);
                        return;
                      }
                      final yes = await _confirm(
                        context,
                        title: l.lendingWriteOff,
                        body: l.lendingWriteOffBody,
                        action: l.lendingWriteOff,
                      );
                      if (yes) await store.writeOffLoan(loan.id);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PfButton(
              label: l.lendingDelete,
              icon: LucideIcons.trash2,
              style: PfButtonStyle.softDanger,
              onPressed: () async {
                final yes = await _confirm(
                  context,
                  title: l.lendingDelete,
                  body: l.lendingDeleteBody,
                  action: l.delete,
                  danger: true,
                );
                if (!yes || !context.mounted) return;
                await store.deleteLoan(loan.id);
                if (!context.mounted) return;
                showPfToast(context, l.lendingDeleted);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String body,
    required String action,
    bool danger = false,
  }) async {
    final c = context.pf;
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: pfText(19, weight: w900)),
        content: Text(
          body,
          style: pfText(14, weight: w600, color: c.sub),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel, style: pfText(14, color: c.sub)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              action,
              style: pfText(14, color: danger ? c.cashOut : c.ink),
            ),
          ),
        ],
      ),
    );
    return yes == true;
  }

  Future<void> _repay(
    BuildContext context,
    AppStore store,
    Loan loan,
    String name,
  ) async {
    final amount = await showRepaymentSheet(context, loan: loan, name: name);
    if (amount == null || !context.mounted) return;
    final l = context.l10n;
    // Money comes back in on a loan you gave, and goes out on one you took.
    final record = await showRecordBookSheet(
      context,
      title: loan.isLent
          ? l.lendingRepaymentFrom(name)
          : l.lendingRepaymentTo(name),
      message: money(amount, loan.currency),
      currency: loan.currency,
      cashIn: loan.isLent,
    );
    if (record == null || !context.mounted) return;
    await store.addLoanPayment(
      loanId: loan.id,
      amount: amount,
      recordInBookId: record.bookId,
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.loanId,
    required this.payment,
    required this.currency,
  });

  final String loanId;
  final LoanPayment payment;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              dateText('d MMM y', payment.at),
              style: pfText(14.5, weight: w700),
            ),
          ),
          Text(
            money(payment.amount, currency),
            style: pfText(15.5, weight: w900, color: c.cashIn),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: l.lendingRepaymentRemove,
            onPressed: () async {
              final store = AppScope.read(context);
              await store.removeLoanPayment(loanId, payment.id);
              if (!context.mounted) return;
              showPfToast(context, l.lendingRepaymentRemoved);
            },
            icon: Icon(LucideIcons.x, size: 18, color: c.mute),
          ),
        ],
      ),
    );
  }
}

/// Asks how much came back. Returns null when dismissed.
Future<double?> showRepaymentSheet(
  BuildContext context, {
  required Loan loan,
  required String name,
}) => showModalBottomSheet<double>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (_) => _RepaymentSheet(loan: loan, name: name),
);

class _RepaymentSheet extends StatefulWidget {
  const _RepaymentSheet({required this.loan, required this.name});

  final Loan loan;
  final String name;

  @override
  State<_RepaymentSheet> createState() => _RepaymentSheetState();
}

class _RepaymentSheetState extends State<_RepaymentSheet> {
  late final field = TextEditingController(
    text: plainAmount(widget.loan.outstanding),
  );

  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  double get amount =>
      double.tryParse(field.text.replaceAll(',', '').trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pf;
    final cur = widget.loan.currency;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.loan.isLent
                    ? l.lendingRepaymentFrom(widget.name)
                    : l.lendingRepaymentTo(widget.name),
                style: pfText(20, weight: w900),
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
                        Currency.of(cur).symbol,
                        style: pfText(20, weight: w900, color: c.sub),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: field,
                          autofocus: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [const AmountInputFormatter()],
                          onChanged: (_) => setState(() {}),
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
              const SizedBox(height: 12),
              PfButton(
                label: l.lendingRepayAll(money(widget.loan.outstanding, cur)),
                style: PfButtonStyle.soft,
                height: 48,
                radius: 16,
                fontSize: 15,
                onPressed: () =>
                    Navigator.pop(context, widget.loan.outstanding),
              ),
              const SizedBox(height: 10),
              PfButton(
                label: l.lendingRecordRepayment,
                onPressed: amount <= 0
                    ? null
                    : () => Navigator.pop(context, amount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
