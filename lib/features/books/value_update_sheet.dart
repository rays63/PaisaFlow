import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/amount_input.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/date_picker.dart';
import '../../widgets/pf.dart';

/// Asks what an investment is worth now. The app records the difference
/// from its value on that date, so the account's balance matches the
/// statement the figure came from.
Future<void> showValueUpdateSheet(BuildContext context, String bookId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ValueUpdateSheet(bookId: bookId),
  );
}

class _ValueUpdateSheet extends StatefulWidget {
  const _ValueUpdateSheet({required this.bookId});

  final String bookId;

  @override
  State<_ValueUpdateSheet> createState() => _ValueUpdateSheetState();
}

class _ValueUpdateSheetState extends State<_ValueUpdateSheet> {
  final value = TextEditingController();
  late DateTime when = DateTime.now();
  String? error;

  @override
  void dispose() {
    value.dispose();
    super.dispose();
  }

  Future<void> _pickDate(AppStore store) async {
    final picked = await pickDate(
      context,
      initial: when,
      // Last month's statement figure is a fair thing to enter.
      first: DateTime(DateTime.now().year - 5),
      last: DateTime.now(),
    );
    if (picked != null) setState(() => when = picked);
  }

  Future<void> _save(AppStore store) async {
    final l = context.l10n;
    final read = readAmount(value.text, allowZero: true);
    if (read.value == null) {
      setState(
        () => error = switch (read.problem) {
          AmountProblem.tooLarge => l.amountTooLarge(
            money(maxAmount, store.bookById(widget.bookId)?.currency ?? 'NPR'),
          ),
          AmountProblem.empty => l.valueUpdateErrEmpty,
          _ => l.amountInvalid,
        },
      );
      return;
    }
    await store.recordValueUpdate(
      bookId: widget.bookId,
      value: read.value!,
      when: when,
    );
    if (!mounted) return;
    Navigator.pop(context);
    showPfToast(context, l.valueUpdateSaved);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final c = context.pf;
    final l = context.l10n;
    final book = store.bookById(widget.bookId);
    final currency = book?.currency ?? 'NPR';
    final now = store.balanceFor(widget.bookId);
    final typed = readAmount(value.text, allowZero: true).value;
    final change = typed == null ? null : typed - now;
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
          Text(l.valueUpdateTitle, style: pfText(19, weight: w900)),
          const SizedBox(height: 6),
          Text(
            l.valueUpdateBody(book?.name ?? ''),
            style: pfText(13.5, weight: w700, color: c.sub),
          ),
          const SizedBox(height: 14),
          PfCard(
            child: PfField(
              label: l.valueUpdateNowLabel,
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
                      controller: value,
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
            child: PfPickerRow(
              icon: LucideIcons.calendar,
              label: l.entryDateTime,
              value: dateText('d MMM y', when),
              onTap: () => _pickDate(store),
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
                Icon(LucideIcons.chartLine, size: 18, color: c.sub),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    change == null || change == 0
                        ? l.valueUpdateNoChange(money(now, currency))
                        : l.valueUpdateChange(
                            signedMoney(change, currency),
                            money(now, currency),
                          ),
                    style: pfText(12.5, weight: w700, color: c.sub),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PfButton(
            label: l.save,
            icon: LucideIcons.check,
            onPressed: () => _save(store),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
