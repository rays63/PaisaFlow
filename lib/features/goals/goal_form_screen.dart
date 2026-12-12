import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/amount_input.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/date_picker.dart';
import '../../widgets/pf.dart';
import 'goals_screen.dart';

enum _Deadline {
  /// Leave an existing goal's date as it is.
  keep,

  /// However many months the stepper says, counted from today.
  months,

  /// A day chosen off the calendar, for a goal that has a real date.
  pick,
  none;

  String label(AppLocalizations l, int months) => switch (this) {
    _Deadline.keep => l.goalDeadlineKeep,
    _Deadline.months => l.goalDeadlineMonths(months),
    _Deadline.pick => l.goalDeadlinePick,
    _Deadline.none => l.goalNoDeadline,
  };

  DateTime? resolve(
    DateTime now,
    DateTime? current,
    int months,
    DateTime? picked,
  ) => switch (this) {
    _Deadline.keep => current,
    _Deadline.months => monthsFromNow(now, months),
    _Deadline.pick => picked ?? current,
    _Deadline.none => null,
  };
}

/// The same day of the month, [months] months on — clamped to the last
/// day where the month is too short to have it.
DateTime monthsFromNow(DateTime now, int months) =>
    Cal.dayOf(Cal.addMonths(now, months), Cal.dayNumber(now));

/// Create a goal, or edit / delete an existing one.
class GoalFormScreen extends StatefulWidget {
  const GoalFormScreen({super.key, this.goal});

  final SavingsGoal? goal;

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  late final name = TextEditingController(text: widget.goal?.name ?? '');
  late final target = TextEditingController(
    text: widget.goal == null
        ? ''
        : widget.goal!.targetAmount.toStringAsFixed(0),
  );
  late _Deadline deadline = widget.goal == null
      ? _Deadline.months
      : (widget.goal!.deadline == null ? _Deadline.none : _Deadline.keep);

  /// How many months out the stepper is set to.
  int months = 6;

  /// The day picked from the calendar, once one has been.
  DateTime? picked;
  String? error;
  bool saving = false;

  bool get editing => widget.goal != null;

  @override
  void dispose() {
    name.dispose();
    target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    if (name.text.trim().isEmpty) {
      setState(() => error = l.goalNameRequired);
      return;
    }
    final amount = double.tryParse(target.text.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => error = l.goalTargetInvalid);
      return;
    }
    if (saving) return;
    setState(() => saving = true);
    final store = AppScope.read(context);
    final goal = widget.goal;
    await store.saveGoal(
      id: goal?.id,
      name: name.text,
      targetAmount: amount,
      manualSaved: goal?.manualSaved ?? 0,
      deadline: deadline.resolve(
        DateTime.now(),
        goal?.deadline,
        months,
        picked,
      ),
    );
    if (!mounted) return;
    showPfToast(
      context,
      editing ? l.goalUpdated : l.goalCreated(name.text.trim()),
    );
    Navigator.pop(context);
  }

  /// Picks the day the goal is for. Backing out leaves the choice as it
  /// was, rather than selecting an empty "pick a date".
  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final day = await pickDate(
      context,
      initial: picked ?? widget.goal?.deadline ?? monthsFromNow(now, months),
      first: DateTime(now.year, now.month, now.day + 1),
      last: DateTime(now.year + 20),
    );
    if (day == null || !mounted) return;
    setState(() {
      picked = day;
      deadline = _Deadline.pick;
      error = null;
    });
  }

  Future<void> _delete() async {
    final c = context.pf;
    final l = context.l10n;
    final goal = widget.goal!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          l.goalDeleteTitle(goal.name),
          style: pfText(19, weight: w900),
        ),
        content: Text(
          l.goalDeleteBody,
          style: pfText(14, weight: w600, color: c.sub),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel, style: pfText(14, color: c.sub)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete, style: pfText(14, color: c.cashOut)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final store = AppScope.read(context);
    showPfToast(context, l.goalDeleted);
    Navigator.pop(context);
    await store.deleteGoal(goal.id);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    final options = [
      if (editing && widget.goal!.deadline != null) _Deadline.keep,
      _Deadline.pick,
      _Deadline.none,
    ];
    String label(_Deadline value) => switch (value) {
      _Deadline.keep => deadlineLabel(l, widget.goal!.deadline),
      // Once a day is picked the chip becomes that day, so the choice is
      // readable without opening the calendar again.
      _Deadline.pick when picked != null => dateText('d MMM y', picked!),
      _ => value.label(l, months),
    };
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            PfHeader(title: editing ? l.goalEdit : l.goalNew, close: true),
            const SizedBox(height: 18),
            PfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PfField(
                    label: l.goalName,
                    child: TextField(
                      controller: name,
                      autofocus: !editing,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => setState(() => error = null),
                      style: pfText(17, color: c.ink),
                      decoration: InputDecoration(
                        hintText: l.goalNameHint,
                        hintStyle: pfText(17, color: c.mute),
                      ),
                    ),
                  ),
                  const PfDivider(),
                  PfField(
                    label: l.goalTargetAmount,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'Rs',
                          style: pfText(20, weight: w900, color: c.sub),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: target,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              const AmountInputFormatter(decimals: false),
                            ],
                            onChanged: (_) => setState(() => error = null),
                            style: pfText(28, weight: w900, color: c.ink),
                            decoration: InputDecoration(
                              hintText: '0',
                              hintStyle: pfText(
                                28,
                                weight: w900,
                                color: c.mute,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PfSectionLabel(l.goalDeadline, optional: true),
            const SizedBox(height: 8),
            PfCard(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              onTap: () => setState(() => deadline = _Deadline.months),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.goalDeadlineIn,
                          style: pfText(
                            12.5,
                            weight: w700,
                            color: deadline == _Deadline.months
                                ? c.cashIn
                                : c.sub,
                          ),
                        ),
                        Text(
                          dateText(
                            'd MMM y',
                            monthsFromNow(DateTime.now(), months),
                          ),
                          style: pfText(14, weight: w900),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  PfStepper(
                    value: months,
                    max: 120,
                    unit: l.insightsMonthsUnit,
                    lessHint: l.insightsMonthsFewer,
                    moreHint: l.insightsMonthsMore,
                    onChanged: (value) => setState(() {
                      months = value;
                      deadline = _Deadline.months;
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final value in options)
                  PfChoiceChip(
                    label: label(value),
                    selected: deadline == value,
                    onTap: value == _Deadline.pick
                        ? _pickDeadline
                        : () => setState(() => deadline = value),
                  ),
              ],
            ),
            if (error != null) ...[
              const SizedBox(height: 18),
              PfErrorBanner(error!),
            ],
            const SizedBox(height: 18),
            PfButton(
              label: editing ? l.saveChanges : l.goalCreate,
              onPressed: saving ? null : _save,
            ),
            if (editing) ...[
              const SizedBox(height: 12),
              PfButton(
                label: l.goalDelete,
                icon: LucideIcons.trash2,
                style: PfButtonStyle.outlineDanger,
                height: 50,
                radius: 18,
                fontSize: 15,
                onPressed: _delete,
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
