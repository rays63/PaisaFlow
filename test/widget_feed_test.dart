import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/core/widget_feed.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'hissabkitab_data_v1';

/// Plain English words, so a test reads what a widget would show.
final _words = WidgetWords(
  allBooks: 'All accounts',
  netWorth: 'Net worth · NPR',
  balance: 'Balance',
  spentToday: 'Spent today',
  safeToSpend: 'Safe to spend',
  safeShort: 'Nothing spare',
  cashIn: 'Cash in',
  cashOut: 'Cash out',
  transfer: 'Transfer',
  scan: 'Scan',
  split: 'Split',
  owedToYou: "You're owed",
  youOwe: 'You owe',
  monthTitle: 'October',
  goal: 'Goal',
  goalEmptyTitle: 'No goals yet',
  goalEmptyBody: 'Set a savings target.',
  budgetsTitle: 'Budgets · October',
  recent: 'Recent',
  addEntry: 'Add an entry',
  emptyTitle: 'No entries yet',
  emptyBody: 'Tap + to add your first.',
  savedShare: (percent) => 'Saved $percent%',
  budgetsCount: (shown, total) => '$shown of $total',
  leftAmount: (amount) => '$amount left',
  overAmount: (amount) => '$amount over',
  ofTarget: (amount) => 'of $amount',
  dayLabel: (_) => 'Today',
  pickAccount: 'Show',
  pickGoal: 'Which goal',
  hideAmounts: 'Hide amounts',
  hideAmountsBody: 'Show •••• until you tap the eye',
  privacyNote: 'Nothing leaves your device.',
  themeNote: 'Follows your phone.',
  addWidget: 'Add widget',
);

Map<String, Object?> _entry(
  String id,
  String book,
  double amount, {
  String type = 'cashOut',
  String category = 'Food',
  String day = '2026-10-20',
  String? transferId,
}) => {
  'id': id,
  'bookId': book,
  'title': id,
  'amount': amount,
  'type': type,
  'occurredAt': '${day}T09:00:00.000',
  'createdAt': '${day}T09:00:00.000',
  'updatedAt': '${day}T09:00:00.000',
  'category': category,
  'paymentMode': 'Cash',
  'notes': '',
  'transferId': ?transferId,
};

Map<String, Object?> _book(String id, String name) => {
  'id': id,
  'name': name,
  'createdAt': '2026-01-01T00:00:00.000',
  'updatedAt': '2026-01-01T00:00:00.000',
  'currency': 'NPR',
  'type': 'bank',
};

Future<AppStore> _store(Map<String, Object?> data) async {
  SharedPreferences.setMockInitialValues({_key: jsonEncode(data)});
  final store = AppStore();
  await store.load();
  return store;
}

void main() {
  final when = DateTime(2026, 10, 23, 9);

  group('what the widgets are told', () {
    test(
      'the old widget keeps its own keys, so one already placed lives on',
      () async {
        final store = await _store({
          'onboarded': true,
          'defaultCurrency': 'NPR',
          'books': [_book('nic', 'NIC Asia')],
          'transactions': [_entry('coffee', 'nic', 520, day: '2026-10-23')],
        });
        final data = buildWidgetData(store, _words, now: when);

        expect(data['widget_today_label'], 'Spent today');
        expect(data['widget_today'], contains('520'));
        expect(data['widget_add_label'], 'Cash out');
      },
    );

    test('balance carries the total and every account on its own', () async {
      final store = await _store({
        'onboarded': true,
        'defaultCurrency': 'NPR',
        'books': [_book('nic', 'NIC Asia'), _book('esewa', 'eSewa')],
        'transactions': [
          _entry('pay', 'nic', 92500, type: 'cashIn', category: 'Salary'),
          _entry('load', 'esewa', 2180),
        ],
      });
      final data = buildWidgetData(store, _words, now: when);

      expect(data['balance_all_title'], 'All accounts');
      expect(data['balance_all_sub'], 'Net worth · NPR');
      expect(data['balance_ids']!.split(','), containsAll(['nic', 'esewa']));
      expect(data['balance_nic_title'], 'NIC Asia');
      expect(data['balance_nic_amount'], contains('92,500'));
      expect(data['balance_esewa_sub'], 'Balance · NPR');
    });

    test(
      'the month bar is the share of what came in that went back out',
      () async {
        final store = await _store({
          'onboarded': true,
          'defaultCurrency': 'NPR',
          'books': [_book('nic', 'NIC Asia')],
          'transactions': [
            _entry('pay', 'nic', 1000, type: 'cashIn', category: 'Salary'),
            _entry('rent', 'nic', 800),
          ],
        });
        final data = buildWidgetData(store, _words, now: when);

        expect(data['month_title'], 'October');
        expect(data['month_pct'], '80');
        expect(data['month_saved'], 'Saved 20%');
      },
    );

    test('a month that kept nothing gets no badge at all', () async {
      final store = await _store({
        'onboarded': true,
        'defaultCurrency': 'NPR',
        'books': [_book('nic', 'NIC Asia')],
        'transactions': [
          _entry('pay', 'nic', 1000, type: 'cashIn', category: 'Salary'),
          _entry('rent', 'nic', 1400),
        ],
      });
      final data = buildWidgetData(store, _words, now: when);

      expect(data['month_saved'], '');
      expect(
        data['month_pct'],
        '100',
        reason: 'the bar fills, it never overflows',
      );
    });

    test('budgets are ordered by how close they are to the limit', () async {
      final store = await _store({
        'onboarded': true,
        'defaultCurrency': 'NPR',
        'books': [_book('nic', 'NIC Asia')],
        'budgets': [
          {
            'id': 'b1',
            'scope': 'currency:NPR',
            'category': 'Food',
            'amount': 1000,
          },
          {
            'id': 'b2',
            'scope': 'currency:NPR',
            'category': 'Travel',
            'amount': 1000,
          },
        ],
        'transactions': [
          _entry('lunch', 'nic', 300, category: 'Food'),
          _entry('bus', 'nic', 1200, category: 'Travel'),
        ],
      });
      final data = buildWidgetData(store, _words, now: when);

      expect(data['budgets_n'], '2');
      expect(data['budgets_count'], '2 of 2');
      expect(
        data['budget_0_name'],
        'Travel',
        reason: 'the one that is over comes first',
      );
      expect(data['budget_0_tone'], 'out');
      expect(data['budget_0_note'], contains('over'));
      expect(data['budget_1_name'], 'Food');
      expect(data['budget_1_tone'], 'in');
      expect(data['budget_1_pct'], '30');
    });

    test(
      'a budget four fifths spent turns amber before it is missed',
      () async {
        final store = await _store({
          'onboarded': true,
          'defaultCurrency': 'NPR',
          'books': [_book('nic', 'NIC Asia')],
          'budgets': [
            {
              'id': 'b1',
              'scope': 'currency:NPR',
              'category': 'Food',
              'amount': 1000,
            },
          ],
          'transactions': [_entry('lunch', 'nic', 850, category: 'Food')],
        });
        final data = buildWidgetData(store, _words, now: when);

        expect(data['budget_0_tone'], 'warn');
        expect(data['budget_0_note'], contains('left'));
      },
    );

    test('a transfer takes one row in Recent, not two', () async {
      final store = await _store({
        'onboarded': true,
        'defaultCurrency': 'NPR',
        'books': [_book('nic', 'NIC Asia'), _book('esewa', 'eSewa')],
        'transactions': [
          _entry('out', 'nic', 8473, category: 'Transfer', transferId: 't1'),
          _entry(
            'in',
            'esewa',
            8473,
            type: 'cashIn',
            category: 'Transfer',
            transferId: 't1',
          ),
        ],
      });
      final data = buildWidgetData(store, _words, now: when);

      expect(data['recent_n'], '1');
      expect(data['recent_0_tone'], 'move');
      expect(data['recent_0_sub'], 'Transfer · Today');
    });

    test(
      'Recent names the tone of each row so a colour is never the only clue',
      () async {
        final store = await _store({
          'onboarded': true,
          'defaultCurrency': 'NPR',
          'books': [_book('nic', 'NIC Asia')],
          'transactions': [
            _entry(
              'pay',
              'nic',
              92500,
              type: 'cashIn',
              category: 'Salary',
              day: '2026-10-22',
            ),
            _entry('coffee', 'nic', 520, day: '2026-10-21'),
          ],
        });
        final data = buildWidgetData(store, _words, now: when);

        expect(data['recent_n'], '2');
        expect(data['recent_0_tone'], 'in');
        expect(data['recent_0_amount'], startsWith('+'));
        expect(data['recent_1_tone'], 'out');
        expect(data['recent_1_amount'], startsWith('−'));
      },
    );

    test('an empty ledger says so rather than drawing blank rows', () async {
      final store = await _store({
        'onboarded': true,
        'defaultCurrency': 'NPR',
        'books': [_book('nic', 'NIC Asia')],
        'transactions': <Object?>[],
      });
      final data = buildWidgetData(store, _words, now: when);

      expect(data['recent_n'], '0');
      expect(data['recent_empty_title'], 'No entries yet');
      expect(data['recent_0_title'], '');
      expect(data['budgets_n'], '0');
      expect(data['goal_ids'], '');
    });

    test(
      'the setup screen gets its words too, so it needs no engine',
      () async {
        final store = await _store({
          'onboarded': true,
          'defaultCurrency': 'NPR',
          'books': [_book('nic', 'NIC Asia')],
          'transactions': <Object?>[],
        });
        final data = buildWidgetData(store, _words, now: when);

        expect(data['widget_pick_account'], 'Show');
        expect(data['widget_add'], 'Add widget');
        expect(data['widget_privacy_note'], 'Nothing leaves your device.');
      },
    );
  });
}
