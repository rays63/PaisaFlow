import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Paisa Flow'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabBooks.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get tabBooks;

  /// No description provided for @tabInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get tabInsights;

  /// No description provided for @tabSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get tabSplit;

  /// No description provided for @newEntry.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get newEntry;

  /// No description provided for @cashIn.
  ///
  /// In en, this message translates to:
  /// **'Cash in'**
  String get cashIn;

  /// No description provided for @cashOut.
  ///
  /// In en, this message translates to:
  /// **'Cash out'**
  String get cashOut;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @editList.
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get editList;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optional;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get greetingEvening;

  /// No description provided for @updatedToday.
  ///
  /// In en, this message translates to:
  /// **'Updated today'**
  String get updatedToday;

  /// No description provided for @updatedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Updated yesterday'**
  String get updatedYesterday;

  /// No description provided for @updatedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {days} days ago'**
  String updatedDaysAgo(int days);

  /// No description provided for @updatedLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Updated last week'**
  String get updatedLastWeek;

  /// No description provided for @updatedOn.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String updatedOn(String date);

  /// No description provided for @entryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String entryCount(int count);

  /// No description provided for @bookCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{count} accounts}}'**
  String bookCount(int count);

  /// No description provided for @goalCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 goal} other{{count} goals}}'**
  String goalCount(int count);

  /// No description provided for @homeTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance · {currency}'**
  String homeTotalBalance(String currency);

  /// No description provided for @homeCashInMonth.
  ///
  /// In en, this message translates to:
  /// **'Cash in · {month}'**
  String homeCashInMonth(String month);

  /// No description provided for @homeCashOutMonth.
  ///
  /// In en, this message translates to:
  /// **'Cash out · {month}'**
  String homeCashOutMonth(String month);

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @splitABill.
  ///
  /// In en, this message translates to:
  /// **'Split a bill'**
  String get splitABill;

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @setSavingsTarget.
  ///
  /// In en, this message translates to:
  /// **'Set a savings target'**
  String get setSavingsTarget;

  /// No description provided for @goalsSaved.
  ///
  /// In en, this message translates to:
  /// **'{amount} saved · {goals}'**
  String goalsSaved(String amount, String goals);

  /// No description provided for @split.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get split;

  /// No description provided for @youreOwed.
  ///
  /// In en, this message translates to:
  /// **'You\'re owed'**
  String get youreOwed;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// No description provided for @recentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get recentlyUpdated;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @paymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment mode'**
  String get paymentMode;

  /// No description provided for @bookCurrency.
  ///
  /// In en, this message translates to:
  /// **'Account currency'**
  String get bookCurrency;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get book;

  /// No description provided for @editListTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {title} list'**
  String editListTitle(String title);

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add new…'**
  String get addNew;

  /// No description provided for @optionAdded.
  ///
  /// In en, this message translates to:
  /// **'“{name}” added'**
  String optionAdded(String name);

  /// No description provided for @optionRemoved.
  ///
  /// In en, this message translates to:
  /// **'“{name}” removed. Entries that use it keep it.'**
  String optionRemoved(String name);

  /// No description provided for @deleteOption.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteOption(String name);

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @weekdaysShort.
  ///
  /// In en, this message translates to:
  /// **'S,M,T,W,T,F,S'**
  String get weekdaysShort;

  /// No description provided for @weekdaysLong.
  ///
  /// In en, this message translates to:
  /// **'SUN,MON,TUE,WED,THU,FRI,SAT'**
  String get weekdaysLong;

  /// No description provided for @daySemantics.
  ///
  /// In en, this message translates to:
  /// **'{date}{activity}'**
  String daySemantics(String date, String activity);

  /// No description provided for @hasCashIn.
  ///
  /// In en, this message translates to:
  /// **', cash in'**
  String get hasCashIn;

  /// No description provided for @hasCashOut.
  ///
  /// In en, this message translates to:
  /// **', cash out'**
  String get hasCashOut;

  /// No description provided for @entrySemantics.
  ///
  /// In en, this message translates to:
  /// **'{title}, {type} {amount}'**
  String entrySemantics(String title, String type, String amount);

  /// No description provided for @balanceShort.
  ///
  /// In en, this message translates to:
  /// **'Bal {amount}'**
  String balanceShort(String amount);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @readyToShare.
  ///
  /// In en, this message translates to:
  /// **'{name} ready to share'**
  String readyToShare(String name);

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Some saved data couldn’t be read. A copy was kept.'**
  String get loadError;

  /// No description provided for @splitYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get splitYou;

  /// No description provided for @splitFriendFallback.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get splitFriendFallback;

  /// No description provided for @splitAddFriendTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a friend'**
  String get splitAddFriendTitle;

  /// No description provided for @splitAddFriendHint.
  ///
  /// In en, this message translates to:
  /// **'Name, e.g. Sita'**
  String get splitAddFriendHint;

  /// No description provided for @splitEqual.
  ///
  /// In en, this message translates to:
  /// **'Equal'**
  String get splitEqual;

  /// No description provided for @splitShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get splitShares;

  /// No description provided for @splitFewerShares.
  ///
  /// In en, this message translates to:
  /// **'Fewer shares for {name}'**
  String splitFewerShares(String name);

  /// No description provided for @splitMoreShares.
  ///
  /// In en, this message translates to:
  /// **'More shares for {name}'**
  String splitMoreShares(String name);

  /// No description provided for @splitRecordBeforeBook.
  ///
  /// In en, this message translates to:
  /// **'Record {amount} as cash out in'**
  String splitRecordBeforeBook(String amount);

  /// No description provided for @splitRecordAfterBook.
  ///
  /// In en, this message translates to:
  /// **''**
  String get splitRecordAfterBook;

  /// No description provided for @splitSettleUpWith.
  ///
  /// In en, this message translates to:
  /// **'Settle up with {name}'**
  String splitSettleUpWith(String name);

  /// No description provided for @splitPayName.
  ///
  /// In en, this message translates to:
  /// **'Pay {name}'**
  String splitPayName(String name);

  /// No description provided for @splitTheyPayYou.
  ///
  /// In en, this message translates to:
  /// **'{name} pays you {amount}.'**
  String splitTheyPayYou(String name, String amount);

  /// No description provided for @splitYouPayThem.
  ///
  /// In en, this message translates to:
  /// **'You pay {name} {amount}.'**
  String splitYouPayThem(String name, String amount);

  /// No description provided for @splitNoBookForCurrency.
  ///
  /// In en, this message translates to:
  /// **'Add an account in this currency to record settlements.'**
  String get splitNoBookForCurrency;

  /// No description provided for @splitAddAsCashIn.
  ///
  /// In en, this message translates to:
  /// **'Add as cash in to {book}'**
  String splitAddAsCashIn(String book);

  /// No description provided for @splitAddAsCashOut.
  ///
  /// In en, this message translates to:
  /// **'Add as cash out to {book}'**
  String splitAddAsCashOut(String book);

  /// No description provided for @splitSettleAmount.
  ///
  /// In en, this message translates to:
  /// **'Settle {amount}'**
  String splitSettleAmount(String amount);

  /// No description provided for @splitPayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String splitPayAmount(String amount);

  /// No description provided for @splitGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get splitGroups;

  /// No description provided for @splitBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get splitBills;

  /// No description provided for @splitNoGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'No groups yet'**
  String get splitNoGroupsTitle;

  /// No description provided for @splitNoGroupsBody.
  ///
  /// In en, this message translates to:
  /// **'Make a group for a trip or a shared flat and keep running balances with everyone in it.'**
  String get splitNoGroupsBody;

  /// No description provided for @splitNewGroup.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get splitNewGroup;

  /// No description provided for @splitNoBillsTitle.
  ///
  /// In en, this message translates to:
  /// **'No bills yet'**
  String get splitNoBillsTitle;

  /// No description provided for @splitNoBillsBody.
  ///
  /// In en, this message translates to:
  /// **'Split a dinner, a cab or a movie night in a few taps.'**
  String get splitNoBillsBody;

  /// No description provided for @splitPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String splitPeopleCount(int count);

  /// No description provided for @splitExpenseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 expense} other{{count} expenses}}'**
  String splitExpenseCount(int count);

  /// No description provided for @splitGroupOwed.
  ///
  /// In en, this message translates to:
  /// **'owed {amount}'**
  String splitGroupOwed(String amount);

  /// No description provided for @splitYouOweAmount.
  ///
  /// In en, this message translates to:
  /// **'you owe {amount}'**
  String splitYouOweAmount(String amount);

  /// No description provided for @splitOwesYou.
  ///
  /// In en, this message translates to:
  /// **'owes you {amount}'**
  String splitOwesYou(String amount);

  /// No description provided for @splitSettledUp.
  ///
  /// In en, this message translates to:
  /// **'settled up'**
  String get splitSettledUp;

  /// No description provided for @splitBillSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get splitBillSettled;

  /// No description provided for @splitToCollectAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} to collect'**
  String splitToCollectAmount(String amount);

  /// No description provided for @splitBillSavedToast.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Split saved · 1 person owes you {amount}} other{Split saved · {count} people owe you {amount}}}'**
  String splitBillSavedToast(int count, String amount);

  /// No description provided for @splitEnterTotal.
  ///
  /// In en, this message translates to:
  /// **'Enter the total'**
  String get splitEnterTotal;

  /// No description provided for @splitPickFriend.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one friend'**
  String get splitPickFriend;

  /// No description provided for @splitSaveCta.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Save · 1 owes you {amount}} other{Save · {count} owe you {amount}}}'**
  String splitSaveCta(int count, String amount);

  /// No description provided for @splitWhatFor.
  ///
  /// In en, this message translates to:
  /// **'What\'s it for?'**
  String get splitWhatFor;

  /// No description provided for @splitBillHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Thakali dinner'**
  String get splitBillHint;

  /// No description provided for @splitTotalPaidByYou.
  ///
  /// In en, this message translates to:
  /// **'Total · paid by you'**
  String get splitTotalPaidByYou;

  /// No description provided for @splitBetween.
  ///
  /// In en, this message translates to:
  /// **'Split between'**
  String get splitBetween;

  /// No description provided for @splitLinkedNote.
  ///
  /// In en, this message translates to:
  /// **'Linked to the entry you split, so nothing new is recorded in your account.'**
  String get splitLinkedNote;

  /// No description provided for @splitDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String splitDeleteTitle(String name);

  /// No description provided for @splitEntriesStay.
  ///
  /// In en, this message translates to:
  /// **'Entries already recorded in your accounts stay.'**
  String get splitEntriesStay;

  /// No description provided for @splitAllSettled.
  ///
  /// In en, this message translates to:
  /// **'All settled'**
  String get splitAllSettled;

  /// No description provided for @splitSettle.
  ///
  /// In en, this message translates to:
  /// **'Settle'**
  String get splitSettle;

  /// No description provided for @splitRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record this payment'**
  String get splitRecordTitle;

  /// No description provided for @splitRecordPaidMessage.
  ///
  /// In en, this message translates to:
  /// **'You paid {amount}. Pick the account to record it in.'**
  String splitRecordPaidMessage(String amount);

  /// No description provided for @splitDontRecord.
  ///
  /// In en, this message translates to:
  /// **'Don’t record in an account'**
  String get splitDontRecord;

  /// No description provided for @splitNoBookInCurrency.
  ///
  /// In en, this message translates to:
  /// **'You don’t have a {currency} account yet.'**
  String splitNoBookInCurrency(String currency);

  /// No description provided for @splitCreateBookIn.
  ///
  /// In en, this message translates to:
  /// **'Create a {currency} account'**
  String splitCreateBookIn(String currency);

  /// No description provided for @splitSettledToast.
  ///
  /// In en, this message translates to:
  /// **'Settled {amount} with {name}'**
  String splitSettledToast(String amount, String name);

  /// No description provided for @splitYourBook.
  ///
  /// In en, this message translates to:
  /// **'your account'**
  String get splitYourBook;

  /// No description provided for @splitReceivedToast.
  ///
  /// In en, this message translates to:
  /// **'{amount} from {name} recorded in {book}'**
  String splitReceivedToast(String amount, String name, String book);

  /// No description provided for @splitPaidToast.
  ///
  /// In en, this message translates to:
  /// **'{amount} to {name} recorded in {book}'**
  String splitPaidToast(String amount, String name, String book);

  /// No description provided for @groupNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the group a name'**
  String get groupNameRequired;

  /// No description provided for @groupFriendRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one friend'**
  String get groupFriendRequired;

  /// No description provided for @groupUpdated.
  ///
  /// In en, this message translates to:
  /// **'Group updated'**
  String get groupUpdated;

  /// No description provided for @groupCreated.
  ///
  /// In en, this message translates to:
  /// **'Group “{name}” created'**
  String groupCreated(String name);

  /// No description provided for @groupDeleteOpenBody.
  ///
  /// In en, this message translates to:
  /// **'Some balances aren’t settled yet. Entries already recorded in your accounts stay.'**
  String get groupDeleteOpenBody;

  /// No description provided for @groupDeleted.
  ///
  /// In en, this message translates to:
  /// **'Group deleted'**
  String get groupDeleted;

  /// No description provided for @groupEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get groupEdit;

  /// No description provided for @groupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupNameLabel;

  /// No description provided for @groupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Pokhara Trip, Flat 3B'**
  String get groupNameHint;

  /// No description provided for @groupMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get groupMembers;

  /// No description provided for @groupMemberLocked.
  ///
  /// In en, this message translates to:
  /// **'{name} is part of an expense in this group'**
  String groupMemberLocked(String name);

  /// No description provided for @groupTapAddHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to add the friends you share costs with.'**
  String get groupTapAddHint;

  /// No description provided for @groupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get groupCreate;

  /// No description provided for @groupDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get groupDelete;

  /// No description provided for @groupTitle.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupTitle;

  /// No description provided for @groupTotalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total spent {amount}'**
  String groupTotalSpent(String amount);

  /// No description provided for @groupBalances.
  ///
  /// In en, this message translates to:
  /// **'Balances'**
  String get groupBalances;

  /// No description provided for @groupExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get groupExpenses;

  /// No description provided for @groupNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet. Add the first one below.'**
  String get groupNoExpenses;

  /// No description provided for @expensePaidByName.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String expensePaidByName(String name);

  /// No description provided for @expenseDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete expense'**
  String get expenseDelete;

  /// No description provided for @expenseDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Balances will be recalculated without it.'**
  String get expenseDeleteBody;

  /// No description provided for @expenseDeleteSettledBody.
  ///
  /// In en, this message translates to:
  /// **'You’ve already settled up with {names}. Deleting this changes those balances, so someone may end up owing the other.'**
  String expenseDeleteSettledBody(String names);

  /// No description provided for @expenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get expenseDeleted;

  /// No description provided for @expenseDeletedEntryStays.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted · its account entry stays'**
  String get expenseDeletedEntryStays;

  /// No description provided for @expenseAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero'**
  String get expenseAmountRequired;

  /// No description provided for @expensePickSharers.
  ///
  /// In en, this message translates to:
  /// **'Pick who shares this expense'**
  String get expensePickSharers;

  /// No description provided for @expenseNeedOther.
  ///
  /// In en, this message translates to:
  /// **'Add someone besides the payer to split with'**
  String get expenseNeedOther;

  /// No description provided for @expenseAddedToast.
  ///
  /// In en, this message translates to:
  /// **'Expense added · balances updated'**
  String get expenseAddedToast;

  /// No description provided for @expenseAdd.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseAdd;

  /// No description provided for @expenseHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Hotel (2 nights)'**
  String get expenseHint;

  /// No description provided for @expenseAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get expenseAmount;

  /// No description provided for @expensePaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get expensePaidBy;

  /// No description provided for @billTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get billTitle;

  /// No description provided for @billPaidByYou.
  ///
  /// In en, this message translates to:
  /// **'paid by you'**
  String get billPaidByYou;

  /// No description provided for @billDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete bill'**
  String get billDelete;

  /// No description provided for @billDeleted.
  ///
  /// In en, this message translates to:
  /// **'Bill deleted'**
  String get billDeleted;

  /// No description provided for @billToCollect.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get billToCollect;

  /// No description provided for @billTotalLine.
  ///
  /// In en, this message translates to:
  /// **'Bill total {total} · your share {share}'**
  String billTotalLine(String total, String share);

  /// No description provided for @bookListTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get bookListTitle;

  /// No description provided for @bookNew.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get bookNew;

  /// No description provided for @bookSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search accounts'**
  String get bookSearchHint;

  /// No description provided for @bookSearchNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No accounts match “{query}”'**
  String bookSearchNoMatch(String query);

  /// No description provided for @bookDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String bookDeleteTitle(String name);

  /// No description provided for @bookDeleteEmpty.
  ///
  /// In en, this message translates to:
  /// **'This account has no entries.'**
  String get bookDeleteEmpty;

  /// No description provided for @bookDeleteWithEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its 1 entry will be deleted too. This can’t be undone.} other{Its {count} entries will be deleted too. This can’t be undone.}}'**
  String bookDeleteWithEntries(int count);

  /// No description provided for @bookDeleted.
  ///
  /// In en, this message translates to:
  /// **'“{name}” deleted'**
  String bookDeleted(String name);

  /// No description provided for @bookActions.
  ///
  /// In en, this message translates to:
  /// **'Account actions'**
  String get bookActions;

  /// No description provided for @bookRename.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get bookRename;

  /// No description provided for @bookEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first account'**
  String get bookEmptyTitle;

  /// No description provided for @bookEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Cash in hand, a NIC Asia account, eSewa or a card. Each one keeps its own balance and currency.'**
  String get bookEmptyBody;

  /// No description provided for @bookEmptyImport.
  ///
  /// In en, this message translates to:
  /// **'or import a statement'**
  String get bookEmptyImport;

  /// No description provided for @bookCurrencyLocked.
  ///
  /// In en, this message translates to:
  /// **'Currency is fixed once an account has entries'**
  String get bookCurrencyLocked;

  /// No description provided for @bookUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled account'**
  String get bookUntitled;

  /// No description provided for @bookRenamed.
  ///
  /// In en, this message translates to:
  /// **'Account updated'**
  String get bookRenamed;

  /// No description provided for @bookCreated.
  ///
  /// In en, this message translates to:
  /// **'“{name}” created in {currency}'**
  String bookCreated(String name, String currency);

  /// No description provided for @bookRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get bookRenameTitle;

  /// No description provided for @bookNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get bookNameLabel;

  /// No description provided for @bookNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. eSewa'**
  String get bookNameHint;

  /// No description provided for @bookCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get bookCurrencyLabel;

  /// No description provided for @bookOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get bookOpeningBalance;

  /// No description provided for @bookCurrencyNote.
  ///
  /// In en, this message translates to:
  /// **'An account\'s currency is fixed once it has entries. Use a separate account for each currency.'**
  String get bookCurrencyNote;

  /// No description provided for @bookCreate.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get bookCreate;

  /// No description provided for @ledgerRangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get ledgerRangeWeek;

  /// No description provided for @ledgerRangeMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get ledgerRangeMonth;

  /// No description provided for @ledgerRangeFiscal.
  ///
  /// In en, this message translates to:
  /// **'FY {year}'**
  String ledgerRangeFiscal(String year);

  /// No description provided for @ledgerRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get ledgerRangeAll;

  /// No description provided for @ledgerDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get ledgerDateRange;

  /// No description provided for @ledgerFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Filter by category'**
  String get ledgerFilterCategory;

  /// No description provided for @ledgerAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get ledgerAllCategories;

  /// No description provided for @ledgerFilterMode.
  ///
  /// In en, this message translates to:
  /// **'Filter by payment mode'**
  String get ledgerFilterMode;

  /// No description provided for @ledgerAllModes.
  ///
  /// In en, this message translates to:
  /// **'All modes'**
  String get ledgerAllModes;

  /// No description provided for @ledgerImportStatement.
  ///
  /// In en, this message translates to:
  /// **'Import statement'**
  String get ledgerImportStatement;

  /// No description provided for @ledgerReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get ledgerReport;

  /// No description provided for @ledgerEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get ledgerEmptyTitle;

  /// No description provided for @ledgerEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first cash in or cash out below, or import a statement.'**
  String get ledgerEmptyBody;

  /// No description provided for @ledgerNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No entries match'**
  String get ledgerNoMatchTitle;

  /// No description provided for @ledgerNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try a wider date range or clear filters.'**
  String get ledgerNoMatchBody;

  /// No description provided for @ledgerClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get ledgerClearFilters;

  /// No description provided for @ledgerNetBalance.
  ///
  /// In en, this message translates to:
  /// **'Net balance'**
  String get ledgerNetBalance;

  /// No description provided for @ledgerInflow.
  ///
  /// In en, this message translates to:
  /// **'INFLOW'**
  String get ledgerInflow;

  /// No description provided for @ledgerOutflow.
  ///
  /// In en, this message translates to:
  /// **'OUTFLOW'**
  String get ledgerOutflow;

  /// No description provided for @entryErrorAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero'**
  String get entryErrorAmount;

  /// No description provided for @entryErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a title so you can find this later'**
  String get entryErrorTitle;

  /// No description provided for @entrySaved.
  ///
  /// In en, this message translates to:
  /// **'Entry saved'**
  String get entrySaved;

  /// No description provided for @entryChangesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get entryChangesSaved;

  /// No description provided for @entryBalanceUpdated.
  ///
  /// In en, this message translates to:
  /// **'balance updated'**
  String get entryBalanceUpdated;

  /// No description provided for @entryGoalUpdated.
  ///
  /// In en, this message translates to:
  /// **'goal progress updated'**
  String get entryGoalUpdated;

  /// No description provided for @entryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get entryEditTitle;

  /// No description provided for @entryNewCashIn.
  ///
  /// In en, this message translates to:
  /// **'New cash in'**
  String get entryNewCashIn;

  /// No description provided for @entryNewCashOut.
  ///
  /// In en, this message translates to:
  /// **'New cash out'**
  String get entryNewCashOut;

  /// No description provided for @entryTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get entryTitleLabel;

  /// No description provided for @entryTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What was it for?'**
  String get entryTitleHint;

  /// No description provided for @entryDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get entryDateTime;

  /// No description provided for @entryNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get entryNotes;

  /// No description provided for @entryAddToGoal.
  ///
  /// In en, this message translates to:
  /// **'Add to a goal'**
  String get entryAddToGoal;

  /// No description provided for @entrySave.
  ///
  /// In en, this message translates to:
  /// **'Save entry'**
  String get entrySave;

  /// No description provided for @entryWhenToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String entryWhenToday(String date);

  /// No description provided for @entryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get entryDeleteTitle;

  /// No description provided for @entryDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The account balance will be recalculated. This can’t be undone.'**
  String get entryDeleteBody;

  /// No description provided for @entryDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted · balance recalculated'**
  String get entryDeletedToast;

  /// No description provided for @entryReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get entryReference;

  /// No description provided for @entryImportedFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Imported from'**
  String get entryImportedFromLabel;

  /// No description provided for @entryGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get entryGoal;

  /// No description provided for @entryTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entryTitle;

  /// No description provided for @entryBadgeCashIn.
  ///
  /// In en, this message translates to:
  /// **'CASH IN'**
  String get entryBadgeCashIn;

  /// No description provided for @entryBadgeCashOut.
  ///
  /// In en, this message translates to:
  /// **'CASH OUT'**
  String get entryBadgeCashOut;

  /// No description provided for @entryRunningBalance.
  ///
  /// In en, this message translates to:
  /// **'Running balance'**
  String get entryRunningBalance;

  /// No description provided for @entrySplitWithFriends.
  ///
  /// In en, this message translates to:
  /// **'Split this bill with friends'**
  String get entrySplitWithFriends;

  /// No description provided for @entryViewSplitSettled.
  ///
  /// In en, this message translates to:
  /// **'View split · settled'**
  String get entryViewSplitSettled;

  /// No description provided for @entryViewSplitToCollect.
  ///
  /// In en, this message translates to:
  /// **'View split · {amount} to collect'**
  String entryViewSplitToCollect(String amount);

  /// No description provided for @entryEditHistory.
  ///
  /// In en, this message translates to:
  /// **'Edit history'**
  String get entryEditHistory;

  /// No description provided for @entryCreated.
  ///
  /// In en, this message translates to:
  /// **'Entry created'**
  String get entryCreated;

  /// No description provided for @entryImportedFrom.
  ///
  /// In en, this message translates to:
  /// **'Imported from {source}'**
  String entryImportedFrom(String source);

  /// No description provided for @entryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get entryDelete;

  /// No description provided for @importNoEntriesPdf.
  ///
  /// In en, this message translates to:
  /// **'No entries found in {file}. Scanned, image-only PDFs aren’t supported yet.'**
  String importNoEntriesPdf(String file);

  /// No description provided for @importNoEntriesXls.
  ///
  /// In en, this message translates to:
  /// **'No entries found in {file}. Check it has date, debit and credit columns.'**
  String importNoEntriesXls(String file);

  /// No description provided for @importSummaryReport.
  ///
  /// In en, this message translates to:
  /// **'{file} is a summary report (day, category or payment mode totals) with no individual entries. Export an \"All entries\" report to import it.'**
  String importSummaryReport(String file);

  /// No description provided for @importWrongFileType.
  ///
  /// In en, this message translates to:
  /// **'{file} isn’t a supported file. Choose a {types} file.'**
  String importWrongFileType(String file, String types);

  /// No description provided for @pdfPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password protected'**
  String get pdfPasswordTitle;

  /// No description provided for @pdfPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'{file} is locked. Enter the password your bank gave you to open it.'**
  String pdfPasswordBody(String file);

  /// No description provided for @pdfPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'PDF password'**
  String get pdfPasswordHint;

  /// No description provided for @pdfPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'That password didn’t work. Try again.'**
  String get pdfPasswordWrong;

  /// No description provided for @pdfPasswordOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pdfPasswordOpen;

  /// No description provided for @importReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read {file}: {error}'**
  String importReadError(String file, String error);

  /// No description provided for @importInto.
  ///
  /// In en, this message translates to:
  /// **'into {book}'**
  String importInto(String book);

  /// No description provided for @importPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF bank statement'**
  String get importPdfTitle;

  /// No description provided for @importPdfBody.
  ///
  /// In en, this message translates to:
  /// **'Text-based PDFs with date, description, withdraw, deposit and balance columns.'**
  String get importPdfBody;

  /// No description provided for @importPdfAction.
  ///
  /// In en, this message translates to:
  /// **'Choose PDF →'**
  String get importPdfAction;

  /// No description provided for @importXlsTitle.
  ///
  /// In en, this message translates to:
  /// **'Excel or CSV file'**
  String get importXlsTitle;

  /// No description provided for @importXlsBody.
  ///
  /// In en, this message translates to:
  /// **'Wallet exports (.xls, .xlsx) and .csv — including this app\'s own CSV export.'**
  String get importXlsBody;

  /// No description provided for @importXlsAction.
  ///
  /// In en, this message translates to:
  /// **'Choose a file →'**
  String get importXlsAction;

  /// No description provided for @importTipReview.
  ///
  /// In en, this message translates to:
  /// **'You’ll review everything before it’s saved.'**
  String get importTipReview;

  /// No description provided for @importTipDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Re-importing the same statement won’t create duplicates.'**
  String get importTipDuplicates;

  /// No description provided for @importTipScanned.
  ///
  /// In en, this message translates to:
  /// **'Scanned, image-only PDFs aren’t supported yet.'**
  String get importTipScanned;

  /// No description provided for @importImportedToast.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 entry} other{Imported {count} entries}}'**
  String importImportedToast(int count);

  /// No description provided for @importDuplicatesSkippedToast.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 duplicate skipped} other{{count} duplicates skipped}}'**
  String importDuplicatesSkippedToast(int count);

  /// No description provided for @recatTitle.
  ///
  /// In en, this message translates to:
  /// **'Re-categorise imports'**
  String get recatTitle;

  /// No description provided for @recatBody.
  ///
  /// In en, this message translates to:
  /// **'Entries imported before the app learned these names still read “Imported”. This reads each one again through the rules it has now — the shop on a QR payment, the remark typed on a transfer, what the money was for. Nothing changes until you say so.'**
  String get recatBody;

  /// No description provided for @recatPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry unnamed} other{{count} entries unnamed}}'**
  String recatPending(int count);

  /// No description provided for @recatNothingPending.
  ///
  /// In en, this message translates to:
  /// **'All named'**
  String get recatNothingPending;

  /// No description provided for @recatWillMove.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry gets a category} other{{count} entries get a category}}'**
  String recatWillMove(int count);

  /// No description provided for @recatStaysImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stays “Imported” — nothing in it names a category} other{{count} stay “Imported” — nothing in them names a category}}'**
  String recatStaysImported(int count);

  /// No description provided for @recatWhereTheyGo.
  ///
  /// In en, this message translates to:
  /// **'Where they go'**
  String get recatWhereTheyGo;

  /// No description provided for @recatSample.
  ///
  /// In en, this message translates to:
  /// **'A few of them'**
  String get recatSample;

  /// No description provided for @recatSampleMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{and 1 more} other{and {count} more}}'**
  String recatSampleMore(int count);

  /// No description provided for @recatApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Re-categorise 1 entry} other{Re-categorise {count} entries}}'**
  String recatApply(int count);

  /// No description provided for @recatDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry re-categorised} other{{count} entries re-categorised}}'**
  String recatDone(int count);

  /// No description provided for @recatNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to re-categorise'**
  String get recatNoneTitle;

  /// No description provided for @recatNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Every imported entry either has a category already or says nothing a rule can read. Import a statement and this does the rest.'**
  String get recatNoneBody;

  /// No description provided for @recatLastRun.
  ///
  /// In en, this message translates to:
  /// **'Last run'**
  String get recatLastRun;

  /// No description provided for @recatLastRunCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry moved} other{{count} entries moved}}'**
  String recatLastRunCount(int count);

  /// No description provided for @recatUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo it'**
  String get recatUndo;

  /// No description provided for @recatUndone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry put back} other{{count} entries put back}}'**
  String recatUndone(int count);

  /// No description provided for @recapTitle.
  ///
  /// In en, this message translates to:
  /// **'The month in review'**
  String get recapTitle;

  /// No description provided for @recapOpen.
  ///
  /// In en, this message translates to:
  /// **'Month in review'**
  String get recapOpen;

  /// No description provided for @recapCardBody.
  ///
  /// In en, this message translates to:
  /// **'Read {month} back as a page: what came in, where it went, and anything out of the ordinary.'**
  String recapCardBody(String month);

  /// No description provided for @recapEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review yet'**
  String get recapEmptyTitle;

  /// No description provided for @recapEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No entries in {month}. Record a few, or import a statement, and the recap writes itself.'**
  String recapEmptyBody(String month);

  /// No description provided for @recapHeadline.
  ///
  /// In en, this message translates to:
  /// **'{income} came in, {spending} went out.'**
  String recapHeadline(String income, String spending);

  /// No description provided for @recapHeadlineOutOnly.
  ///
  /// In en, this message translates to:
  /// **'{spending} went out, and nothing came in.'**
  String recapHeadlineOutOnly(String spending);

  /// No description provided for @recapKept.
  ///
  /// In en, this message translates to:
  /// **'{amount} stayed — {percent}% of what came in.'**
  String recapKept(String amount, String percent);

  /// No description provided for @recapOverspent.
  ///
  /// In en, this message translates to:
  /// **'{amount} more went out than came in.'**
  String recapOverspent(String amount);

  /// No description provided for @recapVsLastMore.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than {month}.'**
  String recapVsLastMore(String amount, String month);

  /// No description provided for @recapVsLastLess.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than {month}.'**
  String recapVsLastLess(String amount, String month);

  /// No description provided for @recapVsLastSame.
  ///
  /// In en, this message translates to:
  /// **'About the same as {month}.'**
  String recapVsLastSame(String month);

  /// No description provided for @recapVsLastNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing before this month to compare with.'**
  String get recapVsLastNone;

  /// No description provided for @recapEntryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String recapEntryCount(int count);

  /// No description provided for @recapQuietDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Money went out every day} =1{1 day without spending} other{{count} days without spending}}'**
  String recapQuietDays(int count);

  /// No description provided for @recapWhereLabel.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get recapWhereLabel;

  /// No description provided for @recapMoverUp.
  ///
  /// In en, this message translates to:
  /// **'{amount} more'**
  String recapMoverUp(String amount);

  /// No description provided for @recapMoverDown.
  ///
  /// In en, this message translates to:
  /// **'{amount} less'**
  String recapMoverDown(String amount);

  /// No description provided for @recapMoverNew.
  ///
  /// In en, this message translates to:
  /// **'new this month'**
  String get recapMoverNew;

  /// No description provided for @recapMoverSame.
  ///
  /// In en, this message translates to:
  /// **'about the same'**
  String get recapMoverSame;

  /// No description provided for @recapPlacesLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid most'**
  String get recapPlacesLabel;

  /// No description provided for @recapPlaceTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{once} other{{count} times}}'**
  String recapPlaceTimes(int count);

  /// No description provided for @recapPlaceNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get recapPlaceNew;

  /// No description provided for @recapDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'The days it went'**
  String get recapDaysLabel;

  /// No description provided for @recapNoticedLabel.
  ///
  /// In en, this message translates to:
  /// **'Worth a look'**
  String get recapNoticedLabel;

  /// No description provided for @recapNoteBudget.
  ///
  /// In en, this message translates to:
  /// **'{category} went past its budget: {spent} against {limit}.'**
  String recapNoteBudget(String category, String spent, String limit);

  /// No description provided for @recapNoteBudgetAll.
  ///
  /// In en, this message translates to:
  /// **'The month went past its budget: {spent} against {limit}.'**
  String recapNoteBudgetAll(String spent, String limit);

  /// No description provided for @recapNoteSpike.
  ///
  /// In en, this message translates to:
  /// **'{category} took {amount}, against about {usual} in the months before.'**
  String recapNoteSpike(String category, String amount, String usual);

  /// No description provided for @recapNoteQuiet.
  ///
  /// In en, this message translates to:
  /// **'Nothing on {category} this month, after about {usual} a month.'**
  String recapNoteQuiet(String category, String usual);

  /// No description provided for @recapNoteNewPlace.
  ///
  /// In en, this message translates to:
  /// **'{name} is new — {amount} this month.'**
  String recapNoteNewPlace(String name, String amount);

  /// No description provided for @recapNoteNewPlaceTimes.
  ///
  /// In en, this message translates to:
  /// **'{name} is new — {count} times, {amount} in all.'**
  String recapNoteNewPlaceTimes(String name, int count, String amount);

  /// No description provided for @recapNoteBiggest.
  ///
  /// In en, this message translates to:
  /// **'The largest single entry was {title}, {amount} — {percent}% of the month.'**
  String recapNoteBiggest(String title, String amount, String percent);

  /// No description provided for @recapCommitLabel.
  ///
  /// In en, this message translates to:
  /// **'Spoken for'**
  String get recapCommitLabel;

  /// No description provided for @recapCommitPaid.
  ///
  /// In en, this message translates to:
  /// **'{paid} of the {due} committed each month went out.'**
  String recapCommitPaid(String paid, String due);

  /// No description provided for @recapCommitAllMet.
  ///
  /// In en, this message translates to:
  /// **'Everything due was paid.'**
  String get recapCommitAllMet;

  /// No description provided for @recapCommitStillRunning.
  ///
  /// In en, this message translates to:
  /// **'The month is still going, so nothing is late yet.'**
  String get recapCommitStillRunning;

  /// No description provided for @recapCommitMissedLabel.
  ///
  /// In en, this message translates to:
  /// **'Not seen this month'**
  String get recapCommitMissedLabel;

  /// No description provided for @recapCommitNone.
  ///
  /// In en, this message translates to:
  /// **'No plans or repeating entries this month.'**
  String get recapCommitNone;

  /// No description provided for @recapShareImage.
  ///
  /// In en, this message translates to:
  /// **'Share as image'**
  String get recapShareImage;

  /// No description provided for @recapSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share as PDF'**
  String get recapSharePdf;

  /// No description provided for @recapSharing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get recapSharing;

  /// No description provided for @recapShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t share the recap: {error}'**
  String recapShareFailed(String error);

  /// No description provided for @settingsRecapNotice.
  ///
  /// In en, this message translates to:
  /// **'Monthly recap'**
  String get settingsRecapNotice;

  /// No description provided for @settingsRecapNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'A notification on the first of the month with the one you just finished.'**
  String get settingsRecapNoticeBody;

  /// No description provided for @recapNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your month in review'**
  String get recapNoticeTitle;

  /// No description provided for @recapNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Last month in one screen: what came in, where it went, and anything out of the ordinary.'**
  String get recapNoticeBody;

  /// No description provided for @receiptsLabel.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receiptsLabel;

  /// No description provided for @receiptAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get receiptAdd;

  /// No description provided for @receiptCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get receiptCamera;

  /// No description provided for @receiptGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get receiptGallery;

  /// No description provided for @receiptRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this photo'**
  String get receiptRemove;

  /// No description provided for @receiptFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t add the photo: {error}'**
  String receiptFailed(String error);

  /// No description provided for @receiptCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String receiptCount(int count);

  /// No description provided for @backupPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo · {size}} other{{count} photos · {size}}}'**
  String backupPhotos(int count, String size);

  /// No description provided for @settingsTransfers.
  ///
  /// In en, this message translates to:
  /// **'Count transfers as spending'**
  String get settingsTransfers;

  /// No description provided for @settingsTransfersLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Left out'**
  String get settingsTransfersLeftOut;

  /// No description provided for @settingsTransfersCounted.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get settingsTransfersCounted;

  /// No description provided for @settingsTransfersTitle.
  ///
  /// In en, this message translates to:
  /// **'Rows filed as Transfer or Lending'**
  String get settingsTransfersTitle;

  /// No description provided for @settingsTransfersBody.
  ///
  /// In en, this message translates to:
  /// **'A statement shows one side of a transfer, never both, so a row moving money to another of your accounts is named rather than paired. Lending is the same shape: handing a friend Rs 5,000 empties your pocket but not your books. Left out, both are money moved; counted, both are money spent.'**
  String get settingsTransfersBody;

  /// No description provided for @settingsTransfersOutOption.
  ///
  /// In en, this message translates to:
  /// **'Money moved — leave it out'**
  String get settingsTransfersOutOption;

  /// No description provided for @settingsTransfersInOption.
  ///
  /// In en, this message translates to:
  /// **'Money spent — count it'**
  String get settingsTransfersInOption;

  /// No description provided for @insightsTransfersNoteCategory.
  ///
  /// In en, this message translates to:
  /// **'Entries filed as Transfer are left out too.'**
  String get insightsTransfersNoteCategory;

  /// No description provided for @insightsTransfersNoteCounted.
  ///
  /// In en, this message translates to:
  /// **'Entries filed as Transfer are counted as spending.'**
  String get insightsTransfersNoteCounted;

  /// No description provided for @importReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review import'**
  String get importReviewTitle;

  /// No description provided for @importParsedLines.
  ///
  /// In en, this message translates to:
  /// **'{file} · parsed {count, plural, =1{1 line} other{{count} lines}}'**
  String importParsedLines(String file, int count);

  /// No description provided for @importReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to import'**
  String get importReady;

  /// No description provided for @importDuplicatesSkipped.
  ///
  /// In en, this message translates to:
  /// **'Duplicates skipped'**
  String get importDuplicatesSkipped;

  /// No description provided for @importIgnoredLines.
  ///
  /// In en, this message translates to:
  /// **'Non-entry lines'**
  String get importIgnoredLines;

  /// No description provided for @importUpToDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Already up to date'**
  String get importUpToDateTitle;

  /// No description provided for @importUpToDateBody.
  ///
  /// In en, this message translates to:
  /// **'Every entry in this statement is already in {book}. Nothing new to import.'**
  String importUpToDateBody(String book);

  /// No description provided for @importOpeningWillSet.
  ///
  /// In en, this message translates to:
  /// **'This account is empty, so an opening balance of {opening} will be added. After import it matches the statement’s closing balance of {closing}.'**
  String importOpeningWillSet(String opening, String closing);

  /// No description provided for @importOpeningWillSetFiles.
  ///
  /// In en, this message translates to:
  /// **'This account is empty, so an opening balance of {opening} (from {file}) will be added. Its balance after import will be {balance}.'**
  String importOpeningWillSetFiles(String opening, String file, String balance);

  /// No description provided for @importOpeningInfo.
  ///
  /// In en, this message translates to:
  /// **'The statement opens at {opening}. This account already has entries, so its balance isn’t changed.'**
  String importOpeningInfo(String opening);

  /// No description provided for @importFilesParsed.
  ///
  /// In en, this message translates to:
  /// **'{files} files · parsed {lines} lines'**
  String importFilesParsed(int files, int lines);

  /// No description provided for @importFileCounts.
  ///
  /// In en, this message translates to:
  /// **'{ready} ready · {duplicates} duplicates · {ignored} non-entry'**
  String importFileCounts(int ready, int duplicates, int ignored);

  /// No description provided for @importWarnMixedSources.
  ///
  /// In en, this message translates to:
  /// **'These files come from different sources ({sources}). All of them will go into this account.'**
  String importWarnMixedSources(String sources);

  /// No description provided for @importWarnChainGap.
  ///
  /// In en, this message translates to:
  /// **'{from} ends at {closing}, but {to} starts at {opening}. A statement in between may be missing.'**
  String importWarnChainGap(
    String from,
    String to,
    String closing,
    String opening,
  );

  /// No description provided for @importPasswordSkipped.
  ///
  /// In en, this message translates to:
  /// **'{file} was skipped because no password was entered.'**
  String importPasswordSkipped(String file);

  /// No description provided for @importFileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read {file}.'**
  String importFileUnreadable(String file);

  /// No description provided for @importThisBook.
  ///
  /// In en, this message translates to:
  /// **'this account'**
  String get importThisBook;

  /// No description provided for @importBackToBook.
  ///
  /// In en, this message translates to:
  /// **'Back to account'**
  String get importBackToBook;

  /// No description provided for @importButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 entry} other{Import {count} entries}}'**
  String importButton(int count);

  /// No description provided for @importRef.
  ///
  /// In en, this message translates to:
  /// **'Ref {reference}'**
  String importRef(String reference);

  /// No description provided for @importDuplicateBadge.
  ///
  /// In en, this message translates to:
  /// **'DUPLICATE'**
  String get importDuplicateBadge;

  /// No description provided for @calNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries on this day.'**
  String get calNoEntries;

  /// No description provided for @splashOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline-first · your data stays on this phone'**
  String get splashOffline;

  /// No description provided for @onboardBooksTitle.
  ///
  /// In en, this message translates to:
  /// **'All your accounts, one pocket'**
  String get onboardBooksTitle;

  /// No description provided for @onboardBooksBody.
  ///
  /// In en, this message translates to:
  /// **'Cash, bank, eSewa, a card or a loan — each account in its own currency.'**
  String get onboardBooksBody;

  /// No description provided for @onboardImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import statements, skip the typing'**
  String get onboardImportTitle;

  /// No description provided for @onboardImportBody.
  ///
  /// In en, this message translates to:
  /// **'Drop in a PDF or XLS statement. Review it first — duplicates are caught automatically.'**
  String get onboardImportBody;

  /// No description provided for @onboardGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals and splits that add up'**
  String get onboardGoalsTitle;

  /// No description provided for @onboardGoalsBody.
  ///
  /// In en, this message translates to:
  /// **'Tag income to a savings goal, split bills with friends, and always know who owes what.'**
  String get onboardGoalsBody;

  /// No description provided for @onboardSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardSkip;

  /// No description provided for @onboardPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String onboardPageOf(int page, int total);

  /// No description provided for @onboardArtParsed.
  ///
  /// In en, this message translates to:
  /// **'Parsed · {count} lines'**
  String onboardArtParsed(int count);

  /// No description provided for @onboardArtReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get onboardArtReady;

  /// No description provided for @onboardArtDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get onboardArtDuplicates;

  /// No description provided for @onboardArtSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get onboardArtSkipped;

  /// No description provided for @onboardArtImportEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 entry} other{Import {count} entries}}'**
  String onboardArtImportEntries(int count);

  /// No description provided for @onboardArtGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {target}'**
  String onboardArtGoalProgress(String saved, String target);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get profileTitle;

  /// No description provided for @profileStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about you'**
  String get profileStepTitle;

  /// No description provided for @profileStepBody.
  ///
  /// In en, this message translates to:
  /// **'Used to personalise the app and put your name on exported reports.'**
  String get profileStepBody;

  /// No description provided for @profileAvatarHint.
  ///
  /// In en, this message translates to:
  /// **'Your initials become your avatar. You can add a photo later in Settings.'**
  String get profileAvatarHint;

  /// No description provided for @profileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get profileFullName;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Aarav Shrestha'**
  String get profileNameHint;

  /// No description provided for @profileMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get profileMobile;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Saved only on this phone. We never upload or share your details.'**
  String get profilePrivacy;

  /// No description provided for @profileValid.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get profileValid;

  /// No description provided for @profileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please tell us your name'**
  String get profileNameRequired;

  /// No description provided for @profileEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'That email looks incomplete — fix it or leave it blank'**
  String get profileEmailInvalid;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Details saved'**
  String get profileSaved;

  /// No description provided for @setupStepOf.
  ///
  /// In en, this message translates to:
  /// **'STEP {step} OF {total}'**
  String setupStepOf(int step, int total);

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up your first account'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'Accounts keep money separate — cash, bank, eSewa. Each account keeps its own currency.'**
  String get setupBody;

  /// No description provided for @setupLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get setupLanguage;

  /// No description provided for @setupBookName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get setupBookName;

  /// No description provided for @setupBookNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Personal'**
  String get setupBookNameHint;

  /// No description provided for @setupCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get setupCurrency;

  /// No description provided for @setupOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get setupOpeningBalance;

  /// No description provided for @setupSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your account: {error}'**
  String setupSaveFailed(String error);

  /// No description provided for @setupWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Paisa Flow'**
  String get setupWelcome;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get settingsCategories;

  /// No description provided for @settingsPaymentModes.
  ///
  /// In en, this message translates to:
  /// **'Payment modes'**
  String get settingsPaymentModes;

  /// No description provided for @settingsItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String settingsItemCount(int count);

  /// No description provided for @settingsReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get settingsReminder;

  /// No description provided for @reminderChangeTime.
  ///
  /// In en, this message translates to:
  /// **'Change the time'**
  String get reminderChangeTime;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s spending'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Take a minute to note what you spent today.'**
  String get reminderBody;

  /// No description provided for @reminderNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Paisa Flow in the phone\'s settings.'**
  String get reminderNoPermission;

  /// No description provided for @reminderOffToast.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder turned off'**
  String get reminderOffToast;

  /// No description provided for @reminderOnToast.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder set for {time}'**
  String reminderOnToast(String time);

  /// No description provided for @settingsMonthStart.
  ///
  /// In en, this message translates to:
  /// **'Month starts on'**
  String get settingsMonthStart;

  /// No description provided for @settingsMonthStartValue.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String settingsMonthStartValue(int day);

  /// No description provided for @settingsMonthStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Count a month from day…'**
  String get settingsMonthStartTitle;

  /// No description provided for @settingsCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get settingsCalendar;

  /// No description provided for @settingsCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Count the months in…'**
  String get settingsCalendarTitle;

  /// No description provided for @settingsCalendarGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get settingsCalendarGregorian;

  /// No description provided for @settingsCalendarGregorianNote.
  ///
  /// In en, this message translates to:
  /// **'January to December'**
  String get settingsCalendarGregorianNote;

  /// No description provided for @settingsCalendarBs.
  ///
  /// In en, this message translates to:
  /// **'Bikram Sambat'**
  String get settingsCalendarBs;

  /// No description provided for @settingsCalendarBsNote.
  ///
  /// In en, this message translates to:
  /// **'Baisakh to Chaitra'**
  String get settingsCalendarBsNote;

  /// No description provided for @settingsCalendarHint.
  ///
  /// In en, this message translates to:
  /// **'Dates are only read differently. Nothing stored changes, and backups and exports stay the same.'**
  String get settingsCalendarHint;

  /// No description provided for @settingsDefaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default currency for new accounts'**
  String get settingsDefaultCurrency;

  /// No description provided for @settingsDefaultCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get settingsDefaultCurrencyTitle;

  /// No description provided for @settingsExportAll.
  ///
  /// In en, this message translates to:
  /// **'Export all data'**
  String get settingsExportAll;

  /// No description provided for @settingsAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settingsAppLock;

  /// No description provided for @settingsSoon.
  ///
  /// In en, this message translates to:
  /// **'SOON'**
  String get settingsSoon;

  /// No description provided for @settingsStoredTitle.
  ///
  /// In en, this message translates to:
  /// **'Stored only on this phone'**
  String get settingsStoredTitle;

  /// No description provided for @settingsStoredBody.
  ///
  /// In en, this message translates to:
  /// **'No sign-in, no cloud. Make a backup and keep a copy somewhere safe.'**
  String get settingsStoredBody;

  /// No description provided for @goalNoDeadline.
  ///
  /// In en, this message translates to:
  /// **'No deadline'**
  String get goalNoDeadline;

  /// No description provided for @goalDeadlineBy.
  ///
  /// In en, this message translates to:
  /// **'By {date}'**
  String goalDeadlineBy(String date);

  /// No description provided for @goalNew.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalNew;

  /// No description provided for @goalEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get goalEdit;

  /// No description provided for @goalSavedAcross.
  ///
  /// In en, this message translates to:
  /// **'Saved across all accounts'**
  String get goalSavedAcross;

  /// No description provided for @goalOfTarget.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String goalOfTarget(String amount);

  /// No description provided for @goalEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get goalEmptyTitle;

  /// No description provided for @goalEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Set a savings target — an emergency fund, a laptop, Dashain gifts.'**
  String get goalEmptyBody;

  /// No description provided for @goalTagHint.
  ///
  /// In en, this message translates to:
  /// **'Tag any cash-in entry with a goal and progress updates automatically.'**
  String get goalTagHint;

  /// No description provided for @goalReachedBadge.
  ///
  /// In en, this message translates to:
  /// **'REACHED'**
  String get goalReachedBadge;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalReached;

  /// No description provided for @goalToGo.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String goalToGo(String amount);

  /// No description provided for @goalNoLinked.
  ///
  /// In en, this message translates to:
  /// **'No linked entries'**
  String get goalNoLinked;

  /// No description provided for @goalLinkedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 linked entry} other{{count} linked entries}}'**
  String goalLinkedCount(int count);

  /// No description provided for @goalDeadlineKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep current'**
  String get goalDeadlineKeep;

  /// No description provided for @goalDeadlineMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String goalDeadlineMonths(int count);

  /// No description provided for @goalNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give your goal a name'**
  String get goalNameRequired;

  /// No description provided for @goalTargetInvalid.
  ///
  /// In en, this message translates to:
  /// **'Target must be greater than zero'**
  String get goalTargetInvalid;

  /// No description provided for @goalUpdated.
  ///
  /// In en, this message translates to:
  /// **'Goal updated'**
  String get goalUpdated;

  /// No description provided for @goalCreated.
  ///
  /// In en, this message translates to:
  /// **'Goal “{name}” created'**
  String goalCreated(String name);

  /// No description provided for @goalDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String goalDeleteTitle(String name);

  /// No description provided for @goalDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Linked entries stay in their accounts; they just stop counting toward this goal.'**
  String get goalDeleteBody;

  /// No description provided for @goalDeleted.
  ///
  /// In en, this message translates to:
  /// **'Goal deleted'**
  String get goalDeleted;

  /// No description provided for @goalName.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get goalName;

  /// No description provided for @goalNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. New scooter'**
  String get goalNameHint;

  /// No description provided for @goalTargetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get goalTargetAmount;

  /// No description provided for @goalDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get goalDeadline;

  /// No description provided for @goalCreate.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get goalCreate;

  /// No description provided for @goalDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get goalDelete;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportTitle;

  /// No description provided for @reportTypeAll.
  ///
  /// In en, this message translates to:
  /// **'All entries'**
  String get reportTypeAll;

  /// No description provided for @reportTypeDaily.
  ///
  /// In en, this message translates to:
  /// **'Day-wise'**
  String get reportTypeDaily;

  /// No description provided for @reportTypeCategory.
  ///
  /// In en, this message translates to:
  /// **'Category-wise'**
  String get reportTypeCategory;

  /// No description provided for @reportColumnEntry.
  ///
  /// In en, this message translates to:
  /// **'ENTRY'**
  String get reportColumnEntry;

  /// No description provided for @reportColumnDay.
  ///
  /// In en, this message translates to:
  /// **'DAY'**
  String get reportColumnDay;

  /// No description provided for @reportColumnCategory.
  ///
  /// In en, this message translates to:
  /// **'CATEGORY'**
  String get reportColumnCategory;

  /// No description provided for @reportColumnMode.
  ///
  /// In en, this message translates to:
  /// **'MODE'**
  String get reportColumnMode;

  /// No description provided for @reportColumnAmount.
  ///
  /// In en, this message translates to:
  /// **'AMOUNT'**
  String get reportColumnAmount;

  /// No description provided for @reportFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get reportFieldDate;

  /// No description provided for @reportFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get reportFieldTitle;

  /// No description provided for @reportFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get reportFieldNotes;

  /// No description provided for @reportFieldBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get reportFieldBalance;

  /// No description provided for @reportFieldReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reportFieldReference;

  /// No description provided for @reportFieldsToExport.
  ///
  /// In en, this message translates to:
  /// **'Fields to export · {selected} of {total}'**
  String reportFieldsToExport(int selected, int total);

  /// No description provided for @reportExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get reportExportPdf;

  /// No description provided for @reportExportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get reportExportExcel;

  /// No description provided for @reportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries in this range.'**
  String get reportEmpty;

  /// No description provided for @reportMoreInExport.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more in the export'**
  String reportMoreInExport(int count);

  /// No description provided for @reportNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get reportNet;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @insightsAllBooks.
  ///
  /// In en, this message translates to:
  /// **'All {currency} accounts'**
  String insightsAllBooks(String currency);

  /// No description provided for @insightsPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get insightsPrevMonth;

  /// No description provided for @insightsNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get insightsNextMonth;

  /// No description provided for @insightsActivityOn.
  ///
  /// In en, this message translates to:
  /// **'Activity · {date}'**
  String insightsActivityOn(String date);

  /// No description provided for @insightsTransactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String insightsTransactionCount(int count);

  /// No description provided for @insightsNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity on this day.'**
  String get insightsNoActivity;

  /// No description provided for @insightsTrends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get insightsTrends;

  /// No description provided for @insightsIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get insightsIncome;

  /// No description provided for @insightsSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get insightsSpending;

  /// No description provided for @insightsSpendingSaved.
  ///
  /// In en, this message translates to:
  /// **'Spending · {percent}% saved'**
  String insightsSpendingSaved(int percent);

  /// No description provided for @insightsNetFlow.
  ///
  /// In en, this message translates to:
  /// **'Net flow · {month}'**
  String insightsNetFlow(String month);

  /// No description provided for @insightsCashFlowTrend.
  ///
  /// In en, this message translates to:
  /// **'Cash flow trend'**
  String get insightsCashFlowTrend;

  /// No description provided for @insightsLegendIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get insightsLegendIn;

  /// No description provided for @insightsLegendOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get insightsLegendOut;

  /// No description provided for @insightsBarSemantics.
  ///
  /// In en, this message translates to:
  /// **'{period}: in {inflow}, out {outflow}'**
  String insightsBarSemantics(String period, String inflow, String outflow);

  /// No description provided for @insightsWhereItWent.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get insightsWhereItWent;

  /// No description provided for @insightsNoSpending.
  ///
  /// In en, this message translates to:
  /// **'No spending in this period.'**
  String get insightsNoSpending;

  /// No description provided for @insightsByMode.
  ///
  /// In en, this message translates to:
  /// **'By payment mode'**
  String get insightsByMode;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every paisa, accounted for.'**
  String get splashSubtitle;

  /// No description provided for @profilePhoneRule.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number starting with 9'**
  String get profilePhoneRule;

  /// No description provided for @reportFieldsHint.
  ///
  /// In en, this message translates to:
  /// **'Fields apply to the All entries report; summaries list totals.'**
  String get reportFieldsHint;

  /// No description provided for @insightsRange7d.
  ///
  /// In en, this message translates to:
  /// **'7D'**
  String get insightsRange7d;

  /// No description provided for @insightsRange30d.
  ///
  /// In en, this message translates to:
  /// **'30D'**
  String get insightsRange30d;

  /// No description provided for @insightsRangeQuarter.
  ///
  /// In en, this message translates to:
  /// **'3M'**
  String get insightsRangeQuarter;

  /// No description provided for @insightsRange1y.
  ///
  /// In en, this message translates to:
  /// **'1Y'**
  String get insightsRange1y;

  /// No description provided for @historyAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount {from} → {to}'**
  String historyAmount(String from, String to);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Title changed to “{title}”'**
  String historyTitle(String title);

  /// No description provided for @historyCategory.
  ///
  /// In en, this message translates to:
  /// **'Category {from} → {to}'**
  String historyCategory(String from, String to);

  /// No description provided for @historyMode.
  ///
  /// In en, this message translates to:
  /// **'Payment mode {from} → {to}'**
  String historyMode(String from, String to);

  /// No description provided for @historyTypeIn.
  ///
  /// In en, this message translates to:
  /// **'Type changed to cash in'**
  String get historyTypeIn;

  /// No description provided for @historyTypeOut.
  ///
  /// In en, this message translates to:
  /// **'Type changed to cash out'**
  String get historyTypeOut;

  /// No description provided for @historyDate.
  ///
  /// In en, this message translates to:
  /// **'Date changed to {date}'**
  String historyDate(String date);

  /// No description provided for @historyNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes updated'**
  String get historyNotes;

  /// No description provided for @historyGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal link updated'**
  String get historyGoal;

  /// No description provided for @historyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get historyDeleted;

  /// No description provided for @historySplitGroup.
  ///
  /// In en, this message translates to:
  /// **'Created from {group} split'**
  String historySplitGroup(String group);

  /// No description provided for @historySplitBill.
  ///
  /// In en, this message translates to:
  /// **'Created from split bill'**
  String get historySplitBill;

  /// No description provided for @historySettled.
  ///
  /// In en, this message translates to:
  /// **'Settled from {source}'**
  String historySettled(String source);

  /// No description provided for @uncategorised.
  ///
  /// In en, this message translates to:
  /// **'Uncategorised'**
  String get uncategorised;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @insightsWeekBucket.
  ///
  /// In en, this message translates to:
  /// **'W{n}'**
  String insightsWeekBucket(int n);

  /// No description provided for @insightsQuarterBucket.
  ///
  /// In en, this message translates to:
  /// **'Q{n}'**
  String insightsQuarterBucket(int n);

  /// No description provided for @weekdaysTwo.
  ///
  /// In en, this message translates to:
  /// **'Su,Mo,Tu,We,Th,Fr,Sa'**
  String get weekdaysTwo;

  /// No description provided for @planKindLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan EMI'**
  String get planKindLoan;

  /// No description provided for @planKindRd.
  ///
  /// In en, this message translates to:
  /// **'Recurring deposit'**
  String get planKindRd;

  /// No description provided for @planKindSip.
  ///
  /// In en, this message translates to:
  /// **'SIP'**
  String get planKindSip;

  /// No description provided for @planKindFd.
  ///
  /// In en, this message translates to:
  /// **'Fixed deposit'**
  String get planKindFd;

  /// No description provided for @planKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get planKindOther;

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get planTitle;

  /// No description provided for @planNew.
  ///
  /// In en, this message translates to:
  /// **'Add a plan'**
  String get planNew;

  /// No description provided for @planEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get planEdit;

  /// No description provided for @planAddBody.
  ///
  /// In en, this message translates to:
  /// **'Set up a monthly commitment so this account tracks itself.'**
  String get planAddBody;

  /// No description provided for @planKindLabel.
  ///
  /// In en, this message translates to:
  /// **'What kind of plan?'**
  String get planKindLabel;

  /// No description provided for @planAmountMonthly.
  ///
  /// In en, this message translates to:
  /// **'Amount each month'**
  String get planAmountMonthly;

  /// No description provided for @planAmountLump.
  ///
  /// In en, this message translates to:
  /// **'Amount deposited'**
  String get planAmountLump;

  /// No description provided for @planAmountLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan amount'**
  String get planAmountLoan;

  /// No description provided for @planRate.
  ///
  /// In en, this message translates to:
  /// **'Interest rate'**
  String get planRate;

  /// No description provided for @planRateHint.
  ///
  /// In en, this message translates to:
  /// **'Percent a year'**
  String get planRateHint;

  /// No description provided for @planMonths.
  ///
  /// In en, this message translates to:
  /// **'For how long'**
  String get planMonths;

  /// No description provided for @planMonthsValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String planMonthsValue(int count);

  /// No description provided for @planStart.
  ///
  /// In en, this message translates to:
  /// **'First payment'**
  String get planStart;

  /// No description provided for @planStartLump.
  ///
  /// In en, this message translates to:
  /// **'Deposited on'**
  String get planStartLump;

  /// No description provided for @planFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get planFrom;

  /// No description provided for @planEmi.
  ///
  /// In en, this message translates to:
  /// **'Monthly instalment'**
  String get planEmi;

  /// No description provided for @planMaturityEst.
  ///
  /// In en, this message translates to:
  /// **'Est. maturity'**
  String get planMaturityEst;

  /// No description provided for @planMaturityBank.
  ///
  /// In en, this message translates to:
  /// **'Bank\'s maturity figure'**
  String get planMaturityBank;

  /// No description provided for @planMaturityOverride.
  ///
  /// In en, this message translates to:
  /// **'Bank\'s figure · optional'**
  String get planMaturityOverride;

  /// No description provided for @planMaturityNote.
  ///
  /// In en, this message translates to:
  /// **'An estimate, compounded quarterly. Enter your bank\'s figure to replace it.'**
  String get planMaturityNote;

  /// No description provided for @planSipNote.
  ///
  /// In en, this message translates to:
  /// **'A SIP\'s return isn\'t promised, so there\'s nothing to project. Use Update value to record what it\'s worth.'**
  String get planSipNote;

  /// No description provided for @planProgress.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total} paid'**
  String planProgress(int paid, int total);

  /// No description provided for @planProgressOpen.
  ///
  /// In en, this message translates to:
  /// **'{paid} paid'**
  String planProgressOpen(int paid);

  /// No description provided for @planSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment skipped} other{{count} payments skipped}}'**
  String planSkipped(int count);

  /// No description provided for @planMatures.
  ///
  /// In en, this message translates to:
  /// **'Matures {date}'**
  String planMatures(String date);

  /// No description provided for @planPayoff.
  ///
  /// In en, this message translates to:
  /// **'Paid off by {date}'**
  String planPayoff(String date);

  /// No description provided for @planNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next on {date}'**
  String planNextDue(String date);

  /// No description provided for @planNoEnd.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get planNoEnd;

  /// No description provided for @planPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get planPaused;

  /// No description provided for @planPausedNote.
  ///
  /// In en, this message translates to:
  /// **'Payments are stopped until you resume.'**
  String get planPausedNote;

  /// No description provided for @planResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get planResume;

  /// No description provided for @planPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get planPause;

  /// No description provided for @planEnd.
  ///
  /// In en, this message translates to:
  /// **'End plan'**
  String get planEnd;

  /// No description provided for @planEndedNote.
  ///
  /// In en, this message translates to:
  /// **'This plan has ended.'**
  String get planEndedNote;

  /// No description provided for @planPaidOff.
  ///
  /// In en, this message translates to:
  /// **'Paid off'**
  String get planPaidOff;

  /// No description provided for @planMatured.
  ///
  /// In en, this message translates to:
  /// **'Matured'**
  String get planMatured;

  /// No description provided for @planSaved.
  ///
  /// In en, this message translates to:
  /// **'Plan saved'**
  String get planSaved;

  /// No description provided for @planEnded.
  ///
  /// In en, this message translates to:
  /// **'Plan ended'**
  String get planEnded;

  /// No description provided for @planDeleted.
  ///
  /// In en, this message translates to:
  /// **'Plan removed'**
  String get planDeleted;

  /// No description provided for @planDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove plan'**
  String get planDelete;

  /// No description provided for @planEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'End this plan? Its monthly payment stops. Entries already recorded stay.'**
  String get planEndConfirm;

  /// No description provided for @planErrAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get planErrAmount;

  /// No description provided for @planErrMonths.
  ///
  /// In en, this message translates to:
  /// **'Enter how many months the plan runs.'**
  String get planErrMonths;

  /// No description provided for @planRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get planRemaining;

  /// No description provided for @planPaidIn.
  ///
  /// In en, this message translates to:
  /// **'Paid in so far'**
  String get planPaidIn;

  /// No description provided for @planMonthsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month left} other{{count} months left}}'**
  String planMonthsLeft(int count);

  /// No description provided for @planSchedule.
  ///
  /// In en, this message translates to:
  /// **'See the schedule'**
  String get planSchedule;

  /// No description provided for @valueChartValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get valueChartValue;

  /// No description provided for @valueChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Paid in {paidIn}, now worth {value}'**
  String valueChartSemantics(String paidIn, String value);

  /// No description provided for @valueUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update value'**
  String get valueUpdateTitle;

  /// No description provided for @valueUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'What is {account} worth today? Take the figure from your fund\'s statement or app.'**
  String valueUpdateBody(String account);

  /// No description provided for @valueUpdateNowLabel.
  ///
  /// In en, this message translates to:
  /// **'Value today'**
  String get valueUpdateNowLabel;

  /// No description provided for @valueUpdateChange.
  ///
  /// In en, this message translates to:
  /// **'Records {change} · was {before}'**
  String valueUpdateChange(String change, String before);

  /// No description provided for @valueUpdateNoChange.
  ///
  /// In en, this message translates to:
  /// **'Worth {before} now — enter today\'s figure to record the change.'**
  String valueUpdateNoChange(String before);

  /// No description provided for @valueUpdateErrEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter what the account is worth today.'**
  String get valueUpdateErrEmpty;

  /// No description provided for @valueUpdateSaved.
  ///
  /// In en, this message translates to:
  /// **'Value updated'**
  String get valueUpdateSaved;

  /// No description provided for @valueUpdateRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Value update'**
  String get valueUpdateRowTitle;

  /// No description provided for @valueUpdateRowSub.
  ///
  /// In en, this message translates to:
  /// **'Now {value}'**
  String valueUpdateRowSub(String value);

  /// No description provided for @valueUpdatePaidIn.
  ///
  /// In en, this message translates to:
  /// **'Paid in'**
  String get valueUpdatePaidIn;

  /// No description provided for @valueUpdateNoGain.
  ///
  /// In en, this message translates to:
  /// **'No value yet'**
  String get valueUpdateNoGain;

  /// No description provided for @valueUpdateStale.
  ///
  /// In en, this message translates to:
  /// **'Last updated {days} days ago'**
  String valueUpdateStale(int days);

  /// No description provided for @valueUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update value'**
  String get valueUpdateAction;

  /// No description provided for @accountTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountTypeLabel;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accountTypeBank;

  /// No description provided for @accountTypeWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get accountTypeWallet;

  /// No description provided for @accountTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get accountTypeCard;

  /// No description provided for @accountTypeLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get accountTypeLoan;

  /// No description provided for @accountTypeSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get accountTypeSavings;

  /// No description provided for @accountTypeInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get accountTypeInvestment;

  /// No description provided for @accountTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get accountTypeOther;

  /// No description provided for @accountSetType.
  ///
  /// In en, this message translates to:
  /// **'Set type'**
  String get accountSetType;

  /// No description provided for @accountTypePrompt.
  ///
  /// In en, this message translates to:
  /// **'Set a type to group your accounts'**
  String get accountTypePrompt;

  /// No description provided for @accountTypePromptBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account is still “Other”.} other{{count} accounts are still “Other”.}} Pick Bank, Wallet, Card… so assets and liabilities add up right.'**
  String accountTypePromptBody(int count);

  /// No description provided for @accountLegacyNote.
  ///
  /// In en, this message translates to:
  /// **'This account was made before types existed, so it is “Other” for now.'**
  String get accountLegacyNote;

  /// No description provided for @accountLiabilityNote.
  ///
  /// In en, this message translates to:
  /// **'Counted as a liability. Its balance shows what you owe, and it is taken off your net worth.'**
  String get accountLiabilityNote;

  /// No description provided for @accountAmountOwed.
  ///
  /// In en, this message translates to:
  /// **'Amount owed'**
  String get accountAmountOwed;

  /// No description provided for @accountBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get accountBalance;

  /// No description provided for @accountOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get accountOutstanding;

  /// No description provided for @accountCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit {amount}'**
  String accountCredit(String amount);

  /// No description provided for @accountAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get accountAssets;

  /// No description provided for @accountLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get accountLiabilities;

  /// No description provided for @accountTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get accountTotal;

  /// No description provided for @accountOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get accountOwed;

  /// No description provided for @accountOwedAmount.
  ///
  /// In en, this message translates to:
  /// **'Owed {amount}'**
  String accountOwedAmount(String amount);

  /// No description provided for @homeNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth · {currency}'**
  String homeNetWorth(String currency);

  /// No description provided for @homeAssetsOwed.
  ///
  /// In en, this message translates to:
  /// **'Assets {assets} − Owed {owed}'**
  String homeAssetsOwed(String assets, String owed);

  /// No description provided for @homeOtherCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Other currencies'**
  String get homeOtherCurrencies;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @homeRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get homeRecentActivity;

  /// No description provided for @allEntriesTitle.
  ///
  /// In en, this message translates to:
  /// **'All entries'**
  String get allEntriesTitle;

  /// No description provided for @feedIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get feedIncome;

  /// No description provided for @feedExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get feedExpenses;

  /// No description provided for @feedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get feedEmptyTitle;

  /// No description provided for @feedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first cash in or cash out, or import a bank statement. Everything from every account will show up here.'**
  String get feedEmptyBody;

  /// No description provided for @feedAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add an entry'**
  String get feedAddEntry;

  /// No description provided for @feedMonthEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {month}'**
  String feedMonthEmptyTitle(String month);

  /// No description provided for @feedMonthEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No entries were recorded in any account this month.'**
  String get feedMonthEmptyBody;

  /// No description provided for @feedGoToThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Go to this month'**
  String get feedGoToThisMonth;

  /// No description provided for @feedPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get feedPreviousMonth;

  /// No description provided for @feedNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get feedNextMonth;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @transferEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit transfer'**
  String get transferEditTitle;

  /// No description provided for @transferFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get transferFrom;

  /// No description provided for @transferTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get transferTo;

  /// No description provided for @transferSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap accounts'**
  String get transferSwap;

  /// No description provided for @transferAmountIn.
  ///
  /// In en, this message translates to:
  /// **'Amount · {currency}'**
  String transferAmountIn(String currency);

  /// No description provided for @transferFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get transferFee;

  /// No description provided for @transferFeeHint.
  ///
  /// In en, this message translates to:
  /// **'Recorded as cash out in the From account'**
  String get transferFeeHint;

  /// No description provided for @transferNotesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Load eSewa'**
  String get transferNotesHint;

  /// No description provided for @transferExplain.
  ///
  /// In en, this message translates to:
  /// **'Transfers move money between your own accounts. They are not counted as income or spending.'**
  String get transferExplain;

  /// No description provided for @transferCardPay.
  ///
  /// In en, this message translates to:
  /// **'Card bill payment'**
  String get transferCardPay;

  /// No description provided for @transferWalletLoad.
  ///
  /// In en, this message translates to:
  /// **'Wallet top-up'**
  String get transferWalletLoad;

  /// No description provided for @transferCashWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Cash withdrawal'**
  String get transferCashWithdrawal;

  /// No description provided for @transferLoanRepayment.
  ///
  /// In en, this message translates to:
  /// **'Loan repayment'**
  String get transferLoanRepayment;

  /// No description provided for @transferBalanceChange.
  ///
  /// In en, this message translates to:
  /// **'{account} {before} → {after}'**
  String transferBalanceChange(String account, String before, String after);

  /// No description provided for @transferOwedChange.
  ///
  /// In en, this message translates to:
  /// **'{account} · Outstanding {before} → {after}'**
  String transferOwedChange(String account, String before, String after);

  /// No description provided for @transferCrossTitle.
  ///
  /// In en, this message translates to:
  /// **'Different currencies · {from} → {to}'**
  String transferCrossTitle(String from, String to);

  /// No description provided for @transferCrossBody.
  ///
  /// In en, this message translates to:
  /// **'Enter what left one account and what arrived in the other. Nothing is converted for you.'**
  String get transferCrossBody;

  /// No description provided for @transferReceived.
  ///
  /// In en, this message translates to:
  /// **'Amount received · {currency}'**
  String transferReceived(String currency);

  /// No description provided for @transferRate.
  ///
  /// In en, this message translates to:
  /// **'1 {from} = {rate} {to} · worked out from your amounts'**
  String transferRate(String from, String rate, String to);

  /// No description provided for @transferRateNeeded.
  ///
  /// In en, this message translates to:
  /// **'Both amounts are needed. The rate is worked out for you.'**
  String get transferRateNeeded;

  /// No description provided for @transferErrorSame.
  ///
  /// In en, this message translates to:
  /// **'Pick two different accounts'**
  String get transferErrorSame;

  /// No description provided for @transferErrorReceived.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount that arrived'**
  String get transferErrorReceived;

  /// No description provided for @transferNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Add a second account to move money between them.'**
  String get transferNeedTwo;

  /// No description provided for @transferSaved.
  ///
  /// In en, this message translates to:
  /// **'Transfer saved · balances updated'**
  String get transferSaved;

  /// No description provided for @transferRowTitle.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String transferRowTitle(String from, String to);

  /// No description provided for @transferDeletedAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleted account'**
  String get transferDeletedAccount;

  /// No description provided for @transferDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete transfer'**
  String get transferDelete;

  /// No description provided for @transferDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'Removes it from both accounts, and its fee entry.'**
  String get transferDeleteNote;

  /// No description provided for @transferDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this transfer?'**
  String get transferDeleteTitle;

  /// No description provided for @transferDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Transfer deleted · balances recalculated'**
  String get transferDeletedToast;

  /// No description provided for @transferFeePart.
  ///
  /// In en, this message translates to:
  /// **'Part of the transfer {from} → {to}. Deleting this fee keeps the transfer.'**
  String transferFeePart(String from, String to);

  /// No description provided for @transferReceivedShort.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get transferReceivedShort;

  /// No description provided for @ledgerTransfers.
  ///
  /// In en, this message translates to:
  /// **'TRANSFERS'**
  String get ledgerTransfers;

  /// No description provided for @historyTransferCreated.
  ///
  /// In en, this message translates to:
  /// **'Transfer created'**
  String get historyTransferCreated;

  /// No description provided for @historyTransferUpdated.
  ///
  /// In en, this message translates to:
  /// **'Transfer updated'**
  String get historyTransferUpdated;

  /// No description provided for @importLooksTransferTo.
  ///
  /// In en, this message translates to:
  /// **'Looks like a transfer to {account}'**
  String importLooksTransferTo(String account);

  /// No description provided for @importLooksTransferFrom.
  ///
  /// In en, this message translates to:
  /// **'Looks like a transfer from {account}'**
  String importLooksTransferFrom(String account);

  /// No description provided for @importMakeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Make transfer'**
  String get importMakeTransfer;

  /// No description provided for @importWillTransfer.
  ///
  /// In en, this message translates to:
  /// **'Will be saved as a transfer · not income or spending'**
  String get importWillTransfer;

  /// No description provided for @importUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get importUndo;

  /// No description provided for @importAsTransfers.
  ///
  /// In en, this message translates to:
  /// **'As transfers'**
  String get importAsTransfers;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @tagAdd.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get tagAdd;

  /// No description provided for @tagSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search or create a tag'**
  String get tagSearchHint;

  /// No description provided for @tagCreate.
  ///
  /// In en, this message translates to:
  /// **'Create #{tag}'**
  String tagCreate(String tag);

  /// No description provided for @tagUsedBefore.
  ///
  /// In en, this message translates to:
  /// **'Used before'**
  String get tagUsedBefore;

  /// No description provided for @tagNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No tags yet. Type one above, like #wedding or #japan-trip.'**
  String get tagNoneYet;

  /// No description provided for @tagRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove #{tag}'**
  String tagRemove(String tag);

  /// No description provided for @tagsHint.
  ///
  /// In en, this message translates to:
  /// **'A tag says what money was for, across any account. Renaming updates every entry; merging moves entries into another tag.'**
  String get tagsHint;

  /// No description provided for @tagsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tags yet. Add one here or from the entry form — try #wedding or #japan-trip.'**
  String get tagsEmpty;

  /// No description provided for @tagNew.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get tagNew;

  /// No description provided for @tagOpenSummary.
  ///
  /// In en, this message translates to:
  /// **'Open #{tag}'**
  String tagOpenSummary(String tag);

  /// No description provided for @tagMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge #{tag}'**
  String tagMerge(String tag);

  /// No description provided for @tagDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete #{tag}'**
  String tagDeleteAction(String tag);

  /// No description provided for @tagMergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge #{tag} into…'**
  String tagMergeTitle(String tag);

  /// No description provided for @tagMergeBody.
  ///
  /// In en, this message translates to:
  /// **'Entries tagged #{tag} move to the tag you pick, and #{tag} is removed.'**
  String tagMergeBody(String tag);

  /// No description provided for @tagMerged.
  ///
  /// In en, this message translates to:
  /// **'#{from} merged into #{to}'**
  String tagMerged(String from, String to);

  /// No description provided for @tagRenamed.
  ///
  /// In en, this message translates to:
  /// **'Renamed to #{tag}'**
  String tagRenamed(String tag);

  /// No description provided for @tagDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete #{tag}?'**
  String tagDeleteTitle(String tag);

  /// No description provided for @tagDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries use it.} =1{It is removed from 1 entry; the entry stays.} other{It is removed from {count} entries; the entries stay.}}'**
  String tagDeleteBody(int count);

  /// No description provided for @tagDeleted.
  ///
  /// In en, this message translates to:
  /// **'#{tag} deleted'**
  String tagDeleted(String tag);

  /// No description provided for @tagSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get tagSpent;

  /// No description provided for @tagReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get tagReceived;

  /// No description provided for @tagEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries use this tag yet.'**
  String get tagEmpty;

  /// No description provided for @tagRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename #{tag}'**
  String tagRenameTitle(String tag);

  /// No description provided for @importMarkLoads.
  ///
  /// In en, this message translates to:
  /// **'Mark {count} wallet top-ups as transfers to {account}'**
  String importMarkLoads(int count, String account);

  /// No description provided for @importLoadsMarked.
  ///
  /// In en, this message translates to:
  /// **'{count} top-ups marked as transfers to {account} — tap to undo'**
  String importLoadsMarked(int count, String account);

  /// No description provided for @importTagAll.
  ///
  /// In en, this message translates to:
  /// **'Tag all {count} rows…'**
  String importTagAll(int count);

  /// No description provided for @importTaggedAll.
  ///
  /// In en, this message translates to:
  /// **'All rows tagged {tags}'**
  String importTaggedAll(String tags);

  /// No description provided for @insightsTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get insightsTagsTitle;

  /// No description provided for @insightsTagsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tag entries (#wedding, #japan-trip) to see what each plan or event cost.'**
  String get insightsTagsEmpty;

  /// No description provided for @insightsTransfersNote.
  ///
  /// In en, this message translates to:
  /// **'Transfers between your accounts are left out.'**
  String get insightsTransfersNote;

  /// No description provided for @historyTags.
  ///
  /// In en, this message translates to:
  /// **'Tags updated'**
  String get historyTags;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Title, note, amount, reference'**
  String get searchHint;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchTip.
  ///
  /// In en, this message translates to:
  /// **'Searches every account. Try a shop name, a note, an amount like 5000, or a reference like NEFT-88213.'**
  String get searchTip;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String searchResults(int count);

  /// No description provided for @searchNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String searchNoneTitle(String query);

  /// No description provided for @searchNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing in any account matches. Check the spelling, or search an amount without commas.'**
  String get searchNoneBody;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @searchClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear recent searches'**
  String get searchClearRecent;

  /// No description provided for @feedFilterAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get feedFilterAccount;

  /// No description provided for @feedFilterAccountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get feedFilterAccountType;

  /// No description provided for @feedFilterKind.
  ///
  /// In en, this message translates to:
  /// **'In / out'**
  String get feedFilterKind;

  /// No description provided for @feedAllAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get feedAllAccounts;

  /// No description provided for @feedAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All account types'**
  String get feedAllTypes;

  /// No description provided for @feedAllTags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get feedAllTags;

  /// No description provided for @feedEverything.
  ///
  /// In en, this message translates to:
  /// **'In, out and transfers'**
  String get feedEverything;

  /// No description provided for @feedNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try another account or category, or clear the filters.'**
  String get feedNoMatchBody;

  /// No description provided for @entrySaveAnother.
  ///
  /// In en, this message translates to:
  /// **'Save & add another'**
  String get entrySaveAnother;

  /// No description provided for @entrySavedKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Saved · fields kept for the next one'**
  String get entrySavedKeepGoing;

  /// No description provided for @templateStar.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get templateStar;

  /// No description provided for @templateStarHint.
  ///
  /// In en, this message translates to:
  /// **'Save as a template'**
  String get templateStarHint;

  /// No description provided for @templateSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved as template · {title} · {amount}'**
  String templateSaved(String title, String amount);

  /// No description provided for @templateNeedsFields.
  ///
  /// In en, this message translates to:
  /// **'Add an amount and a title first'**
  String get templateNeedsFields;

  /// No description provided for @templates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get templates;

  /// No description provided for @templatesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap ★ on the entry form to save an entry you repeat. Templates appear at the top of the form, one tap to fill.'**
  String get templatesHint;

  /// No description provided for @templatesManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get templatesManage;

  /// No description provided for @templateUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get templateUse;

  /// No description provided for @templateDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete template {title}'**
  String templateDelete(String title);

  /// No description provided for @templateDeleted.
  ///
  /// In en, this message translates to:
  /// **'Template deleted'**
  String get templateDeleted;

  /// No description provided for @templatesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No templates yet'**
  String get templatesEmptyTitle;

  /// No description provided for @templatesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Fill in an entry like “Momo · Rs 450 · Cafe · Cash” and tap ★ to keep it.'**
  String get templatesEmptyBody;

  /// No description provided for @templatesNewCashOut.
  ///
  /// In en, this message translates to:
  /// **'New cash out'**
  String get templatesNewCashOut;

  /// No description provided for @entrySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Use “{title}”'**
  String entrySuggestion(String title);

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupTitle;

  /// No description provided for @backupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get backupLast;

  /// No description provided for @backupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get backupCreate;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get backupRestore;

  /// No description provided for @backupIncludes.
  ///
  /// In en, this message translates to:
  /// **'Backups include accounts, entries, tags, templates, goals and splits. Keep a copy off this phone — Drive, email or a computer.'**
  String get backupIncludes;

  /// No description provided for @restoreMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge (skip duplicates)'**
  String get restoreMerge;

  /// No description provided for @restoreMergeBody.
  ///
  /// In en, this message translates to:
  /// **'Adds what is missing. Entries already on this phone stay, duplicates are skipped.'**
  String get restoreMergeBody;

  /// No description provided for @restoreReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace everything'**
  String get restoreReplace;

  /// No description provided for @restoreReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'Deletes all data on this phone, then restores the file.'**
  String get restoreReplaceBody;

  /// No description provided for @restoreReplaceWarnTitle.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone'**
  String get restoreReplaceWarnTitle;

  /// No description provided for @restoreReplaceWarnBody.
  ///
  /// In en, this message translates to:
  /// **'Everything on this phone will be deleted and replaced by the backup.'**
  String get restoreReplaceWarnBody;

  /// No description provided for @restoreUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I understand. Delete and replace my data.'**
  String get restoreUnderstand;

  /// No description provided for @restoreRunning.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get restoreRunning;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Restore complete'**
  String get restoreDone;

  /// No description provided for @restoreContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get restoreContinue;

  /// No description provided for @backupNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Your data lives only on this phone. A backup takes 5 seconds.'**
  String get backupNudgeBody;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @restoreFileHas.
  ///
  /// In en, this message translates to:
  /// **'What\'s in this file'**
  String get restoreFileHas;

  /// No description provided for @restoreHow.
  ///
  /// In en, this message translates to:
  /// **'How should we restore?'**
  String get restoreHow;

  /// No description provided for @restoreRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get restoreRecommended;

  /// No description provided for @restoreGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get restoreGoHome;

  /// No description provided for @restoreTryOther.
  ///
  /// In en, this message translates to:
  /// **'Pick another file'**
  String get restoreTryOther;

  /// No description provided for @restoreRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get restoreRange;

  /// No description provided for @restoreCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get restoreCreated;

  /// No description provided for @restoreVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get restoreVersion;

  /// No description provided for @restoreErrWrongTitle.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a Paisa Flow backup'**
  String get restoreErrWrongTitle;

  /// No description provided for @restoreErrWrongBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a file named like “Paisa Flow 2026-10-11.pfbak”, made in Settings → Backup & restore. To add a bank statement, use Import on an account instead.'**
  String get restoreErrWrongBody;

  /// No description provided for @restoreErrBadTitle.
  ///
  /// In en, this message translates to:
  /// **'This backup is damaged'**
  String get restoreErrBadTitle;

  /// No description provided for @restoreErrBadBody.
  ///
  /// In en, this message translates to:
  /// **'The file ends early, so nothing was restored. Try another copy of the backup.'**
  String get restoreErrBadBody;

  /// No description provided for @restoreErrNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Made with a newer version'**
  String get restoreErrNewTitle;

  /// No description provided for @restoreUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Your data on this phone was not changed.'**
  String get restoreUnchanged;

  /// No description provided for @backupProtect.
  ///
  /// In en, this message translates to:
  /// **'Protect with password (recommended)'**
  String get backupProtect;

  /// No description provided for @backupProtectBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone who gets the file would need this password to restore it.'**
  String get backupProtectBody;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPassword;

  /// No description provided for @backupPasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'Type it again'**
  String get backupPasswordAgain;

  /// No description provided for @backupPasswordLost.
  ///
  /// In en, this message translates to:
  /// **'A forgotten password can’t be recovered — not by us, not by anyone. Write it down somewhere safe.'**
  String get backupPasswordLost;

  /// No description provided for @backupNoPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Without a password, the backup is hidden but not truly secure'**
  String get backupNoPasswordTitle;

  /// No description provided for @backupNoPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'The file is encrypted so other apps can’t read it, but anyone with Paisa Flow could restore it.'**
  String get backupNoPasswordBody;

  /// No description provided for @backupEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Backups are compressed and always encrypted. They can only be opened in Paisa Flow.'**
  String get backupEncrypted;

  /// No description provided for @backupPasswordsMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get backupPasswordsMatch;

  /// No description provided for @restoreLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This backup is password-protected'**
  String get restoreLockedTitle;

  /// No description provided for @restoreLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the password you set when you made it.'**
  String get restoreLockedBody;

  /// No description provided for @restoreWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. Check caps and try again.'**
  String get restoreWrongPassword;

  /// No description provided for @restoreUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock backup'**
  String get restoreUnlock;

  /// No description provided for @restoreForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot it? Passwords can’t be recovered — try a different backup file.'**
  String get restoreForgotPassword;

  /// No description provided for @backupOnPhone.
  ///
  /// In en, this message translates to:
  /// **'On this phone now'**
  String get backupOnPhone;

  /// No description provided for @restoreKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'Keep Paisa Flow open. This takes a few seconds.'**
  String get restoreKeepOpen;

  /// No description provided for @restoreNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Go back and pick Merge — it never deletes anything.'**
  String get restoreNotSure;

  /// No description provided for @backupNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'No backup in {days} days'**
  String backupNudgeTitle(int days);

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get backupNever;

  /// No description provided for @backupDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{Yesterday} other{{days} days ago}}'**
  String backupDaysAgo(int days);

  /// No description provided for @tagCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tag} other{{count} tags}}'**
  String tagCount(int count);

  /// No description provided for @backupCreateProtected.
  ///
  /// In en, this message translates to:
  /// **'Create protected backup'**
  String get backupCreateProtected;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved · {file}'**
  String backupSaved(String file);

  /// No description provided for @backupSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the backup: {error}'**
  String backupSaveFailed(String error);

  /// No description provided for @backupPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters'**
  String get backupPasswordTooShort;

  /// No description provided for @backupPasswordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The passwords don’t match'**
  String get backupPasswordsDiffer;

  /// No description provided for @backupStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get backupStrengthWeak;

  /// No description provided for @backupStrengthOkay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get backupStrengthOkay;

  /// No description provided for @backupStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get backupStrengthStrong;

  /// No description provided for @backupShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get backupShowPassword;

  /// No description provided for @backupHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get backupHidePassword;

  /// No description provided for @restoreErrNewBody.
  ///
  /// In en, this message translates to:
  /// **'This backup is from Paisa Flow {version}. Update the app from Play Store, then restore again.'**
  String restoreErrNewBody(String version);

  /// No description provided for @restoreMergeStat.
  ///
  /// In en, this message translates to:
  /// **'Adds {added} · {existing} already here'**
  String restoreMergeStat(String added, String existing);

  /// No description provided for @restoreReplaceStat.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing on this phone is deleted} =1{1 entry on this phone will be deleted} other{{count} entries on this phone will be deleted}}'**
  String restoreReplaceStat(int count);

  /// No description provided for @restoreDoneMerge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Everything in the backup was already here. Nothing was removed.} =1{1 entry added. Nothing on this phone was removed.} other{{count} entries added. Nothing on this phone was removed.}}'**
  String restoreDoneMerge(int count);

  /// No description provided for @restoreDoneReplace.
  ///
  /// In en, this message translates to:
  /// **'Your data now matches the backup from {date}.'**
  String restoreDoneReplace(String date);

  /// No description provided for @restoreStepCheck.
  ///
  /// In en, this message translates to:
  /// **'Checking the file'**
  String get restoreStepCheck;

  /// No description provided for @restoreStepData.
  ///
  /// In en, this message translates to:
  /// **'Restoring accounts and entries'**
  String get restoreStepData;

  /// No description provided for @restoreStepBalances.
  ///
  /// In en, this message translates to:
  /// **'Recalculating balances'**
  String get restoreStepBalances;

  /// No description provided for @restoreReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the backup…'**
  String get restoreReading;

  /// No description provided for @restoreAccountsLabel.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get restoreAccountsLabel;

  /// No description provided for @restoreEntriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get restoreEntriesLabel;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get lockTitle;

  /// No description provided for @lockSetPin.
  ///
  /// In en, this message translates to:
  /// **'Set a 4-digit PIN'**
  String get lockSetPin;

  /// No description provided for @lockEnterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get lockEnterPin;

  /// No description provided for @lockConfirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get lockConfirmPin;

  /// No description provided for @lockBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint or face'**
  String get lockBiometrics;

  /// No description provided for @lockAfterLabel.
  ///
  /// In en, this message translates to:
  /// **'Lock when the app is in the background'**
  String get lockAfterLabel;

  /// No description provided for @lockImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockImmediately;

  /// No description provided for @lockAfter1.
  ///
  /// In en, this message translates to:
  /// **'After 1 minute'**
  String get lockAfter1;

  /// No description provided for @lockAfter5.
  ///
  /// In en, this message translates to:
  /// **'After 5 minutes'**
  String get lockAfter5;

  /// No description provided for @lockChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get lockChangePin;

  /// No description provided for @lockTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off app lock'**
  String get lockTurnOff;

  /// No description provided for @lockNoRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'There is no PIN recovery'**
  String get lockNoRecoveryTitle;

  /// No description provided for @lockNoRecoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Your data lives only on this phone. If you forget your PIN you must reinstall Paisa Flow, and only a backup can bring your data back.'**
  String get lockNoRecoveryBody;

  /// No description provided for @lockIntro.
  ///
  /// In en, this message translates to:
  /// **'Keep your accounts private with a PIN, fingerprint or face.'**
  String get lockIntro;

  /// No description provided for @lockOn.
  ///
  /// In en, this message translates to:
  /// **'App lock is on'**
  String get lockOn;

  /// No description provided for @lockPinsDiffer.
  ///
  /// In en, this message translates to:
  /// **'PINs don\'t match. Try again.'**
  String get lockPinsDiffer;

  /// No description provided for @lockForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get lockForgot;

  /// No description provided for @lockGoToBackup.
  ///
  /// In en, this message translates to:
  /// **'Go to Backup & restore'**
  String get lockGoToBackup;

  /// No description provided for @lockFeaturePin.
  ///
  /// In en, this message translates to:
  /// **'4-digit PIN'**
  String get lockFeaturePin;

  /// No description provided for @lockFeatureBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face unlock'**
  String get lockFeatureBiometrics;

  /// No description provided for @lockFeatureSwitcher.
  ///
  /// In en, this message translates to:
  /// **'Hidden in the app switcher'**
  String get lockFeatureSwitcher;

  /// No description provided for @lockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get lockNow;

  /// No description provided for @lockOffNeedsPin.
  ///
  /// In en, this message translates to:
  /// **'There is no PIN recovery. Turning the lock off needs your PIN.'**
  String get lockOffNeedsPin;

  /// No description provided for @lockWrongPin.
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{Wrong PIN · 1 attempt left} other{Wrong PIN · {left} attempts left}}'**
  String lockWrongPin(int left);

  /// No description provided for @lockTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts · Try again in {seconds}s'**
  String lockTooMany(int seconds);

  /// No description provided for @lockStep.
  ///
  /// In en, this message translates to:
  /// **'STEP {step} OF 2'**
  String lockStep(int step);

  /// No description provided for @lockNewPin.
  ///
  /// In en, this message translates to:
  /// **'Enter a new PIN'**
  String get lockNewPin;

  /// No description provided for @lockCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get lockCurrentPin;

  /// No description provided for @lockOnToast.
  ///
  /// In en, this message translates to:
  /// **'App lock is on'**
  String get lockOnToast;

  /// No description provided for @lockOffToast.
  ///
  /// In en, this message translates to:
  /// **'App lock turned off'**
  String get lockOffToast;

  /// No description provided for @lockChangedToast.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get lockChangedToast;

  /// No description provided for @lockBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Paisa Flow'**
  String get lockBiometricReason;

  /// No description provided for @lockUseBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face'**
  String get lockUseBiometrics;

  /// No description provided for @lockDeleteDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get lockDeleteDigit;

  /// No description provided for @lockStatus.
  ///
  /// In en, this message translates to:
  /// **'{method} · {after}'**
  String lockStatus(String method, String after);

  /// No description provided for @lockMethodPin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get lockMethodPin;

  /// No description provided for @lockMethodPinBio.
  ///
  /// In en, this message translates to:
  /// **'PIN and fingerprint or face'**
  String get lockMethodPinBio;

  /// No description provided for @lockHidden.
  ///
  /// In en, this message translates to:
  /// **'Content hidden'**
  String get lockHidden;

  /// No description provided for @settingsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsOn;

  /// No description provided for @settingsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsOff;

  /// No description provided for @emiTotalInterest.
  ///
  /// In en, this message translates to:
  /// **'Total interest'**
  String get emiTotalInterest;

  /// No description provided for @emiTotalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total payable'**
  String get emiTotalPayable;

  /// No description provided for @emiNote.
  ///
  /// In en, this message translates to:
  /// **'Estimate using the reducing-balance method. Your bank’s figure may differ slightly because of processing fees and rounding.'**
  String get emiNote;

  /// No description provided for @repeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatLabel;

  /// No description provided for @repeatConfirmEach.
  ///
  /// In en, this message translates to:
  /// **'You’ll be asked to confirm each one'**
  String get repeatConfirmEach;

  /// No description provided for @repeatNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatNever;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get repeatMonthly;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get repeatYearly;

  /// No description provided for @repeatSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved · repeats {when}'**
  String repeatSaved(String when);

  /// No description provided for @repeatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeating entries'**
  String get repeatingTitle;

  /// No description provided for @repeatingHint.
  ///
  /// In en, this message translates to:
  /// **'These are never added on their own. When one is due, Paisa Flow asks you to confirm it.'**
  String get repeatingHint;

  /// No description provided for @repeatingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing repeats yet. Pick Repeat on the entry form, or set up a loan EMI.'**
  String get repeatingEmpty;

  /// No description provided for @repeatingNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String repeatingNext(String date);

  /// No description provided for @repeatingStop.
  ///
  /// In en, this message translates to:
  /// **'Stop repeating {title}'**
  String repeatingStop(String title);

  /// No description provided for @repeatingStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped repeating'**
  String get repeatingStopped;

  /// No description provided for @dueTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry is due} other{{count} entries are due}}'**
  String dueTitle(int count);

  /// No description provided for @dueBody.
  ///
  /// In en, this message translates to:
  /// **'Ticked ones will be added. Untick anything you didn’t pay.'**
  String get dueBody;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Due yesterday} other{Due {days} days ago}}'**
  String dueDaysAgo(int days);

  /// No description provided for @dueAdd.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add nothing} =1{Add 1 entry} other{Add {count} entries}}'**
  String dueAdd(int count);

  /// No description provided for @dueSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip these'**
  String get dueSkip;

  /// No description provided for @dueLater.
  ///
  /// In en, this message translates to:
  /// **'Ask me later'**
  String get dueLater;

  /// No description provided for @dueAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Skipped · they come back next time} =1{1 entry added} other{{count} entries added}}'**
  String dueAdded(int count);

  /// No description provided for @dueEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit {title} before adding'**
  String dueEdit(String title);

  /// No description provided for @dueTick.
  ///
  /// In en, this message translates to:
  /// **'Add {title}'**
  String dueTick(String title);

  /// No description provided for @emiMonth.
  ///
  /// In en, this message translates to:
  /// **'MONTH'**
  String get emiMonth;

  /// No description provided for @emiPrincipalCol.
  ///
  /// In en, this message translates to:
  /// **'PRINCIPAL'**
  String get emiPrincipalCol;

  /// No description provided for @emiInterestCol.
  ///
  /// In en, this message translates to:
  /// **'INTEREST'**
  String get emiInterestCol;

  /// No description provided for @emiBalanceCol.
  ///
  /// In en, this message translates to:
  /// **'BALANCE'**
  String get emiBalanceCol;

  /// No description provided for @historyRepeated.
  ///
  /// In en, this message translates to:
  /// **'Added from a repeating entry'**
  String get historyRepeated;

  /// No description provided for @insightsCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get insightsCustomize;

  /// No description provided for @chartFlow.
  ///
  /// In en, this message translates to:
  /// **'Flow'**
  String get chartFlow;

  /// No description provided for @chartCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get chartCalendar;

  /// No description provided for @chartPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get chartPace;

  /// No description provided for @chartShowList.
  ///
  /// In en, this message translates to:
  /// **'Show as a list'**
  String get chartShowList;

  /// No description provided for @chartShowChart.
  ///
  /// In en, this message translates to:
  /// **'Show as a chart'**
  String get chartShowChart;

  /// No description provided for @chartsRule.
  ///
  /// In en, this message translates to:
  /// **'One currency per chart. Transfers, opening balances and value updates are left out.'**
  String get chartsRule;

  /// No description provided for @flowTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} flow'**
  String flowTitle(String month);

  /// No description provided for @flowSub.
  ///
  /// In en, this message translates to:
  /// **'{income} in · {spent} out'**
  String flowSub(String income, String spent);

  /// No description provided for @flowSaved.
  ///
  /// In en, this message translates to:
  /// **'You kept {amount} · {percent}% of what came in'**
  String flowSaved(String amount, int percent);

  /// No description provided for @flowOver.
  ///
  /// In en, this message translates to:
  /// **'You spent {amount} more than came in, from your balance'**
  String flowOver(String amount);

  /// No description provided for @flowEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing came in or went out in {month}.'**
  String flowEmpty(String month);

  /// No description provided for @flowIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get flowIncome;

  /// No description provided for @flowSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get flowSpending;

  /// No description provided for @flowSavedNode.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get flowSavedNode;

  /// No description provided for @flowFromBalance.
  ///
  /// In en, this message translates to:
  /// **'From balance'**
  String get flowFromBalance;

  /// No description provided for @flowOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get flowOthers;

  /// No description provided for @paceTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending pace'**
  String get paceTitle;

  /// No description provided for @paceSpentBy.
  ///
  /// In en, this message translates to:
  /// **'Spent by {date}'**
  String paceSpentBy(String date);

  /// No description provided for @paceProjected.
  ///
  /// In en, this message translates to:
  /// **'On track for {amount} this month'**
  String paceProjected(String amount);

  /// No description provided for @paceThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get paceThisMonth;

  /// No description provided for @paceLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get paceLastMonth;

  /// No description provided for @paceProjection.
  ///
  /// In en, this message translates to:
  /// **'Projection'**
  String get paceProjection;

  /// No description provided for @paceBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get paceBudget;

  /// No description provided for @paceMore.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than by this day last month'**
  String paceMore(String amount);

  /// No description provided for @paceLess.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than by this day last month'**
  String paceLess(String amount);

  /// No description provided for @paceSame.
  ///
  /// In en, this message translates to:
  /// **'About the same as last month by this day'**
  String get paceSame;

  /// No description provided for @paceNoBudget.
  ///
  /// In en, this message translates to:
  /// **'No budget set yet. Budgets are coming soon.'**
  String get paceNoBudget;

  /// No description provided for @paceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No spending in {month} or the month before.'**
  String paceEmpty(String month);

  /// No description provided for @paceDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get paceDay;

  /// No description provided for @calListTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} by day'**
  String calListTitle(String month);

  /// No description provided for @boxesTap.
  ///
  /// In en, this message translates to:
  /// **'Tap a box to see that category'**
  String get boxesTap;

  /// No description provided for @placesTitle.
  ///
  /// In en, this message translates to:
  /// **'Top places'**
  String get placesTitle;

  /// No description provided for @placesSub.
  ///
  /// In en, this message translates to:
  /// **'Where you spent most in {month}'**
  String placesSub(String month);

  /// No description provided for @placesMeta.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{count} payments}} · {category}'**
  String placesMeta(int count, String category);

  /// No description provided for @placesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No spending in {month} yet.'**
  String placesEmpty(String month);

  /// No description provided for @layoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize Insights'**
  String get layoutTitle;

  /// No description provided for @layoutIntro.
  ///
  /// In en, this message translates to:
  /// **'Reorder the cards with the arrows and hide any you don’t need.'**
  String get layoutIntro;

  /// No description provided for @layoutPinned.
  ///
  /// In en, this message translates to:
  /// **'Account and month always stay on top'**
  String get layoutPinned;

  /// No description provided for @layoutReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get layoutReset;

  /// No description provided for @layoutHidden.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card hidden · Customize} other{{count} cards hidden · Customize}}'**
  String layoutHidden(int count);

  /// No description provided for @layoutAllHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'All cards are hidden'**
  String get layoutAllHiddenTitle;

  /// No description provided for @layoutAllHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'Turn some back on in Customize.'**
  String get layoutAllHiddenBody;

  /// No description provided for @layoutUp.
  ///
  /// In en, this message translates to:
  /// **'Move {card} up'**
  String layoutUp(String card);

  /// No description provided for @layoutDown.
  ///
  /// In en, this message translates to:
  /// **'Move {card} down'**
  String layoutDown(String card);

  /// No description provided for @layoutShow.
  ///
  /// In en, this message translates to:
  /// **'Show {card}'**
  String layoutShow(String card);

  /// No description provided for @cardCharts.
  ///
  /// In en, this message translates to:
  /// **'Flow, calendar and pace'**
  String get cardCharts;

  /// No description provided for @cardTrends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get cardTrends;

  /// No description provided for @cardModes.
  ///
  /// In en, this message translates to:
  /// **'By payment mode'**
  String get cardModes;

  /// No description provided for @catLast6.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get catLast6;

  /// No description provided for @catAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get catAverage;

  /// No description provided for @catMore.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than usual'**
  String catMore(String amount);

  /// No description provided for @catLess.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than usual'**
  String catLess(String amount);

  /// No description provided for @catUsual.
  ///
  /// In en, this message translates to:
  /// **'About usual'**
  String get catUsual;

  /// No description provided for @catEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries in {month}'**
  String catEntries(String month);

  /// No description provided for @catNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing spent on {category} in {month}.'**
  String catNone(String category, String month);

  /// No description provided for @budgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgetsTitle;

  /// No description provided for @budgetScope.
  ///
  /// In en, this message translates to:
  /// **'Budget for'**
  String get budgetScope;

  /// No description provided for @budgetScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All {currency} accounts'**
  String budgetScopeAll(String currency);

  /// No description provided for @budgetPeriod.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String budgetPeriod(String from, String to);

  /// No description provided for @budgetMonth.
  ///
  /// In en, this message translates to:
  /// **'{month} · resets on the 1st'**
  String budgetMonth(String month);

  /// No description provided for @budgetEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No budgets yet'**
  String get budgetEmptyTitle;

  /// No description provided for @budgetEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly limit for a category or for everything. You’ll see how much is left as you spend.'**
  String get budgetEmptyBody;

  /// No description provided for @budgetExample.
  ///
  /// In en, this message translates to:
  /// **'For example'**
  String get budgetExample;

  /// No description provided for @budgetFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a category budget'**
  String get budgetFirst;

  /// No description provided for @budgetAddOverall.
  ///
  /// In en, this message translates to:
  /// **'Set an overall budget'**
  String get budgetAddOverall;

  /// No description provided for @budgetOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall budget'**
  String get budgetOverall;

  /// No description provided for @budgetByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get budgetByCategory;

  /// No description provided for @budgetAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add a category budget'**
  String get budgetAddCategory;

  /// No description provided for @budgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetLeft(String amount);

  /// No description provided for @budgetOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String budgetOver(String amount);

  /// No description provided for @budgetOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String budgetOf(String spent, String limit);

  /// No description provided for @budgetAllOk.
  ///
  /// In en, this message translates to:
  /// **'Everything is within budget this month.'**
  String get budgetAllOk;

  /// No description provided for @budgetNear.
  ///
  /// In en, this message translates to:
  /// **'{category} is at {percent}% of its budget'**
  String budgetNear(String category, int percent);

  /// No description provided for @budgetOverNote.
  ///
  /// In en, this message translates to:
  /// **'{category} is {amount} over budget'**
  String budgetOverNote(String category, String amount);

  /// No description provided for @budgetRule.
  ///
  /// In en, this message translates to:
  /// **'One currency per budget, never converted. Transfers, opening balances and value updates never count. No notifications.'**
  String get budgetRule;

  /// No description provided for @budgetNoAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'No {currency} accounts'**
  String budgetNoAccountsTitle(String currency);

  /// No description provided for @budgetNoAccountsBody.
  ///
  /// In en, this message translates to:
  /// **'Budgets count spending in accounts of this currency. Add one, or pick another scope.'**
  String get budgetNoAccountsBody;

  /// No description provided for @budgetAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add an account'**
  String get budgetAddAccount;

  /// No description provided for @budgetOtherScope.
  ///
  /// In en, this message translates to:
  /// **'Pick another'**
  String get budgetOtherScope;

  /// No description provided for @budgetNew.
  ///
  /// In en, this message translates to:
  /// **'New budget'**
  String get budgetNew;

  /// No description provided for @budgetEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get budgetEdit;

  /// No description provided for @budgetCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'What it covers'**
  String get budgetCategoryLabel;

  /// No description provided for @budgetHas.
  ///
  /// In en, this message translates to:
  /// **'Has one'**
  String get budgetHas;

  /// No description provided for @budgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get budgetLimit;

  /// No description provided for @budgetErrAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a limit greater than zero'**
  String get budgetErrAmount;

  /// No description provided for @budgetHint.
  ///
  /// In en, this message translates to:
  /// **'You usually spend about {amount}'**
  String budgetHint(String amount);

  /// No description provided for @budgetHintSub.
  ///
  /// In en, this message translates to:
  /// **'Average of the last 3 months'**
  String get budgetHintSub;

  /// No description provided for @budgetUseIt.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get budgetUseIt;

  /// No description provided for @budgetSpentSoFar.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent so far this month'**
  String budgetSpentSoFar(String amount);

  /// No description provided for @budgetNoCarry.
  ///
  /// In en, this message translates to:
  /// **'Unused budget doesn’t carry over; each month starts fresh.'**
  String get budgetNoCarry;

  /// No description provided for @budgetSaved.
  ///
  /// In en, this message translates to:
  /// **'Budget saved'**
  String get budgetSaved;

  /// No description provided for @budgetDeleted.
  ///
  /// In en, this message translates to:
  /// **'Budget deleted'**
  String get budgetDeleted;

  /// No description provided for @budgetDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete budget'**
  String get budgetDelete;

  /// No description provided for @budgetBadgeOver.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get budgetBadgeOver;

  /// No description provided for @paceSetBudget.
  ///
  /// In en, this message translates to:
  /// **'Set a budget'**
  String get paceSetBudget;

  /// No description provided for @paceWithin.
  ///
  /// In en, this message translates to:
  /// **'Within budget · {amount} left'**
  String paceWithin(String amount);

  /// No description provided for @paceGoingOver.
  ///
  /// In en, this message translates to:
  /// **'At this pace you’ll go {amount} over budget'**
  String paceGoingOver(String amount);

  /// No description provided for @paceOverBudget.
  ///
  /// In en, this message translates to:
  /// **'{amount} over budget'**
  String paceOverBudget(String amount);

  /// No description provided for @paceNoBudgetSet.
  ///
  /// In en, this message translates to:
  /// **'No budget set for this scope.'**
  String get paceNoBudgetSet;

  /// No description provided for @catBudgetLine.
  ///
  /// In en, this message translates to:
  /// **'Budget {amount}'**
  String catBudgetLine(String amount);

  /// No description provided for @catNoBudget.
  ///
  /// In en, this message translates to:
  /// **'No budget for this category.'**
  String get catNoBudget;

  /// No description provided for @subJust.
  ///
  /// In en, this message translates to:
  /// **'Just {category}'**
  String subJust(String category);

  /// No description provided for @subNone.
  ///
  /// In en, this message translates to:
  /// **'{category} (no subcategory)'**
  String subNone(String category);

  /// No description provided for @subcategories.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get subcategories;

  /// No description provided for @subAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a subcategory'**
  String get subAdd;

  /// No description provided for @subTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get subTitle;

  /// No description provided for @subIntro.
  ///
  /// In en, this message translates to:
  /// **'Tap a category to manage its subcategories. Renaming updates every entry.'**
  String get subIntro;

  /// No description provided for @subCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No subcategories} =1{1 subcategory} other{{count} subcategories}}'**
  String subCount(int count);

  /// No description provided for @subNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No subcategories yet'**
  String get subNoneTitle;

  /// No description provided for @subNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Add one below, like Lunch or Groceries under Food.'**
  String get subNoneBody;

  /// No description provided for @subNewHint.
  ///
  /// In en, this message translates to:
  /// **'New subcategory under {category}'**
  String subNewHint(String category);

  /// No description provided for @subDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'Deleting a subcategory moves its entries up to {category}.'**
  String subDeleteNote(String category);

  /// No description provided for @subDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String subDeleteTitle(String name);

  /// No description provided for @subDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries use it.} =1{Its 1 entry moves up to {category}.} other{Its {count} entries move up to {category}.}}'**
  String subDeleteBody(int count, String category);

  /// No description provided for @subRename.
  ///
  /// In en, this message translates to:
  /// **'Rename {name}'**
  String subRename(String name);

  /// No description provided for @subMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move {name} up'**
  String subMoveUp(String name);

  /// No description provided for @subMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move {name} down'**
  String subMoveDown(String name);

  /// No description provided for @subAddFor.
  ///
  /// In en, this message translates to:
  /// **'Add a subcategory'**
  String get subAddFor;

  /// No description provided for @subPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick a subcategory'**
  String get subPickOne;

  /// No description provided for @subEntryUses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String subEntryUses(int count);

  /// No description provided for @subManageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get subManageCategories;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number like 1250 or 1250.50 (one decimal point, up to 2 decimals).'**
  String get amountInvalid;

  /// No description provided for @amountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Amounts can be up to {max}.'**
  String amountTooLarge(String max);

  /// No description provided for @planPaymentCreate.
  ///
  /// In en, this message translates to:
  /// **'Create monthly payment'**
  String get planPaymentCreate;

  /// No description provided for @planPaymentBody.
  ///
  /// In en, this message translates to:
  /// **'It waits in the due list each month. Nothing is recorded on its own.'**
  String get planPaymentBody;

  /// No description provided for @planPaymentNext.
  ///
  /// In en, this message translates to:
  /// **'Next payment {date}'**
  String planPaymentNext(String date);

  /// No description provided for @planPaymentMade.
  ///
  /// In en, this message translates to:
  /// **'Monthly payment created'**
  String get planPaymentMade;

  /// No description provided for @planPaymentStop.
  ///
  /// In en, this message translates to:
  /// **'Stop payment'**
  String get planPaymentStop;

  /// No description provided for @planPaymentStopped.
  ///
  /// In en, this message translates to:
  /// **'Monthly payment stopped'**
  String get planPaymentStopped;

  /// No description provided for @planPaymentNoFrom.
  ///
  /// In en, this message translates to:
  /// **'Choose an account to pay from first.'**
  String get planPaymentNoFrom;

  /// No description provided for @planMatureNote.
  ///
  /// In en, this message translates to:
  /// **'This plan has reached the end of its term.'**
  String get planMatureNote;

  /// No description provided for @planMatureRecord.
  ///
  /// In en, this message translates to:
  /// **'Record maturity'**
  String get planMatureRecord;

  /// No description provided for @planMaturityReceived.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get planMaturityReceived;

  /// No description provided for @planMaturityMove.
  ///
  /// In en, this message translates to:
  /// **'Move it to'**
  String get planMaturityMove;

  /// No description provided for @planMaturityStay.
  ///
  /// In en, this message translates to:
  /// **'Leave it here'**
  String get planMaturityStay;

  /// No description provided for @planMaturityInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest {amount}'**
  String planMaturityInterest(String amount);

  /// No description provided for @planMaturityDone.
  ///
  /// In en, this message translates to:
  /// **'Maturity recorded'**
  String get planMaturityDone;

  /// No description provided for @planPaidOffNote.
  ///
  /// In en, this message translates to:
  /// **'Paid off — nothing is owed on this loan.'**
  String get planPaidOffNote;

  /// No description provided for @planScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment schedule'**
  String get planScheduleTitle;

  /// No description provided for @cardCommitments.
  ///
  /// In en, this message translates to:
  /// **'Commitments'**
  String get cardCommitments;

  /// No description provided for @commitTitle.
  ///
  /// In en, this message translates to:
  /// **'Already committed each month'**
  String get commitTitle;

  /// No description provided for @commitTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get commitTotalLabel;

  /// No description provided for @commitShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {month}\'s income'**
  String commitShare(String percent, String month);

  /// No description provided for @commitNoIncome.
  ///
  /// In en, this message translates to:
  /// **'No income recorded this month to measure it against.'**
  String get commitNoIncome;

  /// No description provided for @commitHigh.
  ///
  /// In en, this message translates to:
  /// **'Over half of your income is already spoken for.'**
  String get commitHigh;

  /// No description provided for @commitPaused.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 paused plan not counted} other{{count} paused plans not counted}}'**
  String commitPaused(int count);

  /// No description provided for @commitMetaDay.
  ///
  /// In en, this message translates to:
  /// **'{kind} · day {day}'**
  String commitMetaDay(String kind, String day);

  /// No description provided for @commitMetaShare.
  ///
  /// In en, this message translates to:
  /// **'Monthly share of {amount}'**
  String commitMetaShare(String amount);

  /// No description provided for @commitNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing committed yet'**
  String get commitNoneTitle;

  /// No description provided for @commitNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Plans and repeating entries show here, so you can see what leaves each month before you spend it.'**
  String get commitNoneBody;

  /// No description provided for @commitNoneAction.
  ///
  /// In en, this message translates to:
  /// **'See accounts'**
  String get commitNoneAction;

  /// No description provided for @planEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String planEndsOn(String date);

  /// No description provided for @planRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this plan from the account? The entries it recorded stay.'**
  String get planRemoveConfirm;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'What you typed here will be lost.'**
  String get discardBody;

  /// No description provided for @discardKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get discardKeep;

  /// No description provided for @discardLeave.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardLeave;

  /// No description provided for @owedShort.
  ///
  /// In en, this message translates to:
  /// **'Owed {amount}'**
  String owedShort(String amount);

  /// No description provided for @reportExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get reportExportCsv;

  /// No description provided for @reportExportCsvNote.
  ///
  /// In en, this message translates to:
  /// **'CSV opens in any spreadsheet, and this app reads it back.'**
  String get reportExportCsvNote;

  /// No description provided for @settingsImportApp.
  ///
  /// In en, this message translates to:
  /// **'Import from another app'**
  String get settingsImportApp;

  /// No description provided for @mmTitle.
  ///
  /// In en, this message translates to:
  /// **'Money Manager backup'**
  String get mmTitle;

  /// No description provided for @mmBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the .mmbak file Money Manager saved. Its accounts, categories and entries are read here — nothing is saved until you say so.'**
  String get mmBody;

  /// No description provided for @mmChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup'**
  String get mmChooseFile;

  /// No description provided for @mmReading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get mmReading;

  /// No description provided for @mmUnreadable.
  ///
  /// In en, this message translates to:
  /// **'{file} couldn’t be read as a Money Manager backup ({reason}).'**
  String mmUnreadable(String file, String reason);

  /// No description provided for @mmAccountsFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account in the backup} other{{count} accounts in the backup}}'**
  String mmAccountsFound(int count);

  /// No description provided for @mmNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get mmNewAccount;

  /// No description provided for @mmSkipAccount.
  ///
  /// In en, this message translates to:
  /// **'Leave this one out'**
  String get mmSkipAccount;

  /// No description provided for @mmWillAdd.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to add} =1{1 entry will be added} other{{count} entries will be added}}'**
  String mmWillAdd(int count);

  /// No description provided for @mmAlreadyHere.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry is already here} other{{count} entries are already here}}'**
  String mmAlreadyHere(int count);

  /// No description provided for @mmLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry is in an account you left out} other{{count} entries are in accounts you left out}}'**
  String mmLeftOut(int count);

  /// No description provided for @mmImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get mmImport;

  /// No description provided for @mmImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry imported} other{{count} entries imported}}'**
  String mmImported(int count);

  /// No description provided for @mmSample.
  ///
  /// In en, this message translates to:
  /// **'A few of them, so you can check they read right:'**
  String get mmSample;

  /// No description provided for @lending.
  ///
  /// In en, this message translates to:
  /// **'Lending'**
  String get lending;

  /// No description provided for @lendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Lent & borrowed'**
  String get lendingTitle;

  /// No description provided for @lendingNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing out on loan'**
  String get lendingNoneTitle;

  /// No description provided for @lendingNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Money you lend a friend, or borrow from one, is not a bill to split — it is yours to get back. Keep it here and the app will remember who, how much, and by when.'**
  String get lendingNoneBody;

  /// No description provided for @lendingNew.
  ///
  /// In en, this message translates to:
  /// **'Lend or borrow'**
  String get lendingNew;

  /// No description provided for @lendingLent.
  ///
  /// In en, this message translates to:
  /// **'I lent'**
  String get lendingLent;

  /// No description provided for @lendingBorrowed.
  ///
  /// In en, this message translates to:
  /// **'I borrowed'**
  String get lendingBorrowed;

  /// No description provided for @lendingLentTo.
  ///
  /// In en, this message translates to:
  /// **'Lent to {name}'**
  String lendingLentTo(String name);

  /// No description provided for @lendingBorrowedFrom.
  ///
  /// In en, this message translates to:
  /// **'Borrowed from {name}'**
  String lendingBorrowedFrom(String name);

  /// No description provided for @lendingWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get lendingWho;

  /// No description provided for @lendingWhoRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose who this is with.'**
  String get lendingWhoRequired;

  /// No description provided for @lendingAmount.
  ///
  /// In en, this message translates to:
  /// **'How much'**
  String get lendingAmount;

  /// No description provided for @lendingAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get lendingAmountRequired;

  /// No description provided for @lendingWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get lendingWhen;

  /// No description provided for @lendingDue.
  ///
  /// In en, this message translates to:
  /// **'Due back'**
  String get lendingDue;

  /// No description provided for @lendingNoDue.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get lendingNoDue;

  /// No description provided for @lendingClearDue.
  ///
  /// In en, this message translates to:
  /// **'Clear the date'**
  String get lendingClearDue;

  /// No description provided for @lendingNote.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get lendingNote;

  /// No description provided for @lendingNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Hospital bill, scooter repair…'**
  String get lendingNoteHint;

  /// No description provided for @lendingSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get lendingSave;

  /// No description provided for @lendingSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get lendingSavedToast;

  /// No description provided for @lendingOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Still out'**
  String get lendingOutstanding;

  /// No description provided for @lendingOf.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String lendingOf(String total);

  /// No description provided for @lendingRepaidSoFar.
  ///
  /// In en, this message translates to:
  /// **'{amount} back so far'**
  String lendingRepaidSoFar(String amount);

  /// No description provided for @lendingSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get lendingSettled;

  /// No description provided for @lendingWrittenOff.
  ///
  /// In en, this message translates to:
  /// **'Written off'**
  String get lendingWrittenOff;

  /// No description provided for @lendingOverdue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day late} other{{days} days late}}'**
  String lendingOverdue(int days);

  /// No description provided for @lendingDueIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Due today} =1{Due tomorrow} other{Due in {days} days}}'**
  String lendingDueIn(int days);

  /// No description provided for @lendingDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String lendingDueOn(String date);

  /// No description provided for @lendingRecordRepayment.
  ///
  /// In en, this message translates to:
  /// **'Record a repayment'**
  String get lendingRecordRepayment;

  /// No description provided for @lendingRepaymentFrom.
  ///
  /// In en, this message translates to:
  /// **'{name} pays you back'**
  String lendingRepaymentFrom(String name);

  /// No description provided for @lendingRepaymentTo.
  ///
  /// In en, this message translates to:
  /// **'You pay {name} back'**
  String lendingRepaymentTo(String name);

  /// No description provided for @lendingRepayAll.
  ///
  /// In en, this message translates to:
  /// **'All of it · {amount}'**
  String lendingRepayAll(String amount);

  /// No description provided for @lendingRepayments.
  ///
  /// In en, this message translates to:
  /// **'Paid back'**
  String get lendingRepayments;

  /// No description provided for @lendingRepaymentRemove.
  ///
  /// In en, this message translates to:
  /// **'Take this off the record'**
  String get lendingRepaymentRemove;

  /// No description provided for @lendingRepaymentRemoved.
  ///
  /// In en, this message translates to:
  /// **'Repayment removed'**
  String get lendingRepaymentRemoved;

  /// No description provided for @lendingWriteOff.
  ///
  /// In en, this message translates to:
  /// **'Write it off'**
  String get lendingWriteOff;

  /// No description provided for @lendingWriteOffBody.
  ///
  /// In en, this message translates to:
  /// **'It stops counting towards what you are owed, but stays on the record.'**
  String get lendingWriteOffBody;

  /// No description provided for @lendingWriteOffUndo.
  ///
  /// In en, this message translates to:
  /// **'Put it back'**
  String get lendingWriteOffUndo;

  /// No description provided for @lendingDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this loan'**
  String get lendingDelete;

  /// No description provided for @lendingDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Entries it put in your accounts stay — that money really did move.'**
  String get lendingDeleteBody;

  /// No description provided for @lendingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Loan deleted'**
  String get lendingDeleted;

  /// No description provided for @lendingEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get lendingEdit;

  /// No description provided for @lendingRecordWhere.
  ///
  /// In en, this message translates to:
  /// **'Where did the money come from?'**
  String get lendingRecordWhere;

  /// No description provided for @lendingRecordWhereIn.
  ///
  /// In en, this message translates to:
  /// **'Where did the money go?'**
  String get lendingRecordWhereIn;

  /// No description provided for @lendingRecordLentMessage.
  ///
  /// In en, this message translates to:
  /// **'{amount} leaving your account.'**
  String lendingRecordLentMessage(String amount);

  /// No description provided for @lendingRecordBorrowedMessage.
  ///
  /// In en, this message translates to:
  /// **'{amount} arriving in your account.'**
  String lendingRecordBorrowedMessage(String amount);

  /// No description provided for @lendingOwedToYou.
  ///
  /// In en, this message translates to:
  /// **'Out on loan'**
  String get lendingOwedToYou;

  /// No description provided for @lendingYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You borrowed'**
  String get lendingYouOwe;

  /// No description provided for @lendingOverdueCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 loan is overdue} other{{count} loans are overdue}}'**
  String lendingOverdueCount(int count);

  /// No description provided for @lendingFromThisLoan.
  ///
  /// In en, this message translates to:
  /// **'From a loan'**
  String get lendingFromThisLoan;

  /// No description provided for @lendingAddPerson.
  ///
  /// In en, this message translates to:
  /// **'Add someone'**
  String get lendingAddPerson;

  /// No description provided for @moveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to a new phone'**
  String get moveTitle;

  /// No description provided for @moveBody.
  ///
  /// In en, this message translates to:
  /// **'Everything goes straight from one phone to the other over your own Wi-Fi — entries, accounts, budgets, photos of bills. Nothing passes through us, because there is no us to pass through.'**
  String get moveBody;

  /// No description provided for @moveSend.
  ///
  /// In en, this message translates to:
  /// **'Send to a new phone'**
  String get moveSend;

  /// No description provided for @moveReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive from your old phone'**
  String get moveReceive;

  /// No description provided for @moveSendTitle.
  ///
  /// In en, this message translates to:
  /// **'On your new phone, scan this'**
  String get moveSendTitle;

  /// No description provided for @moveSendWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your new phone…'**
  String get moveSendWaiting;

  /// No description provided for @moveSendSameWifi.
  ///
  /// In en, this message translates to:
  /// **'Both phones need to be on the same Wi-Fi.'**
  String get moveSendSameWifi;

  /// No description provided for @moveSendPreparing.
  ///
  /// In en, this message translates to:
  /// **'Packing everything up…'**
  String get moveSendPreparing;

  /// No description provided for @moveSendSize.
  ///
  /// In en, this message translates to:
  /// **'{size} to send'**
  String moveSendSize(String size);

  /// No description provided for @moveSendDone.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get moveSendDone;

  /// No description provided for @moveSendDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your new phone has everything. Keep this phone\'s copy until you have checked it over there.'**
  String get moveSendDoneBody;

  /// No description provided for @moveSendAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get moveSendAddress;

  /// No description provided for @moveNoNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'No Wi-Fi to send over'**
  String get moveNoNetworkTitle;

  /// No description provided for @moveNoNetworkBody.
  ///
  /// In en, this message translates to:
  /// **'This phone isn\'t on a network the other one could reach. Join a Wi-Fi network — or turn on a hotspot and connect the new phone to it — and try again.'**
  String get moveNoNetworkBody;

  /// No description provided for @moveReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan your old phone'**
  String get moveReceiveTitle;

  /// No description provided for @moveReceiveBody.
  ///
  /// In en, this message translates to:
  /// **'Open Settings → Backup & restore → Send to a new phone over there, and point this camera at the code.'**
  String get moveReceiveBody;

  /// No description provided for @moveReceiveDownloading.
  ///
  /// In en, this message translates to:
  /// **'Getting your data…'**
  String get moveReceiveDownloading;

  /// No description provided for @moveNotAHandoffTitle.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t the right code'**
  String get moveNotAHandoffTitle;

  /// No description provided for @moveNotAHandoffBody.
  ///
  /// In en, this message translates to:
  /// **'Scan the code Paisa Flow shows on your old phone, not a payment QR.'**
  String get moveNotAHandoffBody;

  /// No description provided for @moveUnreachableTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the other phone'**
  String get moveUnreachableTitle;

  /// No description provided for @moveUnreachableBody.
  ///
  /// In en, this message translates to:
  /// **'Check both phones are on the same Wi-Fi and the code is still on screen, then scan again.'**
  String get moveUnreachableBody;

  /// No description provided for @moveRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'The other phone didn\'t send it'**
  String get moveRefusedTitle;

  /// No description provided for @moveRefusedBody.
  ///
  /// In en, this message translates to:
  /// **'The code may have been used already. Start again on your old phone for a fresh one.'**
  String get moveRefusedBody;

  /// No description provided for @moveTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get moveTryAgain;

  /// No description provided for @moveCameraNeeded.
  ///
  /// In en, this message translates to:
  /// **'Paisa Flow needs the camera to read the code.'**
  String get moveCameraNeeded;

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Which column is which'**
  String get mapTitle;

  /// No description provided for @mapIntro.
  ///
  /// In en, this message translates to:
  /// **'Paisa Flow doesn\'t know this layout yet. Point at the date, the description and the money, and it will know it from now on.'**
  String get mapIntro;

  /// No description provided for @mapOffer.
  ///
  /// In en, this message translates to:
  /// **'Map the columns yourself'**
  String get mapOffer;

  /// No description provided for @mapOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing recognisable in {file}. If it is a table, you can tell the app what its columns hold — once.'**
  String mapOfferBody(String file);

  /// No description provided for @mapColumn.
  ///
  /// In en, this message translates to:
  /// **'Column {number}'**
  String mapColumn(int number);

  /// No description provided for @mapRoleDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get mapRoleDate;

  /// No description provided for @mapRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get mapRoleDescription;

  /// No description provided for @mapRoleDebit.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get mapRoleDebit;

  /// No description provided for @mapRoleCredit.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get mapRoleCredit;

  /// No description provided for @mapRoleAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (one column)'**
  String get mapRoleAmount;

  /// No description provided for @mapRoleBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get mapRoleBalance;

  /// No description provided for @mapRoleReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get mapRoleReference;

  /// No description provided for @mapRoleIgnore.
  ///
  /// In en, this message translates to:
  /// **'Not used'**
  String get mapRoleIgnore;

  /// No description provided for @mapPickRole.
  ///
  /// In en, this message translates to:
  /// **'This column holds…'**
  String get mapPickRole;

  /// No description provided for @mapHeadings.
  ///
  /// In en, this message translates to:
  /// **'Headings are on'**
  String get mapHeadings;

  /// No description provided for @mapHeadingsRow.
  ///
  /// In en, this message translates to:
  /// **'Row {number}'**
  String mapHeadingsRow(int number);

  /// No description provided for @mapNoHeadings.
  ///
  /// In en, this message translates to:
  /// **'No headings'**
  String get mapNoHeadings;

  /// No description provided for @mapHeadingsPick.
  ///
  /// In en, this message translates to:
  /// **'Where the headings are'**
  String get mapHeadingsPick;

  /// No description provided for @mapSignTitle.
  ///
  /// In en, this message translates to:
  /// **'In that one column'**
  String get mapSignTitle;

  /// No description provided for @mapSignMinusOut.
  ///
  /// In en, this message translates to:
  /// **'Minus means money out'**
  String get mapSignMinusOut;

  /// No description provided for @mapSignPlusOut.
  ///
  /// In en, this message translates to:
  /// **'Plus means money out'**
  String get mapSignPlusOut;

  /// No description provided for @mapName.
  ///
  /// In en, this message translates to:
  /// **'Call this layout'**
  String get mapName;

  /// No description provided for @mapNameHint.
  ///
  /// In en, this message translates to:
  /// **'Machhapuchchhre, shop ledger…'**
  String get mapNameHint;

  /// No description provided for @mapPreview.
  ///
  /// In en, this message translates to:
  /// **'{kept, plural, =0{Nothing read yet} =1{1 row read} other{{kept} rows read}}'**
  String mapPreview(int kept);

  /// No description provided for @mapSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{, 1 line skipped} other{, {count} lines skipped}}'**
  String mapSkipped(int count);

  /// No description provided for @mapNeedDate.
  ///
  /// In en, this message translates to:
  /// **'Say which column holds the date.'**
  String get mapNeedDate;

  /// No description provided for @mapNeedAmount.
  ///
  /// In en, this message translates to:
  /// **'Say which column holds the money.'**
  String get mapNeedAmount;

  /// No description provided for @mapNothingRead.
  ///
  /// In en, this message translates to:
  /// **'No rows came out of that. Check the date column and where the headings are.'**
  String get mapNothingRead;

  /// No description provided for @mapUse.
  ///
  /// In en, this message translates to:
  /// **'Read the file this way'**
  String get mapUse;

  /// No description provided for @mapSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved as {name}'**
  String mapSaved(String name);

  /// No description provided for @mapKnownTitle.
  ///
  /// In en, this message translates to:
  /// **'Layouts you have taught'**
  String get mapKnownTitle;

  /// No description provided for @mapKnownBody.
  ///
  /// In en, this message translates to:
  /// **'A file whose headings match one of these is read without asking.'**
  String get mapKnownBody;

  /// No description provided for @mapForget.
  ///
  /// In en, this message translates to:
  /// **'Forget this layout'**
  String get mapForget;

  /// No description provided for @mapNotATable.
  ///
  /// In en, this message translates to:
  /// **'That file isn\'t a table the app can read.'**
  String get mapNotATable;

  /// No description provided for @settingsColumnMaps.
  ///
  /// In en, this message translates to:
  /// **'Statement layouts'**
  String get settingsColumnMaps;

  /// No description provided for @subsTitle.
  ///
  /// In en, this message translates to:
  /// **'Things that repeat'**
  String get subsTitle;

  /// No description provided for @subsFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing looks like it repeats} other{{count} things look like they repeat}}'**
  String subsFoundTitle(int count);

  /// No description provided for @subsFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Found in what you have already imported. Nothing is added until you say so.'**
  String get subsFoundBody;

  /// No description provided for @subsNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing repeating found'**
  String get subsNoneTitle;

  /// No description provided for @subsNoneBody.
  ///
  /// In en, this message translates to:
  /// **'The app looks for the same amount going to the same place at a steady interval, at least three times. Import a few more months and look again.'**
  String get subsNoneBody;

  /// No description provided for @subsEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get subsEveryWeek;

  /// No description provided for @subsEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get subsEveryMonth;

  /// No description provided for @subsEveryYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get subsEveryYear;

  /// No description provided for @subsSeen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{once} other{{count} times}}'**
  String subsSeen(int count);

  /// No description provided for @subsSince.
  ///
  /// In en, this message translates to:
  /// **'{times} since {date}'**
  String subsSince(String times, String date);

  /// No description provided for @subsNext.
  ///
  /// In en, this message translates to:
  /// **'Next around {date}'**
  String subsNext(String date);

  /// No description provided for @subsVaries.
  ///
  /// In en, this message translates to:
  /// **'Varies a little'**
  String get subsVaries;

  /// No description provided for @subsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add it'**
  String get subsAdd;

  /// No description provided for @subsAdded.
  ///
  /// In en, this message translates to:
  /// **'{title} added as repeating'**
  String subsAdded(String title);

  /// No description provided for @subsNotOne.
  ///
  /// In en, this message translates to:
  /// **'Not a subscription'**
  String get subsNotOne;

  /// No description provided for @subsDismissed.
  ///
  /// In en, this message translates to:
  /// **'Left alone'**
  String get subsDismissed;

  /// No description provided for @subsTotal.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month across {count}'**
  String subsTotal(String amount, String count);

  /// No description provided for @subsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of them} other{{count} of them}}'**
  String subsCount(int count);

  /// No description provided for @subsLook.
  ///
  /// In en, this message translates to:
  /// **'Look for repeats'**
  String get subsLook;

  /// No description provided for @subsRestore.
  ///
  /// In en, this message translates to:
  /// **'Show the ones I waved away'**
  String get subsRestore;

  /// No description provided for @subsRestored.
  ///
  /// In en, this message translates to:
  /// **'Showing them again'**
  String get subsRestored;

  /// No description provided for @safeTitle.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend'**
  String get safeTitle;

  /// No description provided for @safePerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} a day'**
  String safePerDay(String amount);

  /// No description provided for @safeDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{for the last day of the month} other{for the {days} days left}}'**
  String safeDaysLeft(int days);

  /// No description provided for @safeShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Short by {amount}'**
  String safeShortTitle(String amount);

  /// No description provided for @safeShortBody.
  ///
  /// In en, this message translates to:
  /// **'More is owed before the month is out than there is to pay it with.'**
  String get safeShortBody;

  /// No description provided for @safeWorkingTitle.
  ///
  /// In en, this message translates to:
  /// **'How that was worked out'**
  String get safeWorkingTitle;

  /// No description provided for @safeInAccounts.
  ///
  /// In en, this message translates to:
  /// **'In your spending accounts'**
  String get safeInAccounts;

  /// No description provided for @safeSpokenFor.
  ///
  /// In en, this message translates to:
  /// **'Already spoken for'**
  String get safeSpokenFor;

  /// No description provided for @safeFree.
  ///
  /// In en, this message translates to:
  /// **'Free until the month is out'**
  String get safeFree;

  /// No description provided for @safeOverDays.
  ///
  /// In en, this message translates to:
  /// **'Over {days, plural, =1{1 day} other{{days} days}}'**
  String safeOverDays(int days);

  /// No description provided for @safeNothingOwed.
  ///
  /// In en, this message translates to:
  /// **'Nothing owed before the month is out.'**
  String get safeNothingOwed;

  /// No description provided for @safeSoFar.
  ///
  /// In en, this message translates to:
  /// **'You have been spending {amount} a day so far.'**
  String safeSoFar(String amount);

  /// No description provided for @safeNote.
  ///
  /// In en, this message translates to:
  /// **'Savings, investments, cards and loans are left out — this is only money you can actually spend. Category budgets are counted separately.'**
  String get safeNote;

  /// No description provided for @quickScanBill.
  ///
  /// In en, this message translates to:
  /// **'Scan a bill'**
  String get quickScanBill;

  /// No description provided for @widgetSpentToday.
  ///
  /// In en, this message translates to:
  /// **'Spent today'**
  String get widgetSpentToday;

  /// No description provided for @widgetSafeShort.
  ///
  /// In en, this message translates to:
  /// **'Nothing spare'**
  String get widgetSafeShort;

  /// No description provided for @insightsRangeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get insightsRangeCustom;

  /// No description provided for @insightsRangeShown.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String insightsRangeShown(String from, String to);

  /// No description provided for @goalDeadlinePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get goalDeadlinePick;

  /// No description provided for @insightsMonthsBack.
  ///
  /// In en, this message translates to:
  /// **'Last few months'**
  String get insightsMonthsBack;

  /// No description provided for @insightsMonthsUnit.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get insightsMonthsUnit;

  /// No description provided for @insightsMonthsFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer months'**
  String get insightsMonthsFewer;

  /// No description provided for @insightsMonthsMore.
  ///
  /// In en, this message translates to:
  /// **'More months'**
  String get insightsMonthsMore;

  /// No description provided for @goalDeadlineIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get goalDeadlineIn;

  /// No description provided for @widgetNoEntriesTitle.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get widgetNoEntriesTitle;

  /// No description provided for @widgetNoEntriesBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first cash in or cash out.'**
  String get widgetNoEntriesBody;

  /// No description provided for @widgetSavedShare.
  ///
  /// In en, this message translates to:
  /// **'Saved {percent}%'**
  String widgetSavedShare(int percent);

  /// No description provided for @widgetBudgetsCount.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total}'**
  String widgetBudgetsCount(int shown, int total);

  /// No description provided for @widgetPickAccount.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get widgetPickAccount;

  /// No description provided for @widgetPickGoal.
  ///
  /// In en, this message translates to:
  /// **'Which goal'**
  String get widgetPickGoal;

  /// No description provided for @widgetHideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get widgetHideAmounts;

  /// No description provided for @widgetHideAmountsBody.
  ///
  /// In en, this message translates to:
  /// **'Show •••• until you tap the eye'**
  String get widgetHideAmountsBody;

  /// No description provided for @widgetPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Widgets read from this phone only. Nothing leaves your device.'**
  String get widgetPrivacyNote;

  /// No description provided for @widgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add widget'**
  String get widgetAdd;

  /// No description provided for @widgetThemeNote.
  ///
  /// In en, this message translates to:
  /// **'Follows your phone’s light or dark setting.'**
  String get widgetThemeNote;

  /// No description provided for @pdfPasswordNote.
  ///
  /// In en, this message translates to:
  /// **'Used once to open this file. Paisa Flow doesn’t save it.'**
  String get pdfPasswordNote;

  /// No description provided for @shareImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import statement'**
  String get shareImportTitle;

  /// No description provided for @shareImportTitleMany.
  ///
  /// In en, this message translates to:
  /// **'Import {count} statements'**
  String shareImportTitleMany(int count);

  /// No description provided for @shareImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shared from another app'**
  String get shareImportSubtitle;

  /// No description provided for @shareReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the statement…'**
  String get shareReading;

  /// No description provided for @shareFileLines.
  ///
  /// In en, this message translates to:
  /// **'{format} · {count, plural, =1{1 entry} other{{count} entries}}'**
  String shareFileLines(String format, int count);

  /// No description provided for @shareLooksLike.
  ///
  /// In en, this message translates to:
  /// **'Looks like {source}'**
  String shareLooksLike(String source);

  /// No description provided for @shareKnownSource.
  ///
  /// In en, this message translates to:
  /// **'{source} · remembered'**
  String shareKnownSource(String source);

  /// No description provided for @shareUnknownSource.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t tell which account'**
  String get shareUnknownSource;

  /// No description provided for @sharePickAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose an account'**
  String get sharePickAccount;

  /// No description provided for @shareIntoAccount.
  ///
  /// In en, this message translates to:
  /// **'Into {book}'**
  String shareIntoAccount(String book);

  /// No description provided for @shareNewAccount.
  ///
  /// In en, this message translates to:
  /// **'New account from this statement'**
  String get shareNewAccount;

  /// No description provided for @shareRemember.
  ///
  /// In en, this message translates to:
  /// **'Always send {source} {account} statements here'**
  String shareRemember(String source, String account);

  /// No description provided for @shareRememberSource.
  ///
  /// In en, this message translates to:
  /// **'Always send {source} statements here'**
  String shareRememberSource(String source);

  /// No description provided for @sharePickAccountFor.
  ///
  /// In en, this message translates to:
  /// **'Pick an account for {file}'**
  String sharePickAccountFor(String file);

  /// No description provided for @shareReviewMany.
  ///
  /// In en, this message translates to:
  /// **'Review {count} statements'**
  String shareReviewMany(int count);

  /// No description provided for @shareEachInTurn.
  ///
  /// In en, this message translates to:
  /// **'Each file is reviewed in turn, with the same duplicate checks as Import.'**
  String get shareEachInTurn;

  /// No description provided for @shareCannotTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to import'**
  String get shareCannotTitle;

  /// No description provided for @shareCannotBody.
  ///
  /// In en, this message translates to:
  /// **'This file has no entries Paisa Flow can read.'**
  String get shareCannotBody;

  /// No description provided for @shareWorksWith.
  ///
  /// In en, this message translates to:
  /// **'Works with'**
  String get shareWorksWith;

  /// No description provided for @shareWrongAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'This looks like a statement from {source}'**
  String shareWrongAccountTitle(String source);

  /// No description provided for @shareWrongAccountBody.
  ///
  /// In en, this message translates to:
  /// **'You picked {book}. If you continue, {count, plural, =1{1 entry} other{{count} entries}} will change its balance instead of {expected}’s.'**
  String shareWrongAccountBody(String book, int count, String expected);

  /// No description provided for @shareKeepAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep {book}'**
  String shareKeepAccount(String book);

  /// No description provided for @shareUseAccount.
  ///
  /// In en, this message translates to:
  /// **'Use {book}'**
  String shareUseAccount(String book);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
