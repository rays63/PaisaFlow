/// What the Android home-screen widgets show.
///
/// The widgets read nothing and talk to nothing: the app writes these
/// strings into widget storage, already worded, already in the right
/// currency and already in the calendar the user reads, and the widgets
/// just draw them. Nothing here touches the network, and nothing here
/// decides what a given widget shows — a widget that was set up to follow
/// one account or one goal picks its own values out of what is written.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../data/app_store.dart';
import '../data/models.dart';
import 'format.dart';

/// Every provider the app updates. Named here so one call refreshes the
/// lot; a provider with no widget on any home screen simply does nothing.
const _providers = [
  'PaisaFlowWidget',
  'BalanceWidget',
  'SplitWidget',
  'QuickAddWidget',
  'MonthWidget',
  'GoalWidget',
  'BudgetsWidget',
  'RecentWidget',
];

/// How many rows the Recent widget can hold, and how many budgets the
/// Budgets widget shows. Both are fixed layouts, so the figure lives here.
const _recentRows = 4;
const _budgetRows = 3;

/// Which part of which widget was tapped, waiting for the shell to act.
///
/// Holds the whole route, e.g. `budgets` or `book/nic`, because a tap on
/// an account's widget has to say which account.
final pendingWidgetAction = ValueNotifier<String?>(null);

/// `paisaflow://book/nic` → `book/nic`.
String? _route(Uri? uri) {
  if (uri == null) return null;
  final path = uri.path.replaceFirst(RegExp('^/'), '');
  return path.isEmpty ? uri.host : '${uri.host}/$path';
}

/// True where there is a widget at all. iOS needs an app-extension target
/// that this project doesn't have yet, so nothing is written there.
bool get widgetSupported => !kIsWeb && Platform.isAndroid;

/// The words the widgets show, handed in from the app so they follow the
/// chosen language and the chosen calendar.
class WidgetWords {
  const WidgetWords({
    required this.allBooks,
    required this.netWorth,
    required this.balance,
    required this.spentToday,
    required this.safeToSpend,
    required this.safeShort,
    required this.cashIn,
    required this.cashOut,
    required this.transfer,
    required this.scan,
    required this.split,
    required this.owedToYou,
    required this.youOwe,
    required this.monthTitle,
    required this.goal,
    required this.goalEmptyTitle,
    required this.goalEmptyBody,
    required this.budgetsTitle,
    required this.recent,
    required this.addEntry,
    required this.emptyTitle,
    required this.emptyBody,
    required this.savedShare,
    required this.budgetsCount,
    required this.leftAmount,
    required this.overAmount,
    required this.ofTarget,
    required this.dayLabel,
    required this.pickAccount,
    required this.pickGoal,
    required this.hideAmounts,
    required this.hideAmountsBody,
    required this.privacyNote,
    required this.themeNote,
    required this.addWidget,
  });

  final String allBooks;

  /// Already carrying the currency, e.g. `Net worth · NPR`.
  final String netWorth;
  final String balance;
  final String spentToday;
  final String safeToSpend;
  final String safeShort;
  final String cashIn;
  final String cashOut;
  final String transfer;
  final String scan;
  final String split;
  final String owedToYou;
  final String youOwe;

  /// The running month as the user reads it — Mangsir, or October.
  final String monthTitle;
  final String goal;
  final String goalEmptyTitle;
  final String goalEmptyBody;

  /// Already carrying the month, e.g. `Budgets · October`.
  final String budgetsTitle;
  final String recent;
  final String addEntry;
  final String emptyTitle;
  final String emptyBody;

  /// `Saved 18%`.
  final String Function(int percent) savedShare;

  /// `3 of 6`.
  final String Function(int shown, int total) budgetsCount;

  /// `Rs 3,100 left` / `Rs 640 over` / `of Rs 3,00,000`.
  final String Function(String amount) leftAmount;
  final String Function(String amount) overAmount;
  final String Function(String amount) ofTarget;

  /// `Today`, `Yesterday`, or the weekday — in the running language and
  /// the running calendar.
  final String Function(DateTime when) dayLabel;

  /// The setup screen the launcher shows before a widget is placed. It is
  /// plain Android, so it reads its words from here like the widgets do.
  final String pickAccount;
  final String pickGoal;
  final String hideAmounts;
  final String hideAmountsBody;
  final String privacyNote;
  final String themeNote;
  final String addWidget;
}

/// Pushes the current figures out to every widget. Safe to call often and
/// safe to call when there is no widget on any home screen.
Future<void> feedHomeWidget(
  AppStore store,
  WidgetWords words, {
  DateTime? now,
}) async {
  if (!widgetSupported || !store.isLoaded) return;
  final today = now ?? DateTime.now();
  final data = buildWidgetData(store, words, now: today);
  try {
    await Future.wait([
      for (final entry in data.entries)
        HomeWidget.saveWidgetData(entry.key, entry.value),
    ]);
    await Future.wait([
      for (final name in _providers)
        HomeWidget.updateWidget(name: name, androidName: name),
    ]);
  } catch (error) {
    // No widget on any home screen, or a launcher that won't have one.
    debugPrint('Home widgets not updated: $error');
  }
}

/// Everything the widgets draw, worked out in one pass.
///
/// Split out from [feedHomeWidget] so it can be read back in a test without
/// a platform channel on the other end.
Map<String, String> buildWidgetData(
  AppStore store,
  WidgetWords words, {
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final cur = store.defaultCurrency;
  final out = <String, String>{};

  _feedTodayAndSafe(store, words, today, cur, out);
  _feedBalance(store, words, cur, out);
  _feedSplit(store, words, cur, out);
  _feedQuickAdd(words, out);
  _feedMonth(store, words, today, cur, out);
  _feedGoals(store, words, cur, out);
  _feedBudgets(store, words, today, cur, out);
  _feedRecent(store, words, out);
  _feedSetupScreen(words, out);
  return out;
}

/// The original 2×2 widget's three strings, still written so a widget
/// already sitting on someone's home screen keeps working untouched.
void _feedTodayAndSafe(
  AppStore store,
  WidgetWords words,
  DateTime today,
  String cur,
  Map<String, String> out,
) {
  var spentToday = 0.0;
  for (final entry in store.transactions) {
    if (!entry.countsAsFlow || entry.type != TransactionType.cashOut) continue;
    if (!sameDay(entry.occurredAt, today)) continue;
    if (store.bookById(entry.bookId)?.currency != cur) continue;
    spentToday += entry.amount;
  }
  final allowance = store.allowance(now: today);
  out['widget_today_label'] = words.spentToday;
  out['widget_today'] = money(spentToday, cur);
  out['widget_safe_label'] = words.safeToSpend;
  out['widget_safe'] = allowance.isEmpty
      ? '—'
      : (allowance.short
            ? words.safeShort
            : '${money(allowance.perDay, cur)} / ${allowance.daysLeft}d');
  out['widget_add_label'] = words.cashOut;
}

/// Net worth, and every account on its own, so a widget set up to follow
/// one account can find it without the app being asked again.
void _feedBalance(
  AppStore store,
  WidgetWords words,
  String cur,
  Map<String, String> out,
) {
  out['balance_all_title'] = words.allBooks;
  out['balance_all_amount'] = balanceMoney(store.totalsFor(cur).net, cur);
  out['balance_all_sub'] = words.netWorth;

  final ids = <String>[];
  for (final book in store.booksByRecent) {
    ids.add(book.id);
    out['balance_${book.id}_title'] = book.name;
    out['balance_${book.id}_amount'] = balanceMoney(
      store.balanceFor(book.id),
      book.currency,
    );
    out['balance_${book.id}_sub'] = '${words.balance} · ${book.currency}';
  }
  out['balance_ids'] = ids.join(',');
}

void _feedSplit(
  AppStore store,
  WidgetWords words,
  String cur,
  Map<String, String> out,
) {
  out['split_title'] = words.split;
  out['split_owed_label'] = words.owedToYou;
  out['split_owed'] = money(store.owedToYou, cur);
  out['split_owe_label'] = words.youOwe;
  out['split_owe'] = money(store.youOwe, cur);
}

void _feedQuickAdd(WidgetWords words, Map<String, String> out) {
  out['quick_in'] = words.cashIn;
  out['quick_out'] = words.cashOut;
  out['quick_move'] = words.transfer;
  out['quick_scan'] = words.scan;
}

/// What came in, what went out, how much of it was spent, and what was
/// kept — the running month only, in the home currency only.
void _feedMonth(
  AppStore store,
  WidgetWords words,
  DateTime today,
  String cur,
  Map<String, String> out,
) {
  final (start, end) = store.periodOf(Cal.month(today));
  final ids = store.homeCurrencyBooks;
  var inflow = 0.0, outflow = 0.0;
  for (final entry in store.transactions) {
    if (!ids.contains(entry.bookId) || !entry.countsAsFlow) continue;
    if (entry.occurredAt.isBefore(start) || !entry.occurredAt.isBefore(end)) {
      continue;
    }
    if (entry.type == TransactionType.cashIn) {
      inflow += entry.amount;
    } else if (entry.type == TransactionType.cashOut) {
      outflow += entry.amount;
    }
  }
  out['month_title'] = words.monthTitle;
  out['month_in_label'] = words.cashIn;
  out['month_in'] = signedMoney(inflow, cur);
  out['month_out_label'] = words.cashOut;
  out['month_out'] = signedMoney(-outflow, cur);
  // The bar is the share of what came in that went back out, so a month
  // that spent more than it earned simply fills it.
  out['month_pct'] = inflow <= 0
      ? (outflow > 0 ? '100' : '0')
      : ((outflow / inflow) * 100).clamp(0, 100).round().toString();
  // Nothing kept is not a figure worth a badge, so the chip stays away.
  final kept = inflow - outflow;
  out['month_saved'] = inflow > 0 && kept > 0
      ? words.savedShare(((kept / inflow) * 100).round())
      : '';
}

/// Every goal, so a widget set up to follow one can find it.
void _feedGoals(
  AppStore store,
  WidgetWords words,
  String cur,
  Map<String, String> out,
) {
  out['goal_title'] = words.goal;
  out['goal_empty_title'] = words.goalEmptyTitle;
  out['goal_empty_body'] = words.goalEmptyBody;
  final ids = <String>[];
  for (final goal in store.goals) {
    ids.add(goal.id);
    out['goal_${goal.id}_name'] = goal.name;
    out['goal_${goal.id}_sub'] =
        '${money(goal.savedAmount, cur)} ${words.ofTarget(money(goal.targetAmount, cur))}';
    out['goal_${goal.id}_pct'] = (goal.progress * 100).round().toString();
  }
  out['goal_ids'] = ids.join(',');
}

/// The budgets closest to their limit, which are the ones worth a glance.
void _feedBudgets(
  AppStore store,
  WidgetWords words,
  DateTime today,
  String cur,
  Map<String, String> out,
) {
  final month = Cal.month(today);
  final scope = 'currency:$cur';
  final all = store.budgetsFor(scope).where((b) => b.amount > 0).toList();
  final rows = all.map((b) {
    final spent = store.budgetSpent(scope, b.category, month);
    return (budget: b, spent: spent, share: spent / b.amount);
  }).toList()..sort((a, b) => b.share.compareTo(a.share));

  out['budgets_title'] = words.budgetsTitle;
  final shown = rows.length < _budgetRows ? rows.length : _budgetRows;
  out['budgets_count'] = words.budgetsCount(shown, all.length);
  out['budgets_n'] = shown.toString();
  out['budgets_empty_title'] = words.emptyTitle;
  for (var i = 0; i < _budgetRows; i++) {
    if (i >= shown) {
      out['budget_${i}_name'] = '';
      out['budget_${i}_note'] = '';
      out['budget_${i}_pct'] = '0';
      out['budget_${i}_tone'] = 'in';
      continue;
    }
    final row = rows[i];
    final left = row.budget.amount - row.spent;
    out['budget_${i}_name'] = row.budget.category ?? words.allBooks;
    out['budget_${i}_note'] = left >= 0
        ? words.leftAmount(money(left, cur))
        : words.overAmount(money(-left, cur));
    out['budget_${i}_pct'] = (row.share * 100).clamp(0, 100).round().toString();
    // Amber from four fifths of the way through: the point at which a
    // budget is worth looking at but has not yet been missed.
    out['budget_${i}_tone'] = left < 0
        ? 'out'
        : (row.share >= .8 ? 'warn' : 'in');
  }
}

/// The last few entries, newest first, across every account.
///
/// A transfer is two entries in the ledger, one leaving and one arriving.
/// Only the leaving leg is shown, so moving money between your own
/// accounts takes one row here and not two.
void _feedRecent(AppStore store, WidgetWords words, Map<String, String> out) {
  final seenTransfers = <String>{};
  final entries = <LedgerTransaction>[];
  for (final entry in [
    ...store.transactions,
  ]..sort((a, b) => b.occurredAt.compareTo(a.occurredAt))) {
    final leg = entry.transferId;
    if (leg != null && !entry.transferFee && !seenTransfers.add(leg)) continue;
    entries.add(entry);
    if (entries.length == _recentRows) break;
  }

  out['recent_title'] = words.recent;
  out['recent_sub'] = words.allBooks;
  out['recent_add'] = words.addEntry;
  out['recent_empty_title'] = words.emptyTitle;
  out['recent_empty_body'] = words.emptyBody;
  out['recent_n'] = entries.length.toString();
  for (var i = 0; i < _recentRows; i++) {
    if (i >= entries.length) {
      out['recent_${i}_title'] = '';
      out['recent_${i}_sub'] = '';
      out['recent_${i}_amount'] = '';
      out['recent_${i}_tone'] = 'flat';
      continue;
    }
    final entry = entries[i];
    final book = store.bookById(entry.bookId);
    final cur = book?.currency ?? store.defaultCurrency;
    final moved = entry.isTransferLeg && !entry.transferFee;
    out['recent_${i}_title'] = entry.title.trim().isEmpty
        ? entry.category
        : entry.title.trim();
    out['recent_${i}_sub'] = [
      moved ? words.transfer : book?.name ?? '',
      words.dayLabel(entry.occurredAt),
    ].where((s) => s.isNotEmpty).join(' · ');
    if (moved) {
      out['recent_${i}_amount'] = money(entry.amount, cur);
      out['recent_${i}_tone'] = 'move';
    } else if (entry.type == TransactionType.cashIn) {
      out['recent_${i}_amount'] = signedMoney(entry.amount, cur);
      out['recent_${i}_tone'] = 'in';
    } else {
      out['recent_${i}_amount'] = signedMoney(-entry.amount, cur);
      out['recent_${i}_tone'] = 'out';
    }
  }
}

/// The words the launcher's setup screen shows.
void _feedSetupScreen(WidgetWords words, Map<String, String> out) {
  out['widget_pick_account'] = words.pickAccount;
  out['widget_pick_goal'] = words.pickGoal;
  out['widget_hide_title'] = words.hideAmounts;
  out['widget_hide_body'] = words.hideAmountsBody;
  out['widget_privacy_note'] = words.privacyNote;
  out['widget_theme_note'] = words.themeNote;
  out['widget_add'] = words.addWidget;
}

/// Starts listening for a widget being tapped, and picks up a tap that
/// launched the app before this ran.
Future<void> watchHomeWidget() async {
  if (!widgetSupported) return;
  try {
    HomeWidget.widgetClicked.listen(
      (uri) => pendingWidgetAction.value = _route(uri),
    );
    final launched = await HomeWidget.initiallyLaunchedFromHomeWidget();
    if (launched != null) pendingWidgetAction.value = _route(launched);
  } catch (error) {
    debugPrint('Home widget taps unavailable: $error');
  }
}
