// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Nyawtat';

  @override
  String get splashTagline => 'journal & money notes';

  @override
  String get navToday => 'Today';

  @override
  String get navJournal => 'Journal';

  @override
  String get navMoney => 'Money';

  @override
  String get navReport => 'Report';

  @override
  String get add => 'Add';

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get comingSoon => 'Coming in the next phase.';

  @override
  String get todaySpent => 'Spent today';

  @override
  String monthSpent(String amount) {
    return 'This month $amount';
  }

  @override
  String get record => 'Add';

  @override
  String get todayTimeline => 'Today\'s timeline';

  @override
  String get write => 'Write';

  @override
  String get timelineEmpty =>
      'Nothing recorded today yet. Write a journal entry or add a transaction.';

  @override
  String get totalBalance => 'Total balance';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get net => 'Net';

  @override
  String get wallets => 'Wallets';

  @override
  String get addWallet => 'Add wallet';

  @override
  String get filterAll => 'All';

  @override
  String get noTransactions => 'No transactions yet.';

  @override
  String get addTxTitle => 'Add transaction';

  @override
  String get editTxTitle => 'Edit transaction';

  @override
  String get amount => 'Amount';

  @override
  String get amountRequired => 'Please enter an amount.';

  @override
  String get amountNegative => 'Result can\'t be negative';

  @override
  String get amountTooLarge => 'Amount is too large';

  @override
  String get amountTypeHint => 'Type an amount';

  @override
  String amountFieldLabel(String amount) {
    return 'Amount $amount rupiah, tap to change';
  }

  @override
  String get keypadLabel => 'Amount keypad';

  @override
  String get keypadHint => 'Calculator: + − × ÷';

  @override
  String get keypadDone => 'Done';

  @override
  String get keyPlus => 'Plus';

  @override
  String get keyMinus => 'Minus';

  @override
  String get keyTimes => 'Times';

  @override
  String get keyDivide => 'Divide';

  @override
  String get keyEquals => 'Equals';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyClear => 'Clear';

  @override
  String get keyTripleZero => 'Triple zero';

  @override
  String get category => 'Category';

  @override
  String get wallet => 'Wallet';

  @override
  String get time => 'Time';

  @override
  String get note => 'Note';

  @override
  String get noteHint => 'e.g. lunch at the canteen';

  @override
  String get saveTx => 'Save transaction';

  @override
  String get transferFrom => 'From';

  @override
  String get transferTo => 'To';

  @override
  String walletBalance(String amount) {
    return 'Balance $amount';
  }

  @override
  String get swapWallets => 'Swap source and destination wallets';

  @override
  String transferOverdraw(String wallet) {
    return '$wallet balance is lower than the amount. You can still save.';
  }

  @override
  String get transferNeedsTwoWallets => 'Transfers need at least 2 wallets.';

  @override
  String get saveTransfer => 'Save transfer';

  @override
  String get transferNoteHint => 'e.g. ATM cash withdrawal';

  @override
  String get toastTransferSaved => 'Transfer saved';

  @override
  String get deleteTxConfirm => 'Delete this transaction?';

  @override
  String get quickAdd => 'Quick add';

  @override
  String get quickAddTx => 'Add transaction';

  @override
  String get quickAddTxSub => 'Expense, income, or transfer';

  @override
  String get quickAddJournal => 'Write journal';

  @override
  String get quickAddJournalSub => 'New story, optional time and mood';

  @override
  String get reportByCategory => 'Spending by category';

  @override
  String get reportEmpty => 'No spending this month yet.';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystemHint =>
      'Follows your phone\'s dark mode setting. Home screen widgets follow too.';

  @override
  String get themeLightHint =>
      'Always light, whatever your phone\'s setting. Home screen widgets follow too.';

  @override
  String get themeDarkHint =>
      'Always dark, whatever your phone\'s setting. Home screen widgets follow too.';

  @override
  String get accentTitle => 'Accent color';

  @override
  String get accentHint =>
      'Used for buttons, active icons, and the Total balance card, in both light and dark mode.';

  @override
  String get accentSage => 'Sage green';

  @override
  String get accentOcean => 'Ocean blue';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentRose => 'Rose';

  @override
  String get accentPink => 'Pink';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentCustom => 'Custom';

  @override
  String get accentCustomA11y => 'Custom color, pick your own';

  @override
  String accentCustomHint(String hex) {
    return 'Custom $hex · tap Custom again to change it. Income and expense colors stay the same.';
  }

  @override
  String get accentCustomTitle => 'Custom color';

  @override
  String get accentCustomSub => 'Drag to pick, or type a hex code.';

  @override
  String get accentHue => 'Hue';

  @override
  String get accentSaturation => 'Saturation';

  @override
  String get accentLightness => 'Lightness';

  @override
  String get accentHexLabel => 'Hex code';

  @override
  String get accentHexError => 'Format: #RRGGBB, e.g. #1F5F4E';

  @override
  String get accentRecent => 'Recently used';

  @override
  String get accentPreviewChip => 'Selected';

  @override
  String get accentNoteGrey =>
      'This color is nearly gray, so the accent stands out less than other colors.';

  @override
  String get accentNoteLight =>
      'Fairly light color. In light mode, buttons are made a bit darker so their text stays readable.';

  @override
  String get accentNoteDark =>
      'Very dark color. In light mode, buttons are made a bit lighter so they still look colored.';

  @override
  String get accentApply => 'Use color';

  @override
  String get currency => 'Currency';

  @override
  String get currencyValue => 'Rupiah (IDR)';

  @override
  String versionLabel(String version) {
    return 'Nyawtat · version $version';
  }

  @override
  String get walletName => 'Wallet name';

  @override
  String get walletNameHint => 'e.g. BCA, GoPay';

  @override
  String get walletType => 'Type';

  @override
  String get walletTypeCash => 'Cash';

  @override
  String get walletTypeBank => 'Bank';

  @override
  String get walletTypeEwallet => 'E-wallet';

  @override
  String get walletTypeOther => 'Other';

  @override
  String get openingBalance => 'Opening balance';

  @override
  String get walletNameRequired => 'Please enter a wallet name.';

  @override
  String get editWallet => 'Edit wallet';

  @override
  String get deleteWallet => 'Delete wallet';

  @override
  String deleteWalletConfirm(String name) {
    return 'Delete wallet $name?';
  }

  @override
  String deleteWalletTxWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions in this wallet will also be deleted.',
      one: '1 transaction in this wallet will also be deleted.',
    );
    return '$_temp0';
  }

  @override
  String get lastWalletCantDelete => 'You can\'t delete your last wallet.';

  @override
  String get catFood => 'Food';

  @override
  String get catTransport => 'Transport';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catBills => 'Bills';

  @override
  String get catEntertainment => 'Entertainment';

  @override
  String get catOther => 'Other';

  @override
  String get catSalary => 'Salary';

  @override
  String get catBonus => 'Bonus';

  @override
  String get catOtherIncome => 'Other';

  @override
  String get moodAwful => 'Awful';

  @override
  String get moodBad => 'Bad';

  @override
  String get moodOkay => 'Okay';

  @override
  String get moodGood => 'Good';

  @override
  String get moodGreat => 'Great';

  @override
  String get journalEmpty =>
      'No journal entries yet. Start writing your first story.';

  @override
  String get showAllEntries => 'Show all';

  @override
  String get journalDayEmptyTitle => 'No entries';

  @override
  String get journalDayEmptyBody => 'Nothing written on this day.';

  @override
  String get writeForThisDay => 'Write for this day';

  @override
  String get prevWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String dayMoodSummary(String mood) {
    return 'Mood $mood';
  }

  @override
  String get noSpending => 'no spending';

  @override
  String get untitled => 'Untitled';

  @override
  String get newEntryTitle => 'New Entry';

  @override
  String get editEntryTitle => 'Edit Entry';

  @override
  String get entryTime => 'Time of event';

  @override
  String get optional => '(optional)';

  @override
  String get now => 'Now';

  @override
  String get clearTime => 'Clear time';

  @override
  String get pickTime => 'Pick time';

  @override
  String get mood => 'Mood';

  @override
  String get entryTitle => 'Title';

  @override
  String get entryTitleHint => 'One sentence about what happened';

  @override
  String get story => 'Story';

  @override
  String get storyHint => 'What happened? How did you feel?';

  @override
  String get tags => 'Tags';

  @override
  String get tagsHint => 'Separate with commas, e.g. friends, work';

  @override
  String get dayTransactions => 'Transactions on this day';

  @override
  String get linkedByDate => 'Linked automatically by date.';

  @override
  String get entryEmptyError => 'Please write a title or a story.';

  @override
  String get deleteEntryConfirm => 'Delete this entry?';

  @override
  String get moodSpending => 'Mood & spending';

  @override
  String get avgGoodMood => 'Average on good-mood days';

  @override
  String get avgLowMood => 'Average on low-mood days';

  @override
  String get noData => 'No data yet';

  @override
  String get insightNeedMore =>
      'Log your mood in a few more journal entries to see the pattern.';

  @override
  String get insightSpendWhenLow =>
      'You tend to spend more on rough days. Try postponing impulse buys on hard days.';

  @override
  String get insightSpendWhenGood => 'You spend more on good days.';

  @override
  String get budget => 'Budget';

  @override
  String get budgetPerCategory => 'Budget by category';

  @override
  String get manage => 'Manage';

  @override
  String budgetUsage(String month, int pct, String left) {
    return '$month budget $pct% used · $left left';
  }

  @override
  String budgetUsedPct(int pct) {
    return '$pct% used';
  }

  @override
  String get widgetBalance => 'Balance';

  @override
  String get widgetTodayOut => 'Spent today';

  @override
  String get widgetTodaySuffix => 'spent today';

  @override
  String get widgetJournalTitle => 'Today\'s journal';

  @override
  String widgetJournalSummary(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0 · last $time';
  }

  @override
  String get widgetJournalEmptyTitle => 'How was your day?';

  @override
  String get widgetJournalEmptySub => 'No story yet today';

  @override
  String widgetBudgetOver(String month, String amount) {
    return '$month budget over by $amount';
  }

  @override
  String overBudget(String amount) {
    return 'Over budget by $amount';
  }

  @override
  String get noBudget => 'No budget';

  @override
  String get budgetLimit => 'Monthly limit';

  @override
  String get budgetHint => 'Leave empty for no budget';

  @override
  String budgetAppliesFrom(String month) {
    return 'Applies from $month onward.';
  }

  @override
  String get budgetSubtitle => 'Set monthly spending limits per category';

  @override
  String get budgetTotal => 'Total budget';

  @override
  String get data => 'Data';

  @override
  String get account => 'Account';

  @override
  String get signInPrompt =>
      'Sign in to keep your data on the server and use it on several devices.';

  @override
  String get signIn => 'Sign in';

  @override
  String get register => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get errConfirmEmail =>
      'Check your email and click the confirmation link, then sign in.';

  @override
  String get backendNotConfigured => 'Sync is not configured in this build.';

  @override
  String get exportBackup => 'Export backup';

  @override
  String get exportBackupSub => 'All data in one JSON file';

  @override
  String get exportExcel => 'Export to Excel';

  @override
  String get exportExcelSub =>
      'Transactions, journal, wallets and budgets in one .xlsx file';

  @override
  String get sheetTransactions => 'Transactions';

  @override
  String get currentBalance => 'Current balance';

  @override
  String get spent => 'Spent';

  @override
  String get remaining => 'Remaining';

  @override
  String get importBackup => 'Import backup';

  @override
  String get importBackupSub => 'Restore data from a backup file';

  @override
  String importConfirm(String file) {
    return 'Import $file?';
  }

  @override
  String get importConfirmBody =>
      'The file is merged with your existing data. Nothing is deleted; where the same item exists, the newer version wins.';

  @override
  String get importAction => 'Import';

  @override
  String importDone(int imported, int skipped) {
    return '$imported items imported, $skipped already present';
  }

  @override
  String get importInvalid => 'This file is not a valid Nyawtat backup.';

  @override
  String get exportFailed => 'Export failed.';

  @override
  String get security => 'Security';

  @override
  String get lockWithPin => 'Lock with PIN';

  @override
  String get lockWithPinSub => 'Ask for a PIN when the app opens';

  @override
  String get unlockWithBiometric => 'Unlock with biometrics';

  @override
  String get unlockWithBiometricSub => 'Fingerprint or face';

  @override
  String get biometricUnavailable => 'Not available on this device';

  @override
  String get lockNow => 'Lock app now';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String get hideAmountsSub =>
      'Mask balances and monetary amounts across the app';

  @override
  String get enterPin => 'Enter your PIN to unlock';

  @override
  String get wrongPin => 'Wrong PIN';

  @override
  String tooManyAttempts(int seconds) {
    return 'Too many attempts. Try again in $seconds seconds.';
  }

  @override
  String get useBiometric => 'Use biometrics';

  @override
  String get biometricReason => 'Unlock Nyawtat';

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get forgotPinTitle => 'Reset PIN?';

  @override
  String get forgotPinBody =>
      'You will be signed out and the data on this device removed. Synced data stays safe on the server and returns when you sign in again.';

  @override
  String get forgotPinBodyLocal =>
      'All data on this device will be permanently deleted because you are not signed in (there is no copy on the server).';

  @override
  String get resetPin => 'Reset';

  @override
  String get createPin => 'Create PIN';

  @override
  String get createPinHint => 'Pick 4 digits you can remember';

  @override
  String get confirmPin => 'Repeat PIN';

  @override
  String get confirmPinHint => 'Type the same PIN again';

  @override
  String get pinMismatch => 'PINs do not match. Start again.';

  @override
  String get currentPin => 'Current PIN';

  @override
  String get currentPinHint => 'Enter your PIN to continue';

  @override
  String get deleteDigit => 'Delete digit';

  @override
  String get transfer => 'Transfer';

  @override
  String get csvDate => 'Date';

  @override
  String get csvTime => 'Time';

  @override
  String get csvType => 'Type';

  @override
  String get csvToWallet => 'To wallet';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get noAccount => 'No account yet? Create one';

  @override
  String get syncNow => 'Sync';

  @override
  String get syncing => 'Syncing…';

  @override
  String lastSynced(String time) {
    return 'Last synced: $time';
  }

  @override
  String get neverSynced => 'Never synced';

  @override
  String get signOutBody =>
      'Data on this device will be removed. Synced data stays safe on the server and comes back when you sign in again.';

  @override
  String get signOutUnsynced =>
      'Some changes haven\'t synced yet and will be lost if you sign out now.';

  @override
  String get errNetwork =>
      'Can\'t reach the server. Check the server address and your connection.';

  @override
  String get errInvalidCredentials => 'Wrong email or password.';

  @override
  String get errEmailTaken =>
      'This email is already registered. Try signing in.';

  @override
  String get errInvalidEmail => 'Invalid email format.';

  @override
  String get errPasswordTooShort => 'Password must be at least 8 characters.';

  @override
  String get errSessionExpired => 'Session expired. Please sign in again.';

  @override
  String get errServer =>
      'Something went wrong on the server. Try again later.';

  @override
  String get mascotTodayEmptyTitle => 'Hi! Today is still empty';

  @override
  String get mascotJournalEmptyTitle => 'No entries yet';

  @override
  String get mascotJournalEmptyBody =>
      'Write a little about your day: mood, stories, or spending.';

  @override
  String get mascotWriteEntry => 'Write an entry';

  @override
  String get mascotTxEmptyTitle => 'No transactions yet';

  @override
  String get mascotTxEmptyBody => 'Record your first income or expense.';

  @override
  String get mascotRecordTx => 'Record a transaction';

  @override
  String get mascotFilterEmptyTitle => 'Nothing found';

  @override
  String get mascotFilterEmptyBody => 'No transactions match this filter yet.';

  @override
  String get mascotReportEmptyTitle => 'No data this month yet';

  @override
  String get mascotReportEmptyBody =>
      'The report appears once you record some spending.';

  @override
  String get mascotNoBudgetTitle => 'No budget yet';

  @override
  String get mascotNoBudgetBody =>
      'Set a budget to keep your spending in check.';

  @override
  String get mascotBudgetOkTitle => 'All budgets are on track';

  @override
  String get mascotBudgetOkBody => 'Keep it up until the end of the month!';

  @override
  String mascotBudgetOverTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories over budget',
      one: '1 category over budget',
    );
    return '$_temp0';
  }

  @override
  String mascotBudgetOverBody(String names) {
    return '$names. Maybe ease off a little.';
  }

  @override
  String get toastEntrySaved => 'Entry saved';

  @override
  String get toastEntryUpdated => 'Entry updated';

  @override
  String get toastTxSaved => 'Transaction saved';

  @override
  String toastBudgetOver(String category) {
    return '$category budget exceeded';
  }

  @override
  String get toastSynced => 'Sync complete';

  @override
  String get importMm => 'Import from Money Manager';

  @override
  String get importMmSub =>
      'Backup .mmbak or .xlsx export from Money Manager (Realbyte)';

  @override
  String get importMmReading => 'Reading file…';

  @override
  String importMmNew(int count) {
    return '$count new transactions';
  }

  @override
  String importMmBreakdown(int expense, int income, int transfer) {
    return '$expense expenses · $income income · $transfer transfers';
  }

  @override
  String importMmPeriod(String from, String to) {
    return 'Period: $from – $to';
  }

  @override
  String importMmAlready(int count) {
    return '$count transactions were imported before and are skipped.';
  }

  @override
  String importMmSkipped(int count) {
    return '$count transfers to the same wallet are skipped.';
  }

  @override
  String importMmAdjust(int count) {
    return '$count \"Modified balance\" rows are added to the wallets\' opening balance.';
  }

  @override
  String get importMmWallets => 'Wallets';

  @override
  String get importMmNewWallet => 'new wallet';

  @override
  String importMmNewCategories(int count) {
    return 'New categories ($count)';
  }

  @override
  String get importMmOverlap =>
      'Transactions you recorded yourself in Nyawtat are not matched. After importing, check overlapping dates for duplicates.';

  @override
  String get importMmNothing => 'Nothing new to import in this file.';

  @override
  String importMmDone(int count) {
    return '$count transactions imported';
  }

  @override
  String get importMmInvalid =>
      'This file is not recognized as Money Manager data.';

  @override
  String get archiveWallet => 'Archive wallet';

  @override
  String get unarchiveWallet => 'Unarchive';

  @override
  String get archiveWalletHint =>
      'Archived wallets are hidden from the list and total balance, but their transactions stay in history and reports.';

  @override
  String archivedWalletsCard(int count) {
    return 'Archive ($count)';
  }

  @override
  String get archivedWalletsTitle => 'Archived wallets';

  @override
  String get walletArchivedBadge => 'Archived';

  @override
  String get toastWalletArchived => 'Wallet archived';

  @override
  String get toastWalletUnarchived => 'Wallet unarchived';

  @override
  String get importMmArchived => 'archived';

  @override
  String importMmMoved(int count) {
    return '$count previously imported transactions are moved to the right wallet.';
  }

  @override
  String get currentBalanceHint =>
      'If you change the balance, the difference is recorded as an Other transaction.';

  @override
  String get balanceAdjustmentNote => 'Balance adjustment';

  @override
  String get manageWallets => 'Manage wallets';

  @override
  String get manageAction => 'Manage';

  @override
  String get activeWallets => 'Active';

  @override
  String walletsTotal(int count) {
    return 'Total balance of $count active wallets';
  }

  @override
  String walletTxCount(int count) {
    return '$count transactions';
  }

  @override
  String archivedWalletLine(int count, String amount) {
    return '$count transactions · balance $amount';
  }

  @override
  String get unarchiveShort => 'Restore';

  @override
  String get manageCategories => 'Manage categories';

  @override
  String get categoriesSub => 'Reorder, hide, or merge categories';

  @override
  String get categoryReorderHint =>
      'Press and hold a category, then drag to reorder. The same order is used when recording a transaction.';

  @override
  String get categorySystemBadge => 'built-in';

  @override
  String categoryBudgetMeta(String amount) {
    return 'budget $amount';
  }

  @override
  String hiddenCategoriesTitle(int count) {
    return 'Hidden ($count)';
  }

  @override
  String get hiddenCategoriesHint =>
      'Not shown when recording a transaction. Older transactions keep this category.';

  @override
  String get noHiddenCategories => 'No hidden categories yet.';

  @override
  String get showCategory => 'Show';

  @override
  String get newExpenseCategory => 'New expense category';

  @override
  String get newIncomeCategory => 'New income category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryName => 'Category name';

  @override
  String get categoryNameHint => 'e.g. Mobile data, Bank fees';

  @override
  String get categoryNameRequired => 'Please enter a category name.';

  @override
  String get systemCategoryNameNote =>
      'Built-in category names follow the app language.';

  @override
  String get categoryColor => 'Color';

  @override
  String get hideFromForm => 'Hide from the form';

  @override
  String get showInForm => 'Show in the form again';

  @override
  String get mergeCategory => 'Merge into another category…';

  @override
  String mergeCategoryTitle(String name) {
    return 'Merge $name into…';
  }

  @override
  String mergeCategoryHint(int count, String name) {
    return '$count transactions will be moved, then $name is deleted.';
  }

  @override
  String get mergeConfirmTitle => 'Merge categories?';

  @override
  String mergeConfirmBody(int count, String from, String to) {
    return '$count transactions in $from will be moved to $to, then $from is deleted. This can\'t be undone.';
  }

  @override
  String get mergeAction => 'Merge';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String get deleteSystemCategoryHint =>
      'Built-in categories can\'t be deleted, but they can be hidden.';

  @override
  String deleteUsedCategoryHint(int count) {
    return 'Still used by $count transactions. Merge it into another category first.';
  }

  @override
  String get toastCategorySaved => 'Category saved';

  @override
  String toastCategoryHidden(String name) {
    return '$name hidden';
  }

  @override
  String toastCategoryShown(String name) {
    return '$name shown again';
  }

  @override
  String toastCategoryMerged(String from, String to) {
    return '$from merged into $to';
  }

  @override
  String get toastCategoryDeleted => 'Category deleted';

  @override
  String get categoryIcon => 'Icon';

  @override
  String get categoryIconNone => 'No icon (first letter)';

  @override
  String get iconFood => 'Food';

  @override
  String get iconCoffee => 'Coffee';

  @override
  String get iconCar => 'Car';

  @override
  String get iconMotorbike => 'Motorbike';

  @override
  String get iconShopping => 'Shopping';

  @override
  String get iconBills => 'Bills';

  @override
  String get iconData => 'Mobile data';

  @override
  String get iconEntertainment => 'Entertainment';

  @override
  String get iconHealth => 'Health';

  @override
  String get iconEducation => 'Education';

  @override
  String get iconGift => 'Gift';

  @override
  String get iconClothes => 'Clothes';

  @override
  String get iconHome => 'Home';

  @override
  String get iconFriends => 'Friends';

  @override
  String get iconCharity => 'Charity';

  @override
  String get iconSalary => 'Salary';

  @override
  String get iconSavings => 'Savings';

  @override
  String get iconInvestment => 'Investment';

  @override
  String get iconTravel => 'Travel';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Search journal, notes, categories, amounts…';

  @override
  String get clearText => 'Clear text';

  @override
  String get searchScopeAll => 'All';

  @override
  String get searchScopeTx => 'Transactions';

  @override
  String get periodAll => 'All time';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodThreeMonths => '3 months';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clearRecentSearches => 'Clear';

  @override
  String get trySearching => 'Try searching';

  @override
  String searchCountEntries(int count) {
    return '$count journal entries';
  }

  @override
  String searchSumOut(String amount) {
    return 'spent $amount';
  }

  @override
  String searchSumIn(String amount) {
    return 'received $amount';
  }

  @override
  String get searchNotFound => 'Nothing found';

  @override
  String searchNotFoundBody(String query) {
    return 'No journal entries or transactions match \"$query\".';
  }

  @override
  String searchNotFoundPeriodBody(String query) {
    return 'No journal entries or transactions match \"$query\" in this period.';
  }

  @override
  String get voiceNote => 'Voice note';

  @override
  String get recordVoice => 'Record voice';

  @override
  String get recordAgain => 'Record again';

  @override
  String get recordingVoice => 'Recording voice...';

  @override
  String get transcription => 'Speech transcription';

  @override
  String get copyToStory => 'Copy to story';

  @override
  String get copiedToStory => 'Transcription copied to story';

  @override
  String get deleteVoiceConfirm => 'Delete this voice recording?';

  @override
  String get quickAddVoice => 'Voice note';

  @override
  String get quickAddVoiceSub => 'Record story & auto-transcribe';

  @override
  String get micPermissionRequired =>
      'Microphone permission is required to record voice.';

  @override
  String get chartDistribution => 'Categories';

  @override
  String get chartWeekly => 'Weekly';

  @override
  String get chartExpenseAnalysis => 'Expense Analysis';

  @override
  String get chartExpenseByCategory => 'Category Distribution';

  @override
  String get chartWeeklyTrend => 'Weekly Trend';

  @override
  String chartAllCategories(int count) {
    return 'All categories ($count)';
  }

  @override
  String get chartShowLess => 'Show less';

  @override
  String get chartAvgWeekly => 'Avg/week';

  @override
  String chartHighestWeek(int week) {
    return 'Highest: W$week';
  }

  @override
  String get prevMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get thisMonth => 'This month';

  @override
  String get totalExpense => 'Total Expense';

  @override
  String categoryCount(int count) {
    return '$count categories';
  }

  @override
  String get googleDriveConnected => 'Connected';

  @override
  String get googleDriveNotConnected => 'Not connected';

  @override
  String googleDriveLastBackup(String time) {
    return 'Last backup: $time';
  }

  @override
  String get googleDriveNever => 'Never backed up';

  @override
  String get googleDriveSheetsPreview => 'Sheets Preview';

  @override
  String get googleSignIn => 'Sign in with Google';

  @override
  String get googleSignInPrompt =>
      'Sign in with Google to automatically backup to Google Drive.';

  @override
  String get guestMode => 'Guest Mode (Offline)';

  @override
  String get guestModePrompt =>
      'Sign in with Google or server Email to backup your data.';

  @override
  String get settingsApp => 'App';

  @override
  String get settingsAppearance => 'Appearance & language';

  @override
  String get settingsFinanceSub => 'Wallets, categories, budgets';

  @override
  String get manageWalletsSub => 'Add, adjust balance, archive';

  @override
  String get settingsBackup => 'Backup & restore';

  @override
  String get settingsBackupDriveSub => 'Google Drive, export, import';

  @override
  String get settingsBackupLocalSub => 'Export and import files';

  @override
  String get settingsPinOn => 'PIN on';

  @override
  String get settingsPinBioOn => 'PIN and biometrics on';

  @override
  String get settingsPinOff => 'PIN off';

  @override
  String get settingsVersion => 'Version & updates';

  @override
  String get changePin => 'Change PIN';

  @override
  String get openBackup => 'Open backup';

  @override
  String get serverTagOff => 'Not signed in';

  @override
  String get driveNotConnected => 'Google Drive not connected';

  @override
  String get backupRangeHint =>
      'Period shown in the tables. Restore data is always complete.';

  @override
  String get disconnectDriveConfirm => 'Disconnect Google Drive?';

  @override
  String get disconnectDriveBody =>
      'Data on this device and backups in Drive are kept. Your server sign-in doesn\'t change.';

  @override
  String get stayConnected => 'Stay connected';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get backupFirst => 'Back up first';

  @override
  String get signOutAck => 'I understand data on this device will be removed';

  @override
  String get signOutAndDelete => 'Sign out and remove data';

  @override
  String get serverName => 'Nyawtat server';

  @override
  String get serverNotSignedIn => 'Not signed in, data isn\'t synced';

  @override
  String serverAutoSynced(String time) {
    return 'Auto sync · last $time';
  }

  @override
  String get connect => 'Connect';

  @override
  String get retry => 'Try again';

  @override
  String get serverSignInTitle => 'Sign in to server';

  @override
  String get serverRegisterTitle => 'Create server account';

  @override
  String get serverDriveStays =>
      'Google Drive stays connected. Your server account is separate from your Google account.';

  @override
  String get serverDataScope =>
      'Sent to the server: journal (text), transactions, wallets, categories, and budgets. Bills, wishes, plans, reminders, attachments, and voice recordings stay on this device only.';

  @override
  String get googleDriveOnlyHint =>
      'Google is for Drive backups only. Or use the server:';

  @override
  String get disconnectDrive => 'Disconnect Google Drive';

  @override
  String get disconnectDriveSub => 'Data on this device is kept';

  @override
  String get signOutServer => 'Sign out of server';

  @override
  String get signOutServerSub => 'Data on this device will be removed';

  @override
  String get signOutServerConfirm => 'Sign out of server?';

  @override
  String get signOutLocalOnly =>
      'Bills, wishes, plans, reminders, attachments, and voice recordings aren\'t on the server and will be lost. Back up first if you still need them.';

  @override
  String get rangeAll => 'All Time';

  @override
  String get rangeThisYear => 'This Year';

  @override
  String get rangeThisMonth => 'This Month';

  @override
  String get rangeCustom => 'Custom Range';

  @override
  String get rangeCustomFrom => 'From';

  @override
  String get rangeCustomTo => 'To';

  @override
  String get backupNow => 'Backup to Drive';

  @override
  String get backupNowSuccess => 'Successfully backed up to Google Drive!';

  @override
  String get backupNowLoading => 'Uploading to Drive...';

  @override
  String get openInSheets => 'Open in Sheets';

  @override
  String get restoreFromDrive => 'Restore from Drive';

  @override
  String get restoreFromDriveConfirm =>
      'The backup is merged into the data on this device. Newer notes on this device are not overwritten, and you stay signed in.';

  @override
  String get restoreFromDriveSuccess =>
      'Data successfully restored from Google Drive!';

  @override
  String get driveIncludeMedia => 'Include photos & audio';

  @override
  String driveIncludeMediaSub(int photos, int voices, String size) {
    return '$photos photos · $voices recordings · $size, uses your Drive space';
  }

  @override
  String get driveIncludeMediaOff =>
      'Only notes and transactions are backed up';

  @override
  String get driveWifiOnly => 'Upload media on Wi-Fi only';

  @override
  String get driveWifiOnlySub => 'Notes still upload on mobile data';

  @override
  String get driveFinding => 'Looking for a backup…';

  @override
  String get driveBackingUp => 'Backing up…';

  @override
  String get driveRestoring => 'Restoring…';

  @override
  String get driveKeepOpen => 'Keep Nyawtat open until this finishes.';

  @override
  String get driveStepData => 'Notes & transactions';

  @override
  String get driveStepPhotos => 'Photos';

  @override
  String get driveStepVoices => 'Voice recordings';

  @override
  String get driveStepDone => 'Done';

  @override
  String get driveStepWaiting => 'Waiting';

  @override
  String get driveStepWorking => 'Working…';

  @override
  String get driveCancel => 'Stop';

  @override
  String get driveSkipped => 'skipped';

  @override
  String get driveBackupDoneTitle => 'Backup saved';

  @override
  String get driveRestoreDoneTitle => 'Data restored';

  @override
  String get driveFailedTitle => 'Not finished';

  @override
  String get driveSavedWhere => 'Saved in the Nyawtat folder on Google Drive.';

  @override
  String driveBackupDoneMedia(int records, int photos, int voices) {
    return '$records records, $photos photos and $voices recordings are safe. Next time only new files are uploaded.';
  }

  @override
  String driveBackupDoneData(int records) {
    return '$records records are safe. Photos and audio were not included.';
  }

  @override
  String get driveWaitingWifi =>
      'Your notes are safe. Photos and audio were not uploaded on mobile data; back up again on Wi-Fi.';

  @override
  String driveRestoreDoneMedia(int records, int files) {
    return '$records records and $files photo and audio files are back.';
  }

  @override
  String driveRestoreDoneData(int records) {
    return '$records records are back.';
  }

  @override
  String driveMissingFiles(int count) {
    return '$count files were not found on Drive. The notes were restored without them.';
  }

  @override
  String driveLatestBackup(String time) {
    return 'Latest backup: $time';
  }

  @override
  String get driveDataSaved =>
      'Notes and transactions are already saved on Drive.';

  @override
  String get driveErrorOffline => 'No internet. Try again once connected.';

  @override
  String get driveErrorQuota =>
      'Google Drive is full. Free up space, or back up without photos and audio.';

  @override
  String get driveErrorNoBackup => 'There is no backup file on Google Drive.';

  @override
  String get driveErrorSignIn => 'Sign in to Google again, then retry.';

  @override
  String get driveErrorOther => 'Something went wrong. Try again.';

  @override
  String get localDataTitle => 'Local Storage';

  @override
  String get localBackup => 'Backup Data (Export)';

  @override
  String get localBackupSub =>
      'Save Excel (.xlsx) or Backup (.json) file to device, without photos and audio';

  @override
  String get localRestore => 'Restore / Import Data';

  @override
  String get localRestoreSub => 'Auto-detect Nyawtat or Money Manager file';

  @override
  String get formatExcel => 'Excel Report (.xlsx)';

  @override
  String get formatExcelDesc =>
      'Can be opened, analyzed, and printed in Google Sheets / Excel.';

  @override
  String get formatJson => 'Nyawtat Backup File (.json)';

  @override
  String get formatJsonDesc =>
      'Full backup with relational data for restoring to another device.';

  @override
  String get exportAction => 'Export & Share File';

  @override
  String get selectBackupFile => 'Select Backup File';

  @override
  String get selectBackupFileHint =>
      'Supports .json (Nyawtat) or .mmbak / .sqlite / .xlsx (Money Manager)';

  @override
  String get unsupportedFileFormat =>
      'Unsupported file format. Please select a .json backup or a Money Manager file.';

  @override
  String get addSubcategory => 'Subcategory';

  @override
  String allOfCategory(String name) {
    return 'All $name';
  }

  @override
  String subcategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategories',
      one: '1 subcategory',
    );
    return '$_temp0';
  }

  @override
  String newSubcategory(String parent) {
    return 'New subcategory in $parent';
  }

  @override
  String get editSubcategory => 'Edit subcategory';

  @override
  String subcategoryColorNote(String parent) {
    return 'Uses the color of $parent.';
  }

  @override
  String get greetingMorning => 'Good morning!';

  @override
  String get greetingNoon => 'Good afternoon!';

  @override
  String get greetingAfternoon => 'Good afternoon!';

  @override
  String get greetingEvening => 'Good evening!';

  @override
  String greetingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes today. Nice!',
      one: '1 note today. Nice!',
    );
    return '$_temp0';
  }

  @override
  String get greetingEmpty => 'No notes yet today. Let\'s start!';

  @override
  String get journalPromptTitle => 'Today\'s question';

  @override
  String get journalPromptAction => 'Write an answer ›';

  @override
  String get journalPrompt1 => 'What small thing made you smile today?';

  @override
  String get journalPrompt2 => 'What are you most grateful for today?';

  @override
  String get journalPrompt3 => 'Which purchase today was most worth it?';

  @override
  String get journalPrompt4 => 'What would you like to do better tomorrow?';

  @override
  String get journalPrompt5 => 'Who made your day a little lighter?';

  @override
  String get updateAvailableTitle => 'A new version is here!';

  @override
  String updateAvailableBody(String version, String size) {
    return 'Nyawtat $version is available$size. Your data stays safe when updating.';
  }

  @override
  String get updateDownload => 'Download';

  @override
  String get updateWhatsNew => 'What\'s new?';

  @override
  String get updateLater => 'Later';

  @override
  String updateDownloading(String version) {
    return 'Downloading $version…';
  }

  @override
  String updateDownloadProgress(String done, String total) {
    return '$done / $total · you can keep using the app';
  }

  @override
  String get updateCancel => 'Cancel';

  @override
  String get updateReadyTitle => 'Ready to install!';

  @override
  String get updateReadyBody =>
      'The file has been verified. Installing takes just a few seconds.';

  @override
  String get updateInstallNow => 'Install now';

  @override
  String updateWhatsNewTitle(String version) {
    return 'What\'s new in $version';
  }

  @override
  String updateReleased(String date) {
    return 'Released $date';
  }

  @override
  String get updateInstallHint =>
      'Downloaded inside the app, then Android asks you to confirm the install. The first time, allow \"Install unknown apps\" for Nyawtat. Your data stays safe.';

  @override
  String get updateDownloadAndInstall => 'Download & install';

  @override
  String get updateOpenRelease => 'Open release page';

  @override
  String get updateRemindLater => 'Remind me later';

  @override
  String get updateErrorNetwork =>
      'Download failed. Check your internet and try again.';

  @override
  String get updateErrorChecksum =>
      'The update file doesn\'t match the official release, so it wasn\'t installed.';

  @override
  String get updateErrorPermission =>
      'Allow Nyawtat to install apps, then tap Install now again.';

  @override
  String get updateErrorSource =>
      'The update file isn\'t from an official Nyawtat release.';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String updateLastChecked(String when) {
    return 'Last checked: $when';
  }

  @override
  String get updateCheckNow => 'Check for updates';

  @override
  String get updateChecking => 'Nyaw is checking…';

  @override
  String updateVersionAvailable(String version) {
    return 'Version $version available';
  }

  @override
  String get updateUpToDate => 'You\'re on the latest version';

  @override
  String get updateCheckFailed =>
      'Couldn\'t check. Check your internet connection.';

  @override
  String get updateAuto => 'Check for updates automatically';

  @override
  String get updateAutoSub => 'Once a day when online';

  @override
  String get updatePrivacyNote =>
      'Nyawtat only reads the release list on GitHub. No personal data is sent.';

  @override
  String get aboutReleases => 'Version history';

  @override
  String get aboutReleasesSub => 'What changed in each version';

  @override
  String get historyMine => 'Your version';

  @override
  String get historyUpdateHint => 'Update to get new features';

  @override
  String get historyView => 'View';

  @override
  String get historyOffline =>
      'This history is stored in the app (in Indonesian) and works offline.';

  @override
  String get aboutTester => 'Become a tester';

  @override
  String get aboutTesterSub => 'Get new versions first';

  @override
  String get updateSnoozed => 'Okay! Nyaw will remind you tomorrow.';

  @override
  String get games => 'Games';

  @override
  String get gamesSub => 'Feeling worn out? Take a short break with Nyaw.';

  @override
  String get gameWheel => 'Spin wheel';

  @override
  String get gameRps => 'Rock paper scissors';

  @override
  String get gameWheelFood => 'What to eat?';

  @override
  String get gameWheelDrink => 'What to drink?';

  @override
  String get gameWheelYesNo => 'Yes / No';

  @override
  String get gameWheelActivity => 'What to do?';

  @override
  String get gameWheelFoodDefaults =>
      'Fried rice|Meatball soup|Chicken noodles|Soto|Smashed chicken|Gado-gado';

  @override
  String get gameWheelDrinkDefaults =>
      'Iced coffee|Iced tea|Avocado juice|Water';

  @override
  String get gameWheelYesNoDefaults => 'Yes|No';

  @override
  String get gameWheelActivityDefaults =>
      'Read a book|Evening walk|Watch a movie|Take a nap|Tidy up';

  @override
  String get gameSpin => 'Spin';

  @override
  String get gameSpinAgain => 'Spin again';

  @override
  String get gameReady => 'Ready?';

  @override
  String get gameTapSpin => 'Tap Spin';

  @override
  String get gameSpinning => 'Spinning…';

  @override
  String get gameWait => 'Hold on';

  @override
  String get gameNyawPicks => 'Nyaw picks';

  @override
  String get gameRecordExpense => 'Record expense';

  @override
  String get gameWheelItems => 'Wheel options';

  @override
  String gameWheelCount(int count, int max) {
    return '$count of max $max';
  }

  @override
  String get gameWheelAddHint => 'Add an option, e.g. Pizza';

  @override
  String gameRemoveOption(String name) {
    return 'Remove $name';
  }

  @override
  String get gameWheelColors => 'Wheel colors';

  @override
  String get gameWheelPaletteRainbow => 'Rainbow';

  @override
  String get gameWheelPaletteAccent => 'Accent';

  @override
  String get gameWheelPalettePastel => 'Pastel';

  @override
  String get gameWheelPaletteSunset => 'Sunset';

  @override
  String get gameWheelPaletteOcean => 'Ocean';

  @override
  String get gameWheelPaletteForest => 'Forest';

  @override
  String get gameWheelPaletteCustom => 'Custom';

  @override
  String get gameWheelCustomHint =>
      'Tap a slice number, then pick its color. Colors repeat every 6 slices.';

  @override
  String gameWheelSlot(int n) {
    return 'Slice color $n';
  }

  @override
  String gameWheelUseColor(String hex) {
    return 'Use color $hex';
  }

  @override
  String get gameWheelOtherColor => 'Other color';

  @override
  String get gameWheelResetColors => 'Reset';

  @override
  String get gameWheelColorsNote =>
      'Applies to every wheel. With custom colors, text turns black or white to stay readable.';

  @override
  String get gameYou => 'You';

  @override
  String get gameRock => 'Rock';

  @override
  String get gameScissors => 'Scissors';

  @override
  String get gamePaper => 'Paper';

  @override
  String get gamePickHand => 'Pick your hand';

  @override
  String get gameCounting => 'Rock… paper… scissors!';

  @override
  String get gameWin => 'You win!';

  @override
  String get gameLose => 'Nyaw wins';

  @override
  String get gameTie => 'Tie, try again';

  @override
  String get gameTieLabel => 'Tie';

  @override
  String get gameScore => 'Score';

  @override
  String get gameResetScore => 'Reset';

  @override
  String get gameHubTitle => 'Time to unwind';

  @override
  String get gameHubHint =>
      'Feeling worn out? Play a little with Nyaw, then get back to it.';

  @override
  String get gameHubFootnote =>
      'Scores and records stay on your phone and are not synced.';

  @override
  String get gameRest => 'Take a break';

  @override
  String get gameRestAll => 'All games';

  @override
  String get gameShortWheel => 'Wheel';

  @override
  String get gameShortRps => 'RPS';

  @override
  String get gameShortMemory => 'Cards';

  @override
  String get gameShortPrompt => 'Ideas';

  @override
  String get gameWheelDesc => 'Can\'t decide what to eat? Let the wheel pick.';

  @override
  String get gameRpsDesc => 'Test your luck against Nyaw, scores are counted.';

  @override
  String get gameMemory => 'Memory cards';

  @override
  String get gameMemoryDesc => 'Match the pairs of Nyaw poses.';

  @override
  String get gameMemorySub => 'Match 6 pairs of Nyaw poses.';

  @override
  String gameMemoryRecord(int moves) {
    return 'Record $moves moves';
  }

  @override
  String get gameMoves => 'Moves';

  @override
  String get gamePairs => 'Pairs';

  @override
  String get gameBest => 'Record';

  @override
  String gameMemoryDone(int moves) {
    return 'Done in $moves moves';
  }

  @override
  String gameMemoryNewBest(int moves) {
    return 'New record: $moves moves!';
  }

  @override
  String gameMemoryBestLine(int moves) {
    return 'Your best is $moves moves.';
  }

  @override
  String get gamePlayAgain => 'Play again';

  @override
  String get gameReshuffle => 'Reshuffle';

  @override
  String gameCardClosed(int n) {
    return 'Face-down card $n';
  }

  @override
  String get gameCardOpen => 'Face-up card';

  @override
  String get gamePrompt => 'Shuffle a question';

  @override
  String get gamePromptDesc => 'Not sure what to write? Pick an idea.';

  @override
  String get gamePromptLabel => 'A question for you';

  @override
  String get gamePromptShuffle => 'Shuffle again';

  @override
  String get gamePromptWrite => 'Write the answer';

  @override
  String get gamePromptNote =>
      'The question becomes the title of a new journal entry, which you can change. Nothing is saved until you press Save.';

  @override
  String get gamePromptGratitude => 'Gratitude';

  @override
  String get gamePromptReflection => 'Reflection';

  @override
  String get gamePromptRelax => 'Relaxed';

  @override
  String get gamePromptDreams => 'Dreams';

  @override
  String get gamePromptGratitudeList =>
      'What small thing made you smile today?|Who would you like to thank today, and why?|What simple thing are you grateful for this week?|What was the best thing you ate today?|Whose presence made your day lighter?|What did your body let you do today that deserves thanks?|What unexpected thing turned out to be nice today?|Which object around you quietly makes your life easier?|What small kindness did you receive recently?|Which place makes you feel calm, and why are you thankful for it?|What went better than expected this morning?|Which teacher or friend\'s lesson still stays with you?|Which old memory still warms you up?|What problem once felt heavy but is behind you now?|What do you have now that used to be only a wish?|Which sound, smell, or view did you enjoy most today?|What opportunity came your way this week that you appreciate?|Which small comfort do you forget about, like clean water or a soft bed?|Who supports you quietly without being asked?|What did your last mistake teach you that you can be thankful for?|Which part of your routine do you actually like?|What was the last kind word you heard?|What made you feel like you had enough today?|If you wrote a thank-you letter to yourself, what would it say?';

  @override
  String get gamePromptReflectionList =>
      'What did you learn today?|If you could redo today, what would you do differently?|What drained your energy the most this week?|What is one thing you want to let go of?|When did you last feel completely like yourself?|Which decision are you putting off, and what holds you back?|What have you been avoiding lately, and why?|What do you do only out of habit, not because you want to?|What do you actually need right now, rather than just want?|Which word best describes this week, and why?|Which small habit affects your mood the most?|When did you feel most energized today?|Which conversation is still on your mind?|What do you regret, and what can you do about it?|What boundary do you need to set with others or yourself?|What are you proud of this month, however small?|Which task has felt most meaningful lately?|What are you worried about, and how likely is it really?|If you advised yourself a year ago, what would you say?|What is making you rush, and is it necessary?|Who do you need to call or apologize to?|What do you want to do less of starting tomorrow?|What pattern do you notice when your money runs out quickly?|What is one small step you can take this week?';

  @override
  String get gamePromptRelaxList =>
      'If today were a song, what would its title be?|Tell about one funny conversation today.|If tomorrow were a day off, where would you go?|What made you laugh most recently?|If today were a movie, what genre and title would it be?|Which snack would go best with today?|If you had one free hour with no interruptions, what would you do?|Which animal best matches your mood right now?|What color suits your day, and why?|Who would you have lunch with if you could pick anyone?|What quirky habit of yours do you secretly like?|Which song have you been replaying lately?|If you had a tiny but useful superpower, what would it be?|What is your favorite snack spot, and what do you usually order?|Tell about the most absurd thing you saw this week.|If Nyaw could spend the whole day with you, what would you two do?|What is the coziest thing to do when it rains?|If your life had a soundtrack, what would the opening song be?|What show or book do you want to finish?|If you opened a tiny shop, what would you sell?|If today had no budget but you could buy only one thing, what would it be?|Which childhood game do you miss most?|If you could sleep in tomorrow, what would you hope to dream?|What makes a weekend feel like a weekend to you?';

  @override
  String get gamePromptDreamsList =>
      'What is one thing you want to achieve this month?|If money were no issue, what would you buy first?|Who do you want to be in five years?|What good habit do you want to start?|Which skill do you want to master this year?|Which city or country do you want to visit, and why?|What does a perfect day look like to you, from waking up to sleeping?|What do you want to save for, and how long are you willing to wait?|If you could change one thing in your life right now, what would it be?|What kind of home do you dream of?|Which small project do you want to start before the year ends?|Who do you want to meet or reconnect with?|What do you want to teach others someday?|If failing were impossible, what would you try?|Which experience do you want to have once in your life?|What do you want to remember about this year?|Which book do you want to read or write?|Describe your ideal job in one sentence.|Which fear do you want to overcome?|Which bad habit do you want to replace with a better one?|What is your nearest financial goal?|What do you want to do with family or friends this year?|What would you like to tell yourself five years from now?|Which old dream do you still want to bring back to life?';

  @override
  String get updateCheckNotFound =>
      'No release found on GitHub yet. Try again later.';

  @override
  String get updateCheckRateLimited =>
      'Checked too often. Try again in a few minutes.';

  @override
  String get updateCheckServer => 'GitHub is having problems. Try again later.';

  @override
  String get calPrevMonth => 'Previous month';

  @override
  String get calNextMonth => 'Next month';

  @override
  String get calHint => 'Tap a date to see that day\'s transactions.';

  @override
  String get calShowAllDays => 'Show all days';

  @override
  String get calOut => 'Out';

  @override
  String get calIn => 'In';

  @override
  String get calDayEmpty => 'No transactions on this date.';

  @override
  String get calRecord => 'Record';

  @override
  String get calNoData => 'no data yet';

  @override
  String get remSection => 'REMINDERS FROM YOUR STORY';

  @override
  String get remNone =>
      'No date or time in your story yet. Mention a plan and Nyaw will offer a reminder here.';

  @override
  String get remDetected => 'Event detected';

  @override
  String get remWillRemind => 'Will remind you';

  @override
  String get remAllDay => 'All day';

  @override
  String get remTomorrow => 'Tomorrow';

  @override
  String remDaysLeft(int days) {
    return 'in $days days';
  }

  @override
  String get remAmbiguous => 'The time is unclear. Which one do you mean?';

  @override
  String remMismatch(String date, String actual, String said) {
    return '$date falls on $actual, not $said. Nyaw uses the date.';
  }

  @override
  String get remAccept => 'Remind me';

  @override
  String get remEdit => 'Edit';

  @override
  String get remDismiss => 'Ignore';

  @override
  String remActive(String lead) {
    return 'Reminder on · $lead';
  }

  @override
  String get remLeadAt => 'at the event';

  @override
  String get remLeadHour => '1 hour before';

  @override
  String get remLeadDay => '1 day before';

  @override
  String get remLeadMorning => 'that morning, 07:00';

  @override
  String get remLeadMorningShort => 'that morning';

  @override
  String get remPrivacy => 'Recognized on your own phone, no internet.';

  @override
  String get remEditTitle => 'Edit reminder';

  @override
  String get remEditSub => 'Fix it if Nyaw guessed wrong.';

  @override
  String get remFieldTitle => 'Event title';

  @override
  String get remFieldDate => 'Date';

  @override
  String get remFieldTime => 'Time';

  @override
  String get remFieldLead => 'Remind me';

  @override
  String get remSave => 'Save reminder';

  @override
  String get remDefaultTitle => 'Event';

  @override
  String get remPermTitle => 'Allow notifications?';

  @override
  String get remPermBody =>
      'So Nyawtat can remind you on time. Asked only once.';

  @override
  String get remPermHint =>
      'Without permission, events are still saved and shown on Today, but there are no notifications.';

  @override
  String get remPermLater => 'Not now';

  @override
  String get remPermAllow => 'Allow';

  @override
  String get remUpcoming => 'Upcoming events';

  @override
  String get remDenied =>
      'Notifications are not allowed, so events only appear in this list.';

  @override
  String get remAllowButton => 'Allow notifications';

  @override
  String remLeadLine(String lead) {
    return 'Reminds you $lead';
  }

  @override
  String remFrom(String date) {
    return 'From the entry on $date';
  }

  @override
  String get remDelete => 'Delete reminder';

  @override
  String get remClose => 'Close';

  @override
  String get remNotifHour => 'In 1 hour';

  @override
  String get remNotifNow => 'Now';

  @override
  String remCreated(int count) {
    return '$count reminders created';
  }

  @override
  String get fbTitle => 'Send feedback';

  @override
  String get fbSub => 'Report a bug or suggest a feature';

  @override
  String get fbBug => 'Report a bug';

  @override
  String get fbFeature => 'Suggest a feature';

  @override
  String get fbArea => 'Part of the app';

  @override
  String get fbAreaReminders => 'Reminders';

  @override
  String get fbAreaBackup => 'Backup & sync';

  @override
  String get fbAreaOther => 'Other';

  @override
  String get fbBugTitle => 'What went wrong?';

  @override
  String get fbBugTitleHint => 'e.g. Report chart does not show';

  @override
  String get fbBugBody => 'Describe the steps';

  @override
  String get fbBugBodyHint =>
      'Which page you opened, what you tapped, then what happened';

  @override
  String get fbFeatureTitle => 'What feature would you like?';

  @override
  String get fbFeatureTitleHint => 'e.g. Weekly summary widget';

  @override
  String get fbFeatureBody => 'Why would it help you?';

  @override
  String get fbFeatureBodyHint => 'Tell us when you would need it';

  @override
  String get fbTitleError => 'Enter at least 5 characters.';

  @override
  String get fbBodyError => 'Enter at least 10 characters.';

  @override
  String get fbSeverity => 'How disruptive is it?';

  @override
  String get fbSevLow => 'Minor';

  @override
  String get fbSevMedium => 'Moderate';

  @override
  String get fbSevHigh => 'Severe';

  @override
  String get fbDevice => 'Include device info';

  @override
  String get fbDeviceSub => 'App version, system version, and device model';

  @override
  String get fbPrivacy =>
      'Sent from your own email, so the maker of Nyawtat can see your address. Your journal and money data are not included. Do not write amounts or your PIN here.';

  @override
  String get fbOpenMail => 'Open email app';

  @override
  String get fbPreview => 'See what will be sent';

  @override
  String get fbPreviewTitle => 'What will be sent';

  @override
  String get fbNoTitle => '(no title yet)';

  @override
  String get fbNoBody => '(no details yet)';

  @override
  String get fbPreviewSub =>
      'Only this text. You can still edit it in your email app.';

  @override
  String get fbTo => 'To';

  @override
  String get fbSubject => 'Subject';

  @override
  String get fbClose => 'Close';

  @override
  String get fbNoMail => 'No email app found';

  @override
  String get fbNoMailSub =>
      'Copy the text, then send it from any email to this address.';

  @override
  String get fbCopyAddress => 'Copy address';

  @override
  String get fbCopyText => 'Copy text';

  @override
  String get fbCopied => 'Copied';

  @override
  String get fbDoneTitle => 'Did you press send in your email?';

  @override
  String get fbDoneBody => 'If so, thank you! If not, your text is still here.';

  @override
  String get fbDoneSent => 'Sent';

  @override
  String get fbDoneAgain => 'Open email again';

  @override
  String get fbDoneEdit => 'Edit text';

  @override
  String get fbDiscardTitle => 'Discard this feedback?';

  @override
  String get fbDiscardBody => 'Your text has not been sent and will be lost.';

  @override
  String get fbDiscard => 'Discard';

  @override
  String get fbKeep => 'Keep writing';

  @override
  String fbMailArea(String area) {
    return 'Area: $area';
  }

  @override
  String fbMailSeverity(String level) {
    return 'Severity: $level';
  }

  @override
  String get planTitle => 'Daily plan';

  @override
  String get planTomorrow => 'Tomorrow';

  @override
  String get planTodayTitle => 'Today\'s plan';

  @override
  String planSummary(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get planNone => 'No plans yet';

  @override
  String get planAll => 'All';

  @override
  String planMore(int count) {
    return '+$count more';
  }

  @override
  String get planAllDone => 'All of today\'s plans are done. Nice!';

  @override
  String planPercent(int percent) {
    return '$percent percent done';
  }

  @override
  String get planTomorrowAsk => 'What will you do tomorrow?';

  @override
  String get planTomorrowTitle => 'Tomorrow\'s plan';

  @override
  String get planTomorrowNone => 'Nothing planned for tomorrow';

  @override
  String planTomorrowCount(int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans',
      one: '1 plan',
    );
    return '$_temp0 · $day';
  }

  @override
  String get planHint => 'e.g. Morning workout';

  @override
  String get planAddToday => 'Add a plan for today';

  @override
  String get planAddTomorrow => 'Add a plan for tomorrow';

  @override
  String planLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count earlier plans are',
      one: '1 earlier plan is',
    );
    return '$_temp0 not done';
  }

  @override
  String get planLeftKeep => 'Leave it';

  @override
  String get planMoveToday => 'Move to today';

  @override
  String get planMoveTomorrow => 'Move to tomorrow';

  @override
  String planCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String planDoneCount(int done, int total) {
    return '$done/$total done';
  }

  @override
  String get planEmptyToday => 'Nothing planned for today.';

  @override
  String get planEmptyTomorrow =>
      'Write what you want to do tomorrow. Tomorrow the list shows up on Today.';

  @override
  String get planWeek => '7-day progress';

  @override
  String planWeekDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0 complete';
  }

  @override
  String get planEdit => 'Edit plan';

  @override
  String get planField => 'Plan';

  @override
  String planMenu(String title) {
    return 'Edit $title';
  }

  @override
  String get planCard => 'Plans';

  @override
  String get planCardEmpty =>
      'What will you do today or tomorrow? Start with one small thing.';

  @override
  String get planCreate => 'Make a plan';

  @override
  String get planWhen => 'For when?';

  @override
  String get planTodayAsk => 'What will you do today?';

  @override
  String get planAddToList => 'Add to the list';

  @override
  String planUndo(String title) {
    return 'Undo $title';
  }

  @override
  String get planDone => 'Done';

  @override
  String get planSwipeTomorrow => 'Swipe: tomorrow';

  @override
  String get planSwipeToday => 'Swipe: today';

  @override
  String get planSeeToday => 'See today\'s plan';

  @override
  String get planSeeTomorrow => 'See tomorrow\'s plan';

  @override
  String get xlSheetSummary => 'Summary';

  @override
  String get xlTitle => 'Nyawtat summary';

  @override
  String get xlAsOf => 'Data as of';

  @override
  String get xlPickMonth => 'Pick a month';

  @override
  String get xlPickMonthHint => '‹ change with the dropdown';

  @override
  String get xlSelectedMonth => 'Selected month';

  @override
  String get xlValue => 'Value';

  @override
  String get xlNet => 'Net';

  @override
  String get xlAvgPerDay => 'Average spending per day';

  @override
  String get xlTxCount => 'Number of transactions';

  @override
  String get xlTotalBalance => 'Total wallet balance';

  @override
  String get xlPerMonth => 'By month';

  @override
  String get xlByCategory => 'Spending by category';

  @override
  String get xlShare => 'Share';

  @override
  String get xlOthers => 'Others (combined)';

  @override
  String get xlMoodOfMonth => 'Journal mood (selected month)';

  @override
  String get xlEntryCount => 'Entries';

  @override
  String get xlFilterTotal =>
      'Totals follow the filter (Amount = in − out, transfers excluded)';

  @override
  String get xlIn => 'In';

  @override
  String get xlOut => 'Out';

  @override
  String get xlMainCategory => 'Main category';

  @override
  String get xlChange => 'Change';

  @override
  String get xlBalanceBefore => 'Balance before period';

  @override
  String get xlBalanceEnd => 'Balance at period end';

  @override
  String get xlTotal => 'Total';

  @override
  String get xlBudgetMonth => 'Budget month';

  @override
  String get xlUsedPercent => 'Used %';

  @override
  String get xlChartCategory => 'Spending in selected month';

  @override
  String get xlChartMonthly => 'Income and spending by month';

  @override
  String get xlChartMood => 'Journal mood';

  @override
  String get xlChartWallet => 'Balance by wallet';

  @override
  String get xlChartBudget => 'Limit and spent';

  @override
  String get xlMillion => 'M';

  @override
  String get xlLimit => 'Limit';

  @override
  String moreCount(int count) {
    return '+$count more';
  }

  @override
  String get noteEditAction => 'Edit note';

  @override
  String get noteKeyboard => 'Type';

  @override
  String get noteToolMoney => 'Money';

  @override
  String get noteToolPhoto => 'Photo';

  @override
  String get noteToolRecord => 'Record';

  @override
  String get noteToolRecordAgain => 'Redo';

  @override
  String get noteToolDictate => 'Dictate';

  @override
  String get noteToolTag => 'Tag';

  @override
  String get noteAddTime => '+ Time';

  @override
  String get noteMoodAsk => 'How do you feel?';

  @override
  String get noteMoodUndo => 'Tap again to clear your choice.';

  @override
  String get noteTagHint => 'e.g. friends, work';

  @override
  String get noteTagLabel => 'Tags (separate with commas)';

  @override
  String get noteTagEmpty => 'No tags yet.';

  @override
  String noteTagRemove(String tag) {
    return 'Remove tag $tag';
  }

  @override
  String notePhotoLabel(int n) {
    return 'View photo $n';
  }

  @override
  String get notePhotoRemove => 'Remove photo';

  @override
  String get notePhotoMax => '10 images at most';

  @override
  String get noteDiscardTitle => 'Save this note?';

  @override
  String get noteDiscardBody => 'You have unsaved changes.';

  @override
  String get noteKeepWriting => 'Keep writing';

  @override
  String get noteDiscard => 'Discard';

  @override
  String get noteTxPanel => 'Transactions from this note';

  @override
  String get noteTxEmpty =>
      'Write an amount in your story in Indonesian, for example “kopi 25rb pakai GoPay”. Nyaw offers it as a transaction, so you only write it once.';

  @override
  String get noteTxRecord => 'Record';

  @override
  String get noteTxRecordAll => 'Record all';

  @override
  String get noteTxRecorded => 'Added';

  @override
  String get noteTxExists => 'Already there';

  @override
  String get noteTxDismiss => 'Don’t record';

  @override
  String noteTxCount(int count) {
    return '$count transactions';
  }

  @override
  String noteTxSaved(int count) {
    return '$count transactions recorded';
  }

  @override
  String get noteTxNew => 'New';

  @override
  String get noteTxWithSave => 'saved with note';

  @override
  String get noteTxAdd => 'Add transaction';

  @override
  String get noteTxEdit => 'Edit transaction';

  @override
  String get noteTxWhen =>
      'Date and time follow this note. Recorded when the note is saved.';

  @override
  String get noteTxNone => 'None yet';

  @override
  String get noteTxReceipt => 'Receipt (optional)';

  @override
  String get noteTxReceiptFromNote => 'Use a photo from this note';

  @override
  String noteTxPhotoN(int n) {
    return 'Photo $n';
  }

  @override
  String get noteTxPhotoFree => 'Not used yet';

  @override
  String noteTxPhotoUsed(String name) {
    return 'Used by $name';
  }

  @override
  String noteTxPhotoPick(int n) {
    return 'Use photo $n as the receipt';
  }

  @override
  String get noteTxCamera => 'Camera';

  @override
  String get noteTxGallery => 'Gallery';

  @override
  String noteTxReceiptFromPhoto(int n) {
    return 'Photo $n from this note. It stays in the note too.';
  }

  @override
  String get noteTxReceiptOwn => 'Saved only with the transaction.';

  @override
  String get noteTxReceiptView => 'View receipt';

  @override
  String get noteTxReceiptRemove => 'Remove receipt';

  @override
  String noteTxReceiptTag(int n) {
    return 'receipt photo $n';
  }

  @override
  String get noteTxReceiptAny => 'has receipt';

  @override
  String get noteNoWallet =>
      'Create a wallet in Money first to record transactions.';

  @override
  String payCycleLine(String range) {
    return 'Pay cycle $range';
  }

  @override
  String get allowanceTitle => 'Safe to spend today';

  @override
  String get allowanceSet => 'Set';

  @override
  String get allowanceSafe => 'On track';

  @override
  String get allowanceNear => 'Almost used';

  @override
  String get allowanceOver => 'Over';

  @override
  String allowanceSpentToday(String amount) {
    return 'Spent today $amount';
  }

  @override
  String allowanceLeft(String left, String tomorrow) {
    return '$left left today. If you don\'t spend it, tomorrow\'s allowance becomes $tomorrow.';
  }

  @override
  String allowanceOverLine(String amount, String tomorrow) {
    return '$amount over today\'s allowance. Tomorrow\'s drops to $tomorrow.';
  }

  @override
  String allowanceLastDay(String left) {
    return '$left left today. Payday is tomorrow and a new cycle starts.';
  }

  @override
  String allowanceLastDayOver(String amount) {
    return '$amount over today\'s allowance. Payday is tomorrow and a new cycle starts.';
  }

  @override
  String allowanceRemaining(String amount, int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$amount of the target left for $_temp0 until payday on $date.';
  }

  @override
  String allowanceTrack(int pct) {
    return '$pct percent of today\'s allowance used';
  }

  @override
  String get allowanceEmpty =>
      'Set a target per pay cycle to see how much is safe to spend each day.';

  @override
  String get budgetTargetTitle => 'Spending target';

  @override
  String get periodWeekly => 'Weekly';

  @override
  String get periodMonthly => 'Monthly';

  @override
  String budgetOfTarget(String amount) {
    return 'of $amount';
  }

  @override
  String get budgetNoTarget => 'no target yet';

  @override
  String budgetLeftLine(String amount) {
    return 'Left: $amount';
  }

  @override
  String budgetOverLine(String amount) {
    return 'Over by $amount';
  }

  @override
  String get budgetNear => 'Near the limit';

  @override
  String get budgetExceeded => 'Target exceeded';

  @override
  String get budgetSetHint => 'Tap \"Set\" to add a target.';

  @override
  String get budgetSheetSub =>
      'The monthly target and daily safe-to-spend follow your pay cycle.';

  @override
  String get targetWeekly => 'Weekly target';

  @override
  String get targetMonthly => 'Monthly target (per pay cycle)';

  @override
  String get payday => 'Payday';

  @override
  String get paydayEarlier => 'Earlier payday';

  @override
  String get paydayLater => 'Later payday';

  @override
  String get paydayThisCycle => 'This cycle';

  @override
  String get paydayNote =>
      'Day 1 = calendar month. If the day doesn\'t exist in a month, the last day is used.';

  @override
  String get splitHelper => '50/30/20 helper';

  @override
  String get splitHelperSub => 'From monthly take-home pay';

  @override
  String get salary => 'Take-home pay';

  @override
  String get splitNeeds => 'Needs 50%';

  @override
  String get splitWants => 'Wants 30%';

  @override
  String get splitSave => 'Savings 20% (not spent)';

  @override
  String splitUse(String amount) {
    return 'Use $amount as the monthly target';
  }

  @override
  String get cardBalanceLabel => 'Balance';

  @override
  String get cardTapHint => 'Tap a card to see its activity';

  @override
  String get walletManageOrder => 'Reorder & archive';

  @override
  String get seeAll => 'All';

  @override
  String walletActivity(String name) {
    return '$name activity';
  }

  @override
  String walletOpenActivity(String name) {
    return 'Open $name activity';
  }

  @override
  String walletCloseActivity(String name) {
    return 'Close $name activity';
  }

  @override
  String get walletActLook => 'Appearance';

  @override
  String get walletRecentTx => 'RECENT TRANSACTIONS';

  @override
  String get walletNoTx => 'No transactions in this wallet yet.';

  @override
  String get coverTitle => 'Card appearance';

  @override
  String coverWalletLine(String name) {
    return 'Wallet $name';
  }

  @override
  String get coverStyle => 'Card style';

  @override
  String get coverColor => 'Color';

  @override
  String get coverGradient => 'Gradient';

  @override
  String get coverImage => 'Image';

  @override
  String get coverPickPhoto => 'Use a photo of your card';

  @override
  String get coverReplacePhoto => 'Replace card photo';

  @override
  String get coverOrSample => 'Or use a sample:';

  @override
  String get coverAdjust => 'Adjust photo';

  @override
  String get coverZoom => 'Zoom';

  @override
  String get coverPosition => 'Move up–down';

  @override
  String get coverRemovePhoto => 'Remove photo';

  @override
  String get coverTextTitle => 'Text on the card';

  @override
  String get coverTextFull => 'Name + balance';

  @override
  String get coverTextBalance => 'Balance only';

  @override
  String get coverTextNone => 'No text';

  @override
  String get coverTextHint =>
      'Use \"Balance only\" if the card photo already shows the bank logo.';

  @override
  String get coverBlur => 'Blur card number';

  @override
  String get coverBlurSub => 'Cover the number row with a blur';

  @override
  String get coverBlurPos => 'Blur position';

  @override
  String get coverHideBalance => 'Hide balance on card';

  @override
  String get coverHideBalanceSub => 'Balance shows as dots on this card';

  @override
  String get coverPrivacy =>
      'Photograph only the front of the card, never the back (it has the CVV). The photo is processed and stored on this phone only, never synced or backed up. On other phones, the card uses the design or color you picked.';

  @override
  String coverPreview(String name) {
    return 'Card preview for $name';
  }

  @override
  String get presetHijau => 'Green';

  @override
  String get presetBiru => 'Blue';

  @override
  String get presetUngu => 'Purple';

  @override
  String get presetMerah => 'Red';

  @override
  String get presetCokelat => 'Brown';

  @override
  String get presetArang => 'Charcoal';

  @override
  String get presetTeal => 'Teal';

  @override
  String get presetZaitun => 'Olive';

  @override
  String get presetHutan => 'Forest';

  @override
  String get presetLaut => 'Ocean';

  @override
  String get presetBara => 'Ember';

  @override
  String get presetAnggur => 'Grape';

  @override
  String get presetMalam => 'Night';

  @override
  String get presetMawar => 'Rose';

  @override
  String get presetKopi => 'Coffee';

  @override
  String get presetLumut => 'Moss';

  @override
  String get presetKartu => 'Classic blue';

  @override
  String get presetOmbak => 'Waves';

  @override
  String get presetBatik => 'Batik';

  @override
  String get presetSenja => 'Dusk';

  @override
  String get presetTitan => 'Titanium';

  @override
  String get presetEmas => 'Gold';

  @override
  String get presetHitam => 'Black';

  @override
  String get presetSamudra => 'Ocean';

  @override
  String get presetZamrud => 'Emerald';

  @override
  String get presetSegar => 'Fresh green';

  @override
  String get presetViolet => 'Violet dots';

  @override
  String get presetLangit => 'Sky blue';

  @override
  String get presetJingga => 'Orange';

  @override
  String get presetMarun => 'Maroon';

  @override
  String get presetHolo => 'Holographic';

  @override
  String get presetParang => 'Parang';

  @override
  String get presetKawung => 'Kawung';

  @override
  String get presetNeon => 'Neon lines';

  @override
  String get coverTabDesign => 'Design';

  @override
  String get coverTabPhoto => 'Card photo';

  @override
  String coverSuggested(String name) {
    return 'Suggested for $name';
  }

  @override
  String get coverGroupBank => 'Bank & debit';

  @override
  String get coverGroupEwallet => 'E-wallet & e-money';

  @override
  String get coverGroupMotif => 'Patterns';

  @override
  String get coverDesignNote =>
      'Designs in this tab are made by Nyawtat, with no bank logos. Want it to look exactly like your card? Use Card photo.';

  @override
  String get coverTabTemplate => 'Template';

  @override
  String get coverTemplateNote =>
      'The BCA, GoPay, and ShopeePay logos are trademarks of their respective owners. Nyawtat is not affiliated with any bank or e-wallet.';

  @override
  String get coverSolid => 'Solid colors';

  @override
  String get coverScan => 'Photograph your card';

  @override
  String get coverScanSub =>
      'Edges are detected, then cropped and straightened automatically';

  @override
  String get coverGallery => 'Choose from gallery';

  @override
  String get coverGallerySub => 'A card photo you already have';

  @override
  String get coverReading => 'Looking for the card number to blur…';

  @override
  String get coverScanDone => 'Card straightened. Card number blurred.';

  @override
  String get coverNumberBlurred => 'Card number blurred.';

  @override
  String get coverNumberNotFound =>
      'Couldn\'t read the card number. Move the blur band if needed.';

  @override
  String get coverScanUnavailable =>
      'The card scanner isn\'t available on this phone yet. Try choosing from the gallery.';

  @override
  String get cardTipTitle => 'Make it look like your real card';

  @override
  String get cardTipBody =>
      'Tap a card, then Appearance: pick a design or photograph your own card.';

  @override
  String get cardTipClose => 'Dismiss tip';

  @override
  String get receiptScan => 'Scan receipt';

  @override
  String get receiptScanSub =>
      'Amount, store, date, and category fill in by themselves';

  @override
  String get receiptOnDevice =>
      'Receipts are read on this phone, never sent to a server.';

  @override
  String get receiptCamera => 'Take a photo';

  @override
  String get receiptCameraSub => 'Open the camera';

  @override
  String get receiptGallery => 'Choose from gallery';

  @override
  String get receiptGallerySub => 'A receipt photo or a screenshot';

  @override
  String get receiptShareHint =>
      'From a payment app? Tap Share there, then pick Nyawtat.';

  @override
  String get receiptDetach => 'Remove receipt photo';

  @override
  String get receiptReading => 'Reading receipt';

  @override
  String get receiptReadingStep => 'Looking for the total, store, and date…';

  @override
  String get receiptSavedSub =>
      'Filled in from the receipt. Take a quick look.';

  @override
  String get receiptPhoto => 'Receipt';

  @override
  String get receiptPhotoOn => 'Photo attached';

  @override
  String get receiptEdit => 'Edit';

  @override
  String get receiptDone => 'Done';

  @override
  String get receiptUndo => 'Undo';

  @override
  String get receiptUndone => 'Transaction undone';

  @override
  String get receiptAnother => 'Scan another';

  @override
  String get receiptUnreadable => 'Couldn\'t read the receipt';

  @override
  String get receiptUnreadableSub => 'Try another photo like this:';

  @override
  String get receiptTipLight => 'Flatten the receipt in good light';

  @override
  String get receiptTipTotal => 'Make sure the total is in the photo';

  @override
  String get receiptTipLong => 'Long receipt? Just photograph the total';

  @override
  String get receiptRetake => 'Retake photo';

  @override
  String get receiptManual => 'Fill in myself';

  @override
  String get receiptManualNote =>
      'If you fill it in yourself, the photo stays attached.';

  @override
  String get receiptDuplicate => 'This receipt is already recorded';

  @override
  String get receiptDuplicateSub =>
      'A transaction has the same total and time.';

  @override
  String get receiptDuplicateSkip => 'Don\'t record again';

  @override
  String get receiptDuplicateKeep => 'Record anyway';

  @override
  String get receiptPickTotal =>
      'There are several totals. Which one is right?';

  @override
  String get receiptCheckTotal => 'Please check the total first.';

  @override
  String get receiptComputed => 'Calculated';

  @override
  String get receiptNotSaved => 'Not saved yet';

  @override
  String get receiptPickWallet =>
      'We couldn\'t tell which wallet paid. Pick one first.';

  @override
  String receiptWalletMissing(String app) {
    return 'Paid with $app, but there\'s no wallet for it yet. Pick a wallet first.';
  }

  @override
  String get receiptAttached => 'Receipt attached';

  @override
  String get receiptFilled => 'Filled in from the receipt';

  @override
  String get receiptReplace => 'Replace';

  @override
  String get segOut => 'Out';

  @override
  String get segIn => 'In';

  @override
  String get segMove => 'Move';

  @override
  String get quickHint => 'coffee 28 gopay\nsalary 8jt bca';

  @override
  String quickReadCount(int count) {
    return 'Read · $count transactions';
  }

  @override
  String quickSave(int count) {
    return 'Save $count transactions';
  }

  @override
  String quickSaved(int count) {
    return '$count transactions recorded';
  }

  @override
  String get quickTip =>
      'Type like a chat: name, amount (28 = 28k, 8jt = 8M), then wallet. One line per transaction.';

  @override
  String get quickFullForm => 'Need details? Open the full form';

  @override
  String get quickPickCategory => 'Pick a category';

  @override
  String get quickNeedTarget => 'Name the target wallet';

  @override
  String get navHome => 'Home';

  @override
  String get navMoneyShort => 'Money';

  @override
  String get navInsight => 'Insight';

  @override
  String homeHello(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeSafeToday => 'Safe to spend today';

  @override
  String homeEnoughFor(String amount, int days) {
    return '$amount lasts $days more days until payday';
  }

  @override
  String homeOverToday(String amount) {
    return '$amount over today\'s allowance. Tomorrow\'s allowance adjusts.';
  }

  @override
  String get homeOutToday => 'Spent today';

  @override
  String homeBudgetMonth(String month) {
    return '$month budget';
  }

  @override
  String homeBudgetUsed(int pct) {
    return '$pct% used';
  }

  @override
  String get homeBudgetNone => 'Not set';

  @override
  String get homeSetTarget => 'Set a target';

  @override
  String get homeQuickHint => 'Quick entry: coffee 28 gopay';

  @override
  String get missionsTitle => 'Today\'s missions';

  @override
  String levelXp(int level, int xp) {
    return 'Lv $level · $xp XP';
  }

  @override
  String get missionRecordAll => 'Record all spending';

  @override
  String missionFrugal(String amount) {
    return 'Snacks under $amount';
  }

  @override
  String get missionJournal => 'Write one journal note';

  @override
  String missionXp(int xp) {
    return '+$xp XP';
  }

  @override
  String get seeAllLink => 'See all';

  @override
  String streakDays(int count) {
    return '$count days';
  }

  @override
  String get txReceipt => 'Receipt';

  @override
  String txPhotoCount(int count) {
    return '$count photo';
  }

  @override
  String get txLinkedNote => 'Journal note';

  @override
  String get txRepeat => 'Record again';

  @override
  String get txDelete => 'Delete transaction';

  @override
  String get budgetTab => 'Budget';

  @override
  String get historyTab => 'History';

  @override
  String balanceVsLastMonth(String amount, String month) {
    return '$amount vs end of $month';
  }

  @override
  String get bankAndEwallet => 'Bank & e-wallet';

  @override
  String get billsNearest => 'Upcoming bills';

  @override
  String get billsCalendar => 'Calendar';

  @override
  String get billsEmpty => 'No bills waiting.';

  @override
  String get billsAdd => '+ Bill';

  @override
  String get billsNew => 'New bill';

  @override
  String get billsTitle => 'Bills';

  @override
  String get billsUpcoming => 'Coming up';

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String billsPaidLeft(String paid, String left) {
    return 'Paid $paid · Left $left';
  }

  @override
  String billOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String billInDays(int days) {
    return 'In $days days';
  }

  @override
  String billEveryMonthDay(int day) {
    return 'every ${day}th';
  }

  @override
  String get billEveryYear => 'every year';

  @override
  String get billOnce => 'once';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get netWorth => 'Net worth';

  @override
  String get netCashAccounts => 'Cash & accounts';

  @override
  String get assetAdd => 'Add asset or debt';

  @override
  String get assetEdit => 'Edit asset';

  @override
  String get assetDeposit => 'Deposits & savings';

  @override
  String get assetFund => 'Mutual funds';

  @override
  String get assetGold => 'Gold';

  @override
  String get assetOther => 'Other asset';

  @override
  String get assetDebt => 'Debt';

  @override
  String get assetName => 'Name';

  @override
  String get assetNameHint => 'e.g. Gold 10 g, Phone loan';

  @override
  String get assetValue => 'Current value';

  @override
  String get debtLeft => 'Remaining debt';

  @override
  String get assetValueHint => 'Update any time; no transaction is created.';

  @override
  String assetDeleteConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String budgetMonthTitle(String month) {
    return '$month budget';
  }

  @override
  String get budgetNoneYet => 'No category budgets yet. Tap Set to add one.';

  @override
  String budgetOfTotal(String spent, String total) {
    return '$spent of $total';
  }

  @override
  String budgetOver(String amount) {
    return 'Over $amount';
  }

  @override
  String budgetLeftShort(String amount) {
    return '$amount left';
  }

  @override
  String get targetAdd => 'Add goal';

  @override
  String targetLabel(String title) {
    return 'Goal · $title';
  }

  @override
  String get targetReached => 'Goal reached!';

  @override
  String targetProgress(String saved, String target, String perWeek) {
    return '$saved of $target · $perWeek a week';
  }

  @override
  String get walletLook => 'Look';

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String historyMonthCount(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$month · $_temp0';
  }

  @override
  String get historySearchHint => 'Search notes, categories, wallets';

  @override
  String spendLessThan(int pct, String month) {
    return '$pct% less than $month';
  }

  @override
  String spendMoreThan(int pct, String month) {
    return '$pct% more than $month';
  }

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String levelXpLong(int level, int xp) {
    return 'Level $level · $xp XP';
  }

  @override
  String badgeStreak(int count) {
    return 'Streak $count';
  }

  @override
  String get badgeFrugalWeek => '7 frugal days';

  @override
  String get badgeJournals => '30 journals';

  @override
  String get badgeDebtFree => 'Debt free';

  @override
  String get badgeEarned => 'earned';

  @override
  String get badgeLocked => 'not yet earned';

  @override
  String busiestDayTitle(String day) {
    return '$day is your priciest day';
  }

  @override
  String busiestDayAvg(String amount, String ratio) {
    return 'Average $amount, $ratio× other days.';
  }

  @override
  String busiestDayMost(String category) {
    return 'Mostly on $category.';
  }

  @override
  String get recordedDaysTitle => 'Days recorded';

  @override
  String recordedDaysCount(int count, int total) {
    return '$count of $total days';
  }

  @override
  String get recordedDaysLegend =>
      'Dark green = money and journal on the same day';

  @override
  String get reportDetails => 'Details';

  @override
  String journalBooksCount(int books, int entries) {
    return '$books books · $entries entries';
  }

  @override
  String get journalDailyBook => 'Daily Journal';

  @override
  String get journalDailyLabel => 'Daily';

  @override
  String get journalNewBook => 'New book';

  @override
  String journalBookEntries(int count) {
    return '$count entries';
  }

  @override
  String get journalLatestToday => 'Latest · today';

  @override
  String get journalTabTimeline => 'Timeline';

  @override
  String get journalTabPhotos => 'Photos';

  @override
  String get journalTabVoice => 'Voice';

  @override
  String get journalNoPhotos => 'No photos in your entries yet.';

  @override
  String get journalNoVoice => 'No voice notes yet.';

  @override
  String get journalBookEmpty => 'No entries in this book yet.';

  @override
  String get journalBookName => 'Book name';

  @override
  String get journalBookNameHint => 'e.g. Good Things';

  @override
  String get journalBookColor => 'Cover colour';

  @override
  String get journalBookTaken => 'Name is empty or already used.';

  @override
  String get journalPickBook => 'Choose a book';

  @override
  String get journalAllEntries => 'All entries';

  @override
  String get journalPickDate => 'Pick a date';

  @override
  String noteWords(int count) {
    return '$count words';
  }

  @override
  String get noteLinkedTx => 'Linked transactions';

  @override
  String get noteShare => 'Share';

  @override
  String get noteCopy => 'Copy';

  @override
  String get noteCopied => 'Entry copied.';

  @override
  String get noteEditShort => 'Edit';

  @override
  String get keypadDetail => 'Details';

  @override
  String get amountTapHint => 'Tap the amount to calculate';

  @override
  String afterTransfer(
    String from,
    String fromBalance,
    String to,
    String toBalance,
  ) {
    return 'After transfer: $from $fromBalance, $to $toBalance. Admin fees are recorded separately.';
  }

  @override
  String get receiptPhotoTitle => 'Receipt / proof photo';

  @override
  String get receiptPhotoHint => 'Optional · from camera or gallery';

  @override
  String get scanReceiptTooltip => 'Scan receipt';

  @override
  String get subcategory => 'Subcategory';

  @override
  String get voiceDictateTitle => 'Dictate to text';

  @override
  String get voiceAudioSub => 'Record your voice for this entry.';

  @override
  String get voiceDictateSub => 'Your words turn into text.';

  @override
  String get voiceModeAudio => 'Record audio';

  @override
  String get voiceModeDictate => 'Dictate';

  @override
  String get voicePreparing => 'Preparing the recorder…';

  @override
  String get voiceTapPause => 'Recording… tap to pause';

  @override
  String get voiceTapResume => 'Paused · tap to resume';

  @override
  String get voiceTapFinish => 'Listening… tap to finish';

  @override
  String get voicePause => 'Pause';

  @override
  String get voiceResume => 'Resume recording';

  @override
  String get voiceFinish => 'Finish recording';

  @override
  String get voiceTranscriptLabel => 'Transcript';

  @override
  String get voiceTranscriptEmpty => 'Start speaking; your words appear here…';

  @override
  String get voiceContinue => 'Continue to journal';

  @override
  String get voiceMicError =>
      'Microphone permission is needed, or the recorder couldn\'t start.';

  @override
  String get accountLocalOnly => 'Data stays on this phone';

  @override
  String get themeTitle => 'Theme';

  @override
  String get dragToReorder => 'Drag to reorder';

  @override
  String get addCategory => 'Add category';

  @override
  String planPercentShort(int percent) {
    return '$percent%';
  }

  @override
  String get planMove => 'Move';

  @override
  String get searchPeriod => 'Choose period';

  @override
  String get budgetTotalTitle => 'Total budget';

  @override
  String budgetSpentPct(String amount, int pct) {
    return '$amount spent · $pct%';
  }

  @override
  String get chooseMonth => 'Choose month';

  @override
  String get perCategory => 'By category';

  @override
  String get billEditTitle => 'Edit bill';

  @override
  String get billDelete => 'Delete bill';

  @override
  String get billName => 'Bill name';

  @override
  String get billNameHint => 'e.g. Home internet';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get billDue => 'Due date';

  @override
  String get billRepeat => 'Repeat';

  @override
  String get billRepeatMonthly => 'Monthly';

  @override
  String get billRepeatOnce => 'Once';

  @override
  String get billRepeatYearly => 'Yearly';

  @override
  String get payFrom => 'Pay from';

  @override
  String get billSchedule => 'Schedule bill';

  @override
  String get billDeleteAsk => 'Delete bill?';

  @override
  String billDeleteBody(String title, String amount) {
    return '$title ($amount) will be removed from the list. This can\'t be undone.';
  }

  @override
  String get targetNew => 'New goal';

  @override
  String get targetEdit => 'Edit goal';

  @override
  String get targetDelete => 'Delete goal';

  @override
  String get targetName => 'Item or dream';

  @override
  String get targetNameHint => 'e.g. Emergency fund';

  @override
  String get targetWithin => 'Reach it within';

  @override
  String monthsShort(int count) {
    return '$count mo';
  }

  @override
  String get choose => 'Choose';

  @override
  String targetPerMonth(String amount) {
    return 'Set aside ≈ $amount a month';
  }

  @override
  String targetPerWeek(String amount) {
    return 'or about $amount a week';
  }

  @override
  String get saveIn => 'Save in';

  @override
  String get spendPerWeek => 'Spending per week';

  @override
  String get spendPerCategory => 'Spending by category';

  @override
  String insightMoodLowMore(String low, String good) {
    return 'On rough days you spend $low on average, more than on good days ($good).';
  }

  @override
  String insightMoodGoodMore(String good, String low) {
    return 'On good days you spend $good on average, more than on rough days ($low).';
  }
}
