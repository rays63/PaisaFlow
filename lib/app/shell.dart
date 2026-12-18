import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/format.dart';
import '../core/quick_actions.dart';
import '../core/reminder.dart';
import '../core/shared_statements.dart';
import '../core/widget_feed.dart';
import '../data/app_store.dart';
import '../data/models.dart';
import '../features/books/books_screen.dart';
import '../features/home/home_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/split/split_screen.dart';
import '../theme/tokens.dart';
import '../widgets/pf.dart';
import 'nav.dart';
import '../l10n/l10n.dart';

enum ShellTab { home, books, insights, split }

/// Five-slot shell: Home · Books · ＋ · Insights · Split.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final tab = ValueNotifier(ShellTab.home);

  @override
  void initState() {
    super.initState();
    // Re-worded for the current language, and heals a cleared schedule.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l = context.l10n;
      final store = AppScope.read(context);
      Reminder.sync(
        store.reminderMinutes,
        title: l.reminderTitle,
        body: l.reminderBody,
      );
      Reminder.syncRecap(
        store.recapNotice,
        title: l.recapNoticeTitle,
        body: l.recapNoticeBody,
      );
      // A photo added to a form that was then abandoned belongs to
      // nobody. Clearing up at launch is safe: no form is open yet.
      store.sweepPhotos();
      // Worded for the current language, so switching language rewrites
      // what the long-press menu says.
      setUpQuickActions(
        cashOut: l.cashOut,
        cashIn: l.cashIn,
        scanBill: l.quickScanBill,
      );
      _takeQuickAction();
      _feedWidget();
      watchHomeWidget();
      _takeWidgetAction();
      // A statement shared from another app, waiting to be told which
      // account it belongs to.
      watchSharedStatements();
      _takeSharedStatements();
    });
    pendingQuickAction.addListener(_takeQuickAction);
    pendingWidgetAction.addListener(_takeWidgetAction);
    pendingSharedStatements.addListener(_takeSharedStatements);
  }

  /// Held so [dispose] can let go of the listener without reaching
  /// through a context that is already on its way out.
  AppStore? _store;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = AppScope.read(context);
    if (identical(store, _store)) return;
    _store?.removeListener(_feedWidget);
    _store = store..addListener(_feedWidget);
  }

  /// Keeps the home-screen widgets in step with the ledger.
  void _feedWidget() {
    if (!mounted) return;
    final store = AppScope.read(context);
    feedHomeWidget(store, _widgetWords(store));
  }

  /// Every word the widgets show, in the running language and the running
  /// calendar. Worked out here because this is where the app knows both.
  WidgetWords _widgetWords(AppStore store) {
    final l = context.l10n;
    final month = dateText('MMMM', DateTime.now());
    return WidgetWords(
      allBooks: l.insightsAllBooks(store.defaultCurrency),
      netWorth: l.homeNetWorth(store.defaultCurrency),
      balance: l.accountBalance,
      spentToday: l.widgetSpentToday,
      safeToSpend: l.safeTitle,
      safeShort: l.widgetSafeShort,
      cashIn: l.cashIn,
      cashOut: l.cashOut,
      transfer: l.transfer,
      scan: l.quickScanBill,
      split: l.split,
      owedToYou: l.youreOwed,
      youOwe: l.youOwe,
      monthTitle: month,
      goal: l.entryGoal,
      goalEmptyTitle: l.goalEmptyTitle,
      goalEmptyBody: l.goalEmptyBody,
      budgetsTitle: '${l.budgetsTitle} · $month',
      recent: l.homeRecentActivity,
      addEntry: l.feedAddEntry,
      emptyTitle: l.widgetNoEntriesTitle,
      emptyBody: l.widgetNoEntriesBody,
      savedShare: l.widgetSavedShare,
      budgetsCount: l.widgetBudgetsCount,
      leftAmount: l.budgetLeft,
      overAmount: l.budgetOver,
      ofTarget: l.goalOfTarget,
      dayLabel: _dayLabel,
      pickAccount: l.widgetPickAccount,
      pickGoal: l.widgetPickGoal,
      hideAmounts: l.widgetHideAmounts,
      hideAmountsBody: l.widgetHideAmountsBody,
      privacyNote: l.widgetPrivacyNote,
      themeNote: l.widgetThemeNote,
      addWidget: l.widgetAdd,
    );
  }

  /// `Today`, `Yesterday`, or the weekday on its own.
  String _dayLabel(DateTime when) {
    final l = context.l10n;
    final now = DateTime.now();
    final days = daysBetween(when, now);
    if (days == 0) return l.today;
    if (days == 1) return l.yesterday;
    return dateText('EEE', when);
  }

  /// Acts on a widget being tapped. Each route lands where the widget
  /// said it would, so a tap never costs a second one.
  void _takeWidgetAction() {
    final action = pendingWidgetAction.value;
    if (action == null || !mounted) return;
    pendingWidgetAction.value = null;

    // `book/nic` and `goal/g1` name what they open; the rest stand alone.
    final cut = action.indexOf('/');
    final route = cut < 0 ? action : action.substring(0, cut);
    final id = cut < 0 ? null : action.substring(cut + 1);

    switch (route) {
      case 'split':
        tab.value = ShellTab.split;
      case 'insights':
        tab.value = ShellTab.insights;
      default:
        tab.value = ShellTab.home;
    }

    switch (route) {
      case 'cash-in':
        openNewEntry(context, type: TransactionType.cashIn);
      case 'cash-out' || 'add':
        openNewEntry(context, type: TransactionType.cashOut);
      case 'transfer':
        openNewTransfer(context);
      case 'scan':
        openNewEntry(context, type: TransactionType.cashOut, openCamera: true);
      case 'budgets':
        openBudgets(context);
      // There is no screen for one goal yet, so the list is where a goal
      // widget lands — the goal it follows is the one at the top of it.
      case 'goals' || 'goal':
        openGoals(context);
      case 'book'
          when id != null && AppScope.read(context).bookById(id) != null:
        openBook(context, id);
    }
  }

  /// Opens a statement shared from another app, once the shell is up.
  ///
  /// One share at a time: a second one arriving while the first is still
  /// being settled waits its turn rather than pushing a screen on top of
  /// a half-answered question. Only within one run of the app — Android
  /// often builds the activity afresh for a share, and then the earlier
  /// question is gone with it and the newer share simply wins.
  bool _sharing = false;

  Future<void> _takeSharedStatements() async {
    final files = pendingSharedStatements.value;
    if (files == null || files.isEmpty || _sharing || !mounted) return;
    clearSharedStatements();
    _sharing = true;
    tab.value = ShellTab.home;
    try {
      await openSharedStatements(context, files);
    } finally {
      _sharing = false;
      // Anything that arrived while the last share was open.
      if (mounted) _takeSharedStatements();
    }
  }

  /// Acts on a shortcut the launcher handed us, once the shell is up.
  void _takeQuickAction() {
    final action = pendingQuickAction.value;
    if (action == null || !mounted) return;
    pendingQuickAction.value = null;
    tab.value = ShellTab.home;
    switch (action) {
      case QuickAct.cashIn:
        openNewEntry(context, type: TransactionType.cashIn);
      case QuickAct.cashOut:
        openNewEntry(context, type: TransactionType.cashOut);
      case QuickAct.scanBill:
        openNewEntry(context, type: TransactionType.cashOut, openCamera: true);
    }
  }

  @override
  void dispose() {
    pendingQuickAction.removeListener(_takeQuickAction);
    pendingWidgetAction.removeListener(_takeWidgetAction);
    pendingSharedStatements.removeListener(_takeSharedStatements);
    _store?.removeListener(_feedWidget);
    tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShellScope(
      tab: tab,
      child: ValueListenableBuilder(
        valueListenable: tab,
        builder: (context, current, _) => Scaffold(
          body: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: current.index,
              children: const [
                HomeScreen(),
                BooksScreen(),
                InsightsScreen(),
                SplitScreen(),
              ],
            ),
          ),
          bottomNavigationBar: _TabBar(
            current: current,
            onSelect: (value) => tab.value = value,
          ),
          // A FAB rather than a child of the bar: it overhangs the bar's top
          // edge, and only the Scaffold hit-tests that overhang.
          floatingActionButton: _AddButton(
            onPressed: () =>
                openNewEntry(context, type: TransactionType.cashOut),
          ),
          floatingActionButtonLocation: const _RaisedCenter(),
          floatingActionButtonAnimator:
              FloatingActionButtonAnimator.noAnimation,
        ),
      ),
    );
  }
}

/// Lets screens inside the shell switch tabs (e.g. Home's "See all").
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.tab, required super.child});

  final ValueNotifier<ShellTab> tab;

  static void go(BuildContext context, ShellTab value) {
    context.getInheritedWidgetOfExactType<ShellScope>()?.tab.value = value;
  }

  @override
  bool updateShouldNotify(ShellScope oldWidget) => tab != oldWidget.tab;
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.current, required this.onSelect});

  final ShellTab current;
  final ValueChanged<ShellTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final bottom = MediaQuery.paddingOf(context).bottom;
    Widget item(ShellTab value, IconData icon, String label) => Expanded(
      child: _TabItem(
        icon: icon,
        label: label,
        selected: current == value,
        onTap: () => onSelect(value),
      ),
    );
    // Labels stay legible at large text sizes without overflowing the bar.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: _bar(context, c, bottom, item),
    );
  }

  Widget _bar(
    BuildContext context,
    PfColors c,
    double bottom,
    Widget Function(ShellTab, IconData, String) item,
  ) {
    return Container(
      height: 64 + bottom,
      padding: EdgeInsets.fromLTRB(6, 8, 6, bottom),
      decoration: BoxDecoration(
        color: c.tab,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          item(ShellTab.home, LucideIcons.house, context.l10n.tabHome),
          item(ShellTab.books, LucideIcons.walletCards, context.l10n.tabBooks),
          const Spacer(),
          item(
            ShellTab.insights,
            LucideIcons.chartPie,
            context.l10n.tabInsights,
          ),
          item(ShellTab.split, LucideIcons.split, context.l10n.tabSplit),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final color = selected ? c.pri : c.mute;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          // Shrinks a few pixels when large text would overflow the bar.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 23, color: color),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: pfText(11, weight: w900, color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Centers the ＋ button so it rises 14px above the tab bar, as in the design
/// (bar padding 8 minus a 22px negative margin).
class _RaisedCenter extends FloatingActionButtonLocation {
  const _RaisedCenter();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    final size = geometry.floatingActionButtonSize;
    return Offset(
      (geometry.scaffoldSize.width - size.width) / 2,
      geometry.contentBottom - 14,
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    return Semantics(
      button: true,
      label: context.l10n.newEntry,
      excludeSemantics: true,
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: c.btn,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.bg, width: 4),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F7A4A).withValues(alpha: .6),
              blurRadius: 20,
              spreadRadius: -8,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onPressed,
            child: Icon(LucideIcons.plus, size: 26, color: c.onBtn),
          ),
        ),
      ),
    );
  }
}
