import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/nav.dart';
import '../../core/app_info.dart';
import '../../core/calendar.dart';
import '../../data/app_store.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../core/reminder.dart';
import '../../widgets/option_sheet.dart';
import '../../widgets/pf.dart';
import '../../widgets/store_sheets.dart';
import '../backup/backup_screen.dart';
import '../import/column_maps_screen.dart';
import '../import/money_manager_screen.dart';
import '../import/recategorise_screen.dart';
import '../budgets/budgets_screen.dart';
import '../lock/app_lock_screen.dart';
import '../onboarding/profile_screen.dart';
import 'categories_screen.dart';
import '../repeating/repeating_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final c = context.pf;
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            PfHeader(title: l.settings),
            const SizedBox(height: 16),
            PfSectionLabel(l.settingsAppearance),
            const SizedBox(height: 8),
            PfSegment<ThemeMode>(
              value: store.themeMode,
              onChanged: store.setThemeMode,
              height: 44,
              radius: 18,
              fontSize: 14,
              items: [
                (
                  ThemeMode.system,
                  l.settingsThemeSystem,
                  LucideIcons.smartphone,
                ),
                (ThemeMode.light, l.settingsThemeLight, LucideIcons.sun),
                (ThemeMode.dark, l.settingsThemeDark, LucideIcons.moon),
              ],
            ),
            const SizedBox(height: 16),
            PfSectionLabel(l.settingsLanguage),
            const SizedBox(height: 8),
            PfSegment<String>(
              value: store.language,
              height: 44,
              radius: 18,
              fontSize: 15,
              onChanged: store.setLanguage,
              items: const [('en', 'English', null), ('ne', 'नेपाली', null)],
            ),
            const SizedBox(height: 16),
            PfCard(
              child: Column(
                children: [
                  _SettingsRow(
                    icon: LucideIcons.userRound,
                    label: l.profileTitle,
                    value: store.profile.name.trim().isEmpty
                        ? l.add
                        : store.profile.name.trim(),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    ),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.tags,
                    label: l.settingsCategories,
                    value: l.settingsItemCount(store.categories.length),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CategoriesScreen(),
                      ),
                    ),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.wallet,
                    label: l.settingsPaymentModes,
                    value: l.settingsItemCount(store.paymentModes.length),
                    onTap: () => pickPaymentMode(context, manageOnly: true),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.hash,
                    label: l.tags,
                    value: l.settingsItemCount(store.allTags.length),
                    onTap: () => openManageTags(context),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.gauge,
                    label: l.budgetsTitle,
                    value: l.settingsItemCount(store.budgets.length),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const BudgetsScreen()),
                    ),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.repeat,
                    label: l.repeatingTitle,
                    value: l.settingsItemCount(store.recurring.length),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RepeatingScreen(),
                      ),
                    ),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.star,
                    label: l.templates,
                    value: l.settingsItemCount(store.templates.length),
                    onTap: () => openTemplates(context),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.coins,
                    label: l.settingsDefaultCurrency,
                    value: store.defaultCurrency,
                    chevron: false,
                    onTap: () async {
                      final picked = await pickCurrency(
                        context,
                        selected: store.defaultCurrency,
                        title: l.settingsDefaultCurrencyTitle,
                      );
                      if (picked != null) {
                        await store.setDefaultCurrency(picked);
                      }
                    },
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.tableProperties,
                    label: l.settingsColumnMaps,
                    value: l.settingsItemCount(store.columnMaps.length),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ColumnMapsScreen(),
                      ),
                    ),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.calendarDays,
                    label: l.settingsCalendar,
                    value: store.calendar == AppCalendar.bikramSambat
                        ? l.settingsCalendarBs
                        : l.settingsCalendarGregorian,
                    chevron: false,
                    onTap: () async {
                      final picked = await showOptionSheet<AppCalendar>(
                        context,
                        title: l.settingsCalendarTitle,
                        message: l.settingsCalendarHint,
                        selected: store.calendar,
                        options: () => [
                          SheetOption(
                            AppCalendar.gregorian,
                            l.settingsCalendarGregorian,
                            LucideIcons.calendarDays,
                            subtitle: l.settingsCalendarGregorianNote,
                          ),
                          SheetOption(
                            AppCalendar.bikramSambat,
                            l.settingsCalendarBs,
                            LucideIcons.calendarDays,
                            subtitle: l.settingsCalendarBsNote,
                          ),
                        ],
                      );
                      if (picked != null) await store.setCalendar(picked);
                    },
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.calendarRange,
                    label: l.settingsMonthStart,
                    value: l.settingsMonthStartValue(store.monthStartDay),
                    chevron: false,
                    onTap: () async {
                      final picked = await showOptionSheet<int>(
                        context,
                        title: l.settingsMonthStartTitle,
                        selected: store.monthStartDay,
                        options: () => [
                          for (var day = 1; day <= 28; day++)
                            SheetOption(
                              day,
                              l.settingsMonthStartValue(day),
                              LucideIcons.calendarRange,
                            ),
                        ],
                      );
                      if (picked != null) {
                        await store.setMonthStartDay(picked);
                      }
                    },
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.hardDriveDownload,
                    label: l.backupTitle,
                    value: store.lastBackupAt == null
                        ? l.backupNever
                        : l.backupDaysAgo(
                            DateUtils.dateOnly(DateTime.now())
                                .difference(
                                  DateUtils.dateOnly(store.lastBackupAt!),
                                )
                                .inDays,
                          ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const BackupScreen()),
                    ),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.fileInput,
                    label: l.settingsImportApp,
                    value: l.mmTitle,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MoneyManagerScreen(),
                      ),
                    ),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.wandSparkles,
                    label: l.recatTitle,
                    value: store.unnamedImports == 0
                        ? l.recatNothingPending
                        : l.recatPending(store.unnamedImports),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RecategoriseScreen(),
                      ),
                    ),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.scanFace,
                    label: l.settingsAppLock,
                    value: store.appLockEnabled ? l.settingsOn : l.settingsOff,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AppLockScreen()),
                    ),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.arrowLeftRight,
                    label: l.settingsTransfers,
                    value: store.transfersAsSpending
                        ? l.settingsTransfersCounted
                        : l.settingsTransfersLeftOut,
                    chevron: false,
                    onTap: () => _editTransfers(context, store),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.bookOpen,
                    label: l.settingsRecapNotice,
                    value: store.recapNotice ? l.settingsOn : l.settingsOff,
                    chevron: false,
                    onTap: () => _toggleRecapNotice(context, store),
                  ),
                  const PfDivider(),
                  _SettingsRow(
                    icon: LucideIcons.bellRing,
                    label: l.settingsReminder,
                    value: store.reminderMinutes == null
                        ? l.settingsOff
                        : _timeLabel(context, store.reminderMinutes!),
                    chevron: false,
                    onTap: () => _editReminder(context, store),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PfNote(
              icon: LucideIcons.shieldCheck,
              green: true,
              title: l.settingsStoredTitle,
              text: l.settingsStoredBody,
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '${l.appName} $appVersion',
                style: pfText(12, color: c.mute),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.chevron = true,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Icon(icon, size: 19, color: c.sub),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: pfText(15))),
            if (value != null)
              Text(
                value!,
                style: pfText(13, weight: w700, color: c.sub),
              ),
            if (onTap != null && chevron) ...[
              const SizedBox(width: 8),
              Icon(LucideIcons.chevronRight, size: 16, color: c.mute),
            ],
          ],
        ),
      ),
    );
  }
}

String _timeLabel(BuildContext context, int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);

/// Turns the daily reminder on (asking for permission and a time), changes
/// its time, or turns it off.
/// Turns the first-of-the-month recap notification on or off. Turning it
/// on asks the phone first, the way the daily reminder does.
/// Whether a row the importer filed as Transfer is money moved or money
/// spent. The sheet says what the choice means, because the figures it
/// changes are the ones on the front page.
Future<void> _editTransfers(BuildContext context, AppStore store) async {
  final l = context.l10n;
  final picked = await showOptionSheet<bool>(
    context,
    title: l.settingsTransfersTitle,
    message: l.settingsTransfersBody,
    selected: store.transfersAsSpending,
    options: () => [
      SheetOption(
        false,
        l.settingsTransfersOutOption,
        LucideIcons.arrowLeftRight,
      ),
      SheetOption(true, l.settingsTransfersInOption, LucideIcons.arrowUpRight),
    ],
  );
  if (picked == null || picked == store.transfersAsSpending) return;
  await store.setTransfersAsSpending(picked);
}

Future<void> _toggleRecapNotice(BuildContext context, AppStore store) async {
  final l = context.l10n;
  final on = !store.recapNotice;
  if (on && !await Reminder.requestPermission()) {
    if (context.mounted) showPfToast(context, l.reminderNoPermission);
    return;
  }
  await store.setRecapNotice(on);
  await Reminder.syncRecap(
    on,
    title: l.recapNoticeTitle,
    body: l.recapNoticeBody,
  );
  if (context.mounted) {
    showPfToast(context, on ? l.settingsRecapNoticeBody : l.reminderOffToast);
  }
}

Future<void> _editReminder(BuildContext context, AppStore store) async {
  final l = context.l10n;
  final current = store.reminderMinutes;
  var turnOff = false;
  if (current != null) {
    final choice = await showOptionSheet<String>(
      context,
      title: l.settingsReminder,
      selected: 'time',
      options: () => [
        SheetOption('time', l.reminderChangeTime, LucideIcons.clock),
        SheetOption('off', l.settingsOff, LucideIcons.bellOff),
      ],
    );
    if (choice == null) return;
    turnOff = choice == 'off';
  }
  if (!context.mounted) return;
  int? minutes;
  if (!turnOff) {
    if (current == null && !await Reminder.requestPermission()) {
      if (context.mounted) showPfToast(context, l.reminderNoPermission);
      return;
    }
    if (!context.mounted) return;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: (current ?? 1200) ~/ 60,
        minute: (current ?? 0) % 60,
      ),
    );
    if (picked == null) return;
    minutes = picked.hour * 60 + picked.minute;
  }
  await store.setReminderMinutes(minutes);
  if (!context.mounted) return;
  await Reminder.sync(minutes, title: l.reminderTitle, body: l.reminderBody);
  if (context.mounted) {
    showPfToast(
      context,
      minutes == null
          ? l.reminderOffToast
          : l.reminderOnToast(_timeLabel(context, minutes)),
    );
  }
}
