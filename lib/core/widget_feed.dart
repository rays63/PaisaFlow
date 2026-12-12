/// What the Android home-screen widget shows.
///
/// The widget reads nothing and talks to nothing: the app writes these
/// few strings into widget storage, already worded and already in the
/// right currency, and the widget just draws them.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../data/app_store.dart';
import '../data/models.dart';
import 'format.dart';

const _widget = 'PaisaFlowWidget';

/// Which part of the widget was tapped, waiting for the shell to act.
final pendingWidgetAction = ValueNotifier<String?>(null);

/// True where there is a widget at all. iOS needs an app-extension target
/// that this project doesn't have yet, so nothing is written there.
bool get widgetSupported => !kIsWeb && Platform.isAndroid;

/// Pushes the current figures out to the widget. Safe to call often and
/// safe to call when there is no widget on any home screen.
Future<void> feedHomeWidget(
  AppStore store, {
  required String todayLabel,
  required String safeLabel,
  required String addLabel,
  required String shortLabel,
  DateTime? now,
}) async {
  if (!widgetSupported || !store.isLoaded) return;
  final today = now ?? DateTime.now();
  final cur = store.defaultCurrency;
  var spentToday = 0.0;
  for (final entry in store.transactions) {
    if (!entry.countsAsFlow || entry.type != TransactionType.cashOut) {
      continue;
    }
    if (!sameDay(entry.occurredAt, today)) continue;
    if (store.bookById(entry.bookId)?.currency != cur) continue;
    spentToday += entry.amount;
  }
  final allowance = store.allowance(now: today);
  try {
    await Future.wait([
      HomeWidget.saveWidgetData('widget_today_label', todayLabel),
      HomeWidget.saveWidgetData('widget_today', money(spentToday, cur)),
      HomeWidget.saveWidgetData('widget_safe_label', safeLabel),
      HomeWidget.saveWidgetData(
        'widget_safe',
        allowance.isEmpty
            ? '—'
            : (allowance.short
                  ? shortLabel
                  : '${money(allowance.perDay, cur)} / '
                        '${allowance.daysLeft}d'),
      ),
      HomeWidget.saveWidgetData('widget_add_label', addLabel),
    ]);
    await HomeWidget.updateWidget(name: _widget, androidName: _widget);
  } catch (error) {
    // No widget on any home screen, or a launcher that won't have one.
    debugPrint('Home widget not updated: $error');
  }
}

/// Starts listening for the widget being tapped, and picks up a tap that
/// launched the app before this ran.
Future<void> watchHomeWidget() async {
  if (!widgetSupported) return;
  try {
    HomeWidget.widgetClicked.listen(
      (uri) => pendingWidgetAction.value = uri?.host,
    );
    final launched = await HomeWidget.initiallyLaunchedFromHomeWidget();
    if (launched != null) pendingWidgetAction.value = launched.host;
  } catch (error) {
    debugPrint('Home widget taps unavailable: $error');
  }
}
