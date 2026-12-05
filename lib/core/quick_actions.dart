/// Long-press the app icon: the three things people open the app to do.
///
/// Android and iOS both offer up to four shortcuts under the icon. These
/// are the money actions, the same three Home puts across the top, so
/// adding an entry is one press and one tap rather than three.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:quick_actions/quick_actions.dart';

class QuickAct {
  const QuickAct._();

  static const cashOut = 'pf_cash_out';
  static const cashIn = 'pf_cash_in';
  static const scanBill = 'pf_scan_bill';
}

/// Which shortcut the user pressed, waiting for the shell to act on it.
///
/// The platform can hand us the action before the app has drawn a frame,
/// so it is parked here and read once the shell is on screen.
final pendingQuickAction = ValueNotifier<String?>(null);

const _actions = QuickActions();

/// Puts the shortcuts under the icon, worded in the app's language, and
/// starts listening for one being pressed. Safe to call again when the
/// language changes.
Future<void> setUpQuickActions({
  required String cashOut,
  required String cashIn,
  required String scanBill,
}) async {
  if (!_supported) return;
  try {
    _actions.initialize((type) => pendingQuickAction.value = type);
    await _actions.setShortcutItems([
      ShortcutItem(
        type: QuickAct.cashOut,
        localizedTitle: cashOut,
        icon: 'ic_shortcut_cash_out',
      ),
      ShortcutItem(
        type: QuickAct.cashIn,
        localizedTitle: cashIn,
        icon: 'ic_shortcut_cash_in',
      ),
      ShortcutItem(
        type: QuickAct.scanBill,
        localizedTitle: scanBill,
        icon: 'ic_shortcut_scan',
      ),
    ]);
  } catch (error) {
    // A launcher that doesn't do shortcuts is not a problem worth
    // bothering anyone about.
    debugPrint('Quick actions unavailable: $error');
  }
}

/// The real platform, not the target one: under `flutter test` the target
/// platform says Android while there is no Android to talk to.
bool get _supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);
