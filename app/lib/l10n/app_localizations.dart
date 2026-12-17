import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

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
    Locale('id'),
  ];

  /// No description provided for @appName.
  ///
  /// In id, this message translates to:
  /// **'Nyawtat'**
  String get appName;

  /// No description provided for @splashTagline.
  ///
  /// In id, this message translates to:
  /// **'jurnal & catatan uang'**
  String get splashTagline;

  /// No description provided for @navToday.
  ///
  /// In id, this message translates to:
  /// **'Hari Ini'**
  String get navToday;

  /// No description provided for @navJournal.
  ///
  /// In id, this message translates to:
  /// **'Jurnal'**
  String get navJournal;

  /// No description provided for @navMoney.
  ///
  /// In id, this message translates to:
  /// **'Keuangan'**
  String get navMoney;

  /// No description provided for @navReport.
  ///
  /// In id, this message translates to:
  /// **'Laporan'**
  String get navReport;

  /// No description provided for @add.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get add;

  /// No description provided for @back.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get delete;

  /// No description provided for @today.
  ///
  /// In id, this message translates to:
  /// **'Hari ini'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In id, this message translates to:
  /// **'Kemarin'**
  String get yesterday;

  /// No description provided for @comingSoon.
  ///
  /// In id, this message translates to:
  /// **'Segera hadir di fase berikutnya.'**
  String get comingSoon;

  /// No description provided for @todaySpent.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran hari ini'**
  String get todaySpent;

  /// No description provided for @monthSpent.
  ///
  /// In id, this message translates to:
  /// **'Bulan ini {amount}'**
  String monthSpent(String amount);

  /// No description provided for @record.
  ///
  /// In id, this message translates to:
  /// **'Catat'**
  String get record;

  /// No description provided for @todayTimeline.
  ///
  /// In id, this message translates to:
  /// **'Timeline hari ini'**
  String get todayTimeline;

  /// No description provided for @write.
  ///
  /// In id, this message translates to:
  /// **'Tulis'**
  String get write;

  /// No description provided for @timelineEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan hari ini. Tulis jurnal atau catat transaksi pertamamu.'**
  String get timelineEmpty;

  /// No description provided for @totalBalance.
  ///
  /// In id, this message translates to:
  /// **'Total saldo'**
  String get totalBalance;

  /// No description provided for @income.
  ///
  /// In id, this message translates to:
  /// **'Pemasukan'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran'**
  String get expense;

  /// No description provided for @net.
  ///
  /// In id, this message translates to:
  /// **'Selisih'**
  String get net;

  /// No description provided for @wallets.
  ///
  /// In id, this message translates to:
  /// **'Dompet'**
  String get wallets;

  /// No description provided for @addWallet.
  ///
  /// In id, this message translates to:
  /// **'Tambah dompet'**
  String get addWallet;

  /// No description provided for @filterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get filterAll;

  /// No description provided for @noTransactions.
  ///
  /// In id, this message translates to:
  /// **'Belum ada transaksi.'**
  String get noTransactions;

  /// No description provided for @addTxTitle.
  ///
  /// In id, this message translates to:
  /// **'Catat transaksi'**
  String get addTxTitle;

  /// No description provided for @editTxTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah transaksi'**
  String get editTxTitle;

  /// No description provided for @amount.
  ///
  /// In id, this message translates to:
  /// **'Nominal'**
  String get amount;

  /// No description provided for @amountRequired.
  ///
  /// In id, this message translates to:
  /// **'Isi nominal dulu ya.'**
  String get amountRequired;

  /// No description provided for @amountNegative.
  ///
  /// In id, this message translates to:
  /// **'Hasil tidak boleh minus'**
  String get amountNegative;

  /// No description provided for @amountTooLarge.
  ///
  /// In id, this message translates to:
  /// **'Nominal terlalu besar'**
  String get amountTooLarge;

  /// No description provided for @amountTypeHint.
  ///
  /// In id, this message translates to:
  /// **'Ketik nominal'**
  String get amountTypeHint;

  /// No description provided for @amountFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Nominal {amount} rupiah, ketuk untuk mengubah'**
  String amountFieldLabel(String amount);

  /// No description provided for @keypadLabel.
  ///
  /// In id, this message translates to:
  /// **'Keypad nominal'**
  String get keypadLabel;

  /// No description provided for @keypadHint.
  ///
  /// In id, this message translates to:
  /// **'Bisa hitung: + − × ÷'**
  String get keypadHint;

  /// No description provided for @keypadDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get keypadDone;

  /// No description provided for @keyPlus.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get keyPlus;

  /// No description provided for @keyMinus.
  ///
  /// In id, this message translates to:
  /// **'Kurang'**
  String get keyMinus;

  /// No description provided for @keyTimes.
  ///
  /// In id, this message translates to:
  /// **'Kali'**
  String get keyTimes;

  /// No description provided for @keyDivide.
  ///
  /// In id, this message translates to:
  /// **'Bagi'**
  String get keyDivide;

  /// No description provided for @keyEquals.
  ///
  /// In id, this message translates to:
  /// **'Sama dengan'**
  String get keyEquals;

  /// No description provided for @keyDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus satu'**
  String get keyDelete;

  /// No description provided for @keyClear.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua'**
  String get keyClear;

  /// No description provided for @keyTripleZero.
  ///
  /// In id, this message translates to:
  /// **'Tiga nol'**
  String get keyTripleZero;

  /// No description provided for @category.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get category;

  /// No description provided for @wallet.
  ///
  /// In id, this message translates to:
  /// **'Dompet'**
  String get wallet;

  /// No description provided for @time.
  ///
  /// In id, this message translates to:
  /// **'Waktu'**
  String get time;

  /// No description provided for @note.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get note;

  /// No description provided for @noteHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: makan siang di kantin'**
  String get noteHint;

  /// No description provided for @saveTx.
  ///
  /// In id, this message translates to:
  /// **'Simpan transaksi'**
  String get saveTx;

  /// No description provided for @transferFrom.
  ///
  /// In id, this message translates to:
  /// **'Dari'**
  String get transferFrom;

  /// No description provided for @transferTo.
  ///
  /// In id, this message translates to:
  /// **'Ke'**
  String get transferTo;

  /// No description provided for @walletBalance.
  ///
  /// In id, this message translates to:
  /// **'Saldo {amount}'**
  String walletBalance(String amount);

  /// No description provided for @swapWallets.
  ///
  /// In id, this message translates to:
  /// **'Tukar dompet asal dan tujuan'**
  String get swapWallets;

  /// No description provided for @transferOverdraw.
  ///
  /// In id, this message translates to:
  /// **'Saldo {wallet} kurang dari nominal. Tetap bisa disimpan.'**
  String transferOverdraw(String wallet);

  /// No description provided for @transferNeedsTwoWallets.
  ///
  /// In id, this message translates to:
  /// **'Transfer butuh minimal 2 dompet.'**
  String get transferNeedsTwoWallets;

  /// No description provided for @saveTransfer.
  ///
  /// In id, this message translates to:
  /// **'Simpan transfer'**
  String get saveTransfer;

  /// No description provided for @transferNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: tarik tunai di ATM'**
  String get transferNoteHint;

  /// No description provided for @toastTransferSaved.
  ///
  /// In id, this message translates to:
  /// **'Transfer tersimpan'**
  String get toastTransferSaved;

  /// No description provided for @deleteTxConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus transaksi ini?'**
  String get deleteTxConfirm;

  /// No description provided for @quickAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah cepat'**
  String get quickAdd;

  /// No description provided for @quickAddTx.
  ///
  /// In id, this message translates to:
  /// **'Catat transaksi'**
  String get quickAddTx;

  /// No description provided for @quickAddTxSub.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran, pemasukan, atau transfer'**
  String get quickAddTxSub;

  /// No description provided for @quickAddJournal.
  ///
  /// In id, this message translates to:
  /// **'Tulis jurnal'**
  String get quickAddJournal;

  /// No description provided for @quickAddJournalSub.
  ///
  /// In id, this message translates to:
  /// **'Cerita baru, jam dan mood opsional'**
  String get quickAddJournalSub;

  /// No description provided for @reportByCategory.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran per kategori'**
  String get reportByCategory;

  /// No description provided for @reportEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pengeluaran bulan ini.'**
  String get reportEmpty;

  /// No description provided for @settings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In id, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get themeDark;

  /// No description provided for @themeSystemHint.
  ///
  /// In id, this message translates to:
  /// **'Mengikuti mode gelap di pengaturan HP. Widget layar utama ikut juga.'**
  String get themeSystemHint;

  /// No description provided for @themeLightHint.
  ///
  /// In id, this message translates to:
  /// **'Selalu terang, apa pun pengaturan HP. Widget layar utama ikut juga.'**
  String get themeLightHint;

  /// No description provided for @themeDarkHint.
  ///
  /// In id, this message translates to:
  /// **'Selalu gelap, apa pun pengaturan HP. Widget layar utama ikut juga.'**
  String get themeDarkHint;

  /// No description provided for @accentTitle.
  ///
  /// In id, this message translates to:
  /// **'Warna aksen'**
  String get accentTitle;

  /// No description provided for @accentHint.
  ///
  /// In id, this message translates to:
  /// **'Dipakai untuk tombol, ikon aktif, dan kartu Total saldo. Berlaku di mode terang dan gelap.'**
  String get accentHint;

  /// No description provided for @accentSage.
  ///
  /// In id, this message translates to:
  /// **'Hijau sage'**
  String get accentSage;

  /// No description provided for @accentOcean.
  ///
  /// In id, this message translates to:
  /// **'Biru laut'**
  String get accentOcean;

  /// No description provided for @accentViolet.
  ///
  /// In id, this message translates to:
  /// **'Ungu'**
  String get accentViolet;

  /// No description provided for @accentRose.
  ///
  /// In id, this message translates to:
  /// **'Mawar'**
  String get accentRose;

  /// No description provided for @accentPink.
  ///
  /// In id, this message translates to:
  /// **'Pink'**
  String get accentPink;

  /// No description provided for @accentAmber.
  ///
  /// In id, this message translates to:
  /// **'Amber'**
  String get accentAmber;

  /// No description provided for @accentTeal.
  ///
  /// In id, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// No description provided for @accentCustom.
  ///
  /// In id, this message translates to:
  /// **'Kustom'**
  String get accentCustom;

  /// No description provided for @accentCustomA11y.
  ///
  /// In id, this message translates to:
  /// **'Warna kustom, pilih sendiri'**
  String get accentCustomA11y;

  /// No description provided for @accentCustomHint.
  ///
  /// In id, this message translates to:
  /// **'Kustom {hex} · ketuk Kustom lagi untuk mengubah. Warna pemasukan dan pengeluaran tetap.'**
  String accentCustomHint(String hex);

  /// No description provided for @accentCustomTitle.
  ///
  /// In id, this message translates to:
  /// **'Warna kustom'**
  String get accentCustomTitle;

  /// No description provided for @accentCustomSub.
  ///
  /// In id, this message translates to:
  /// **'Geser untuk memilih, atau ketik kode hex.'**
  String get accentCustomSub;

  /// No description provided for @accentHue.
  ///
  /// In id, this message translates to:
  /// **'Warna'**
  String get accentHue;

  /// No description provided for @accentSaturation.
  ///
  /// In id, this message translates to:
  /// **'Kepekatan'**
  String get accentSaturation;

  /// No description provided for @accentLightness.
  ///
  /// In id, this message translates to:
  /// **'Kecerahan'**
  String get accentLightness;

  /// No description provided for @accentHexLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode hex'**
  String get accentHexLabel;

  /// No description provided for @accentHexError.
  ///
  /// In id, this message translates to:
  /// **'Format: #RRGGBB, mis. #1F5F4E'**
  String get accentHexError;

  /// No description provided for @accentRecent.
  ///
  /// In id, this message translates to:
  /// **'Terakhir dipakai'**
  String get accentRecent;

  /// No description provided for @accentPreviewChip.
  ///
  /// In id, this message translates to:
  /// **'Terpilih'**
  String get accentPreviewChip;

  /// No description provided for @accentNoteGrey.
  ///
  /// In id, this message translates to:
  /// **'Warna ini hampir abu-abu, jadi aksen kurang menonjol dibanding warna lain.'**
  String get accentNoteGrey;

  /// No description provided for @accentNoteLight.
  ///
  /// In id, this message translates to:
  /// **'Warna cukup terang. Di mode terang tombol dibuat sedikit lebih gelap supaya teksnya tetap terbaca.'**
  String get accentNoteLight;

  /// No description provided for @accentNoteDark.
  ///
  /// In id, this message translates to:
  /// **'Warna sangat gelap. Di mode terang tombol dibuat sedikit lebih terang supaya tetap terlihat berwarna.'**
  String get accentNoteDark;

  /// No description provided for @accentApply.
  ///
  /// In id, this message translates to:
  /// **'Pakai warna'**
  String get accentApply;

  /// No description provided for @currency.
  ///
  /// In id, this message translates to:
  /// **'Mata uang'**
  String get currency;

  /// No description provided for @currencyValue.
  ///
  /// In id, this message translates to:
  /// **'Rupiah (IDR)'**
  String get currencyValue;

  /// No description provided for @versionLabel.
  ///
  /// In id, this message translates to:
  /// **'Nyawtat · versi {version}'**
  String versionLabel(String version);

  /// No description provided for @walletName.
  ///
  /// In id, this message translates to:
  /// **'Nama dompet'**
  String get walletName;

  /// No description provided for @walletNameHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: BCA, GoPay'**
  String get walletNameHint;

  /// No description provided for @walletType.
  ///
  /// In id, this message translates to:
  /// **'Jenis'**
  String get walletType;

  /// No description provided for @walletTypeCash.
  ///
  /// In id, this message translates to:
  /// **'Tunai'**
  String get walletTypeCash;

  /// No description provided for @walletTypeBank.
  ///
  /// In id, this message translates to:
  /// **'Bank'**
  String get walletTypeBank;

  /// No description provided for @walletTypeEwallet.
  ///
  /// In id, this message translates to:
  /// **'E-wallet'**
  String get walletTypeEwallet;

  /// No description provided for @walletTypeOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get walletTypeOther;

  /// No description provided for @openingBalance.
  ///
  /// In id, this message translates to:
  /// **'Saldo awal'**
  String get openingBalance;

  /// No description provided for @walletNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Isi nama dompet dulu ya.'**
  String get walletNameRequired;

  /// No description provided for @editWallet.
  ///
  /// In id, this message translates to:
  /// **'Ubah dompet'**
  String get editWallet;

  /// No description provided for @deleteWallet.
  ///
  /// In id, this message translates to:
  /// **'Hapus dompet'**
  String get deleteWallet;

  /// No description provided for @deleteWalletConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus dompet {name}?'**
  String deleteWalletConfirm(String name);

  /// No description provided for @deleteWalletTxWarning.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi di dompet ini juga ikut terhapus.'**
  String deleteWalletTxWarning(int count);

  /// No description provided for @lastWalletCantDelete.
  ///
  /// In id, this message translates to:
  /// **'Dompet terakhir tidak bisa dihapus.'**
  String get lastWalletCantDelete;

  /// No description provided for @catFood.
  ///
  /// In id, this message translates to:
  /// **'Makan'**
  String get catFood;

  /// No description provided for @catTransport.
  ///
  /// In id, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catShopping.
  ///
  /// In id, this message translates to:
  /// **'Belanja'**
  String get catShopping;

  /// No description provided for @catBills.
  ///
  /// In id, this message translates to:
  /// **'Tagihan'**
  String get catBills;

  /// No description provided for @catEntertainment.
  ///
  /// In id, this message translates to:
  /// **'Hiburan'**
  String get catEntertainment;

  /// No description provided for @catOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get catOther;

  /// No description provided for @catSalary.
  ///
  /// In id, this message translates to:
  /// **'Gaji'**
  String get catSalary;

  /// No description provided for @catBonus.
  ///
  /// In id, this message translates to:
  /// **'Bonus'**
  String get catBonus;

  /// No description provided for @catOtherIncome.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get catOtherIncome;

  /// No description provided for @moodAwful.
  ///
  /// In id, this message translates to:
  /// **'Buruk'**
  String get moodAwful;

  /// No description provided for @moodBad.
  ///
  /// In id, this message translates to:
  /// **'Kurang'**
  String get moodBad;

  /// No description provided for @moodOkay.
  ///
  /// In id, this message translates to:
  /// **'Biasa'**
  String get moodOkay;

  /// No description provided for @moodGood.
  ///
  /// In id, this message translates to:
  /// **'Baik'**
  String get moodGood;

  /// No description provided for @moodGreat.
  ///
  /// In id, this message translates to:
  /// **'Senang'**
  String get moodGreat;

  /// No description provided for @journalEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada entri jurnal. Mulai tulis cerita pertamamu.'**
  String get journalEmpty;

  /// No description provided for @showAllEntries.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan semua'**
  String get showAllEntries;

  /// No description provided for @journalDayEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada entri'**
  String get journalDayEmptyTitle;

  /// No description provided for @journalDayEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada catatan di tanggal ini.'**
  String get journalDayEmptyBody;

  /// No description provided for @writeForThisDay.
  ///
  /// In id, this message translates to:
  /// **'Tulis di tanggal ini'**
  String get writeForThisDay;

  /// No description provided for @prevWeek.
  ///
  /// In id, this message translates to:
  /// **'Minggu sebelumnya'**
  String get prevWeek;

  /// No description provided for @nextWeek.
  ///
  /// In id, this message translates to:
  /// **'Minggu berikutnya'**
  String get nextWeek;

  /// No description provided for @dayMoodSummary.
  ///
  /// In id, this message translates to:
  /// **'Mood {mood}'**
  String dayMoodSummary(String mood);

  /// No description provided for @noSpending.
  ///
  /// In id, this message translates to:
  /// **'tanpa pengeluaran'**
  String get noSpending;

  /// No description provided for @untitled.
  ///
  /// In id, this message translates to:
  /// **'Tanpa judul'**
  String get untitled;

  /// No description provided for @newEntryTitle.
  ///
  /// In id, this message translates to:
  /// **'Tulis Entri'**
  String get newEntryTitle;

  /// No description provided for @editEntryTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit Entri'**
  String get editEntryTitle;

  /// No description provided for @entryTime.
  ///
  /// In id, this message translates to:
  /// **'Jam kejadian'**
  String get entryTime;

  /// No description provided for @optional.
  ///
  /// In id, this message translates to:
  /// **'(opsional)'**
  String get optional;

  /// No description provided for @now.
  ///
  /// In id, this message translates to:
  /// **'Sekarang'**
  String get now;

  /// No description provided for @clearTime.
  ///
  /// In id, this message translates to:
  /// **'Hapus jam'**
  String get clearTime;

  /// No description provided for @pickTime.
  ///
  /// In id, this message translates to:
  /// **'Pilih jam'**
  String get pickTime;

  /// No description provided for @mood.
  ///
  /// In id, this message translates to:
  /// **'Mood'**
  String get mood;

  /// No description provided for @entryTitle.
  ///
  /// In id, this message translates to:
  /// **'Judul'**
  String get entryTitle;

  /// No description provided for @entryTitleHint.
  ///
  /// In id, this message translates to:
  /// **'Satu kalimat tentang kejadian ini'**
  String get entryTitleHint;

  /// No description provided for @story.
  ///
  /// In id, this message translates to:
  /// **'Cerita'**
  String get story;

  /// No description provided for @storyHint.
  ///
  /// In id, this message translates to:
  /// **'Apa yang terjadi? Apa yang kamu rasakan?'**
  String get storyHint;

  /// No description provided for @tags.
  ///
  /// In id, this message translates to:
  /// **'Tag'**
  String get tags;

  /// No description provided for @tagsHint.
  ///
  /// In id, this message translates to:
  /// **'Pisahkan dengan koma, mis. teman, kerja'**
  String get tagsHint;

  /// No description provided for @dayTransactions.
  ///
  /// In id, this message translates to:
  /// **'Transaksi di hari ini'**
  String get dayTransactions;

  /// No description provided for @linkedByDate.
  ///
  /// In id, this message translates to:
  /// **'Otomatis terhubung lewat tanggal.'**
  String get linkedByDate;

  /// No description provided for @entryEmptyError.
  ///
  /// In id, this message translates to:
  /// **'Tulis judul atau cerita dulu ya.'**
  String get entryEmptyError;

  /// No description provided for @deleteEntryConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus entri ini?'**
  String get deleteEntryConfirm;

  /// No description provided for @moodSpending.
  ///
  /// In id, this message translates to:
  /// **'Mood & pengeluaran'**
  String get moodSpending;

  /// No description provided for @avgGoodMood.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata saat mood baik'**
  String get avgGoodMood;

  /// No description provided for @avgLowMood.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata saat mood kurang'**
  String get avgLowMood;

  /// No description provided for @noData.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data'**
  String get noData;

  /// No description provided for @insightNeedMore.
  ///
  /// In id, this message translates to:
  /// **'Tulis jurnal dengan mood beberapa hari lagi untuk melihat polanya.'**
  String get insightNeedMore;

  /// No description provided for @insightSpendWhenLow.
  ///
  /// In id, this message translates to:
  /// **'Kamu cenderung belanja lebih banyak saat harimu kurang baik. Coba tunda belanja impulsif di hari-hari berat.'**
  String get insightSpendWhenLow;

  /// No description provided for @insightSpendWhenGood.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaranmu lebih besar di hari yang menyenangkan.'**
  String get insightSpendWhenGood;

  /// No description provided for @budget.
  ///
  /// In id, this message translates to:
  /// **'Budget'**
  String get budget;

  /// No description provided for @budgetPerCategory.
  ///
  /// In id, this message translates to:
  /// **'Budget per kategori'**
  String get budgetPerCategory;

  /// No description provided for @manage.
  ///
  /// In id, this message translates to:
  /// **'Atur'**
  String get manage;

  /// No description provided for @budgetUsage.
  ///
  /// In id, this message translates to:
  /// **'Budget {month} terpakai {pct}% · sisa {left}'**
  String budgetUsage(String month, int pct, String left);

  /// No description provided for @budgetUsedPct.
  ///
  /// In id, this message translates to:
  /// **'{pct}% terpakai'**
  String budgetUsedPct(int pct);

  /// No description provided for @widgetBalance.
  ///
  /// In id, this message translates to:
  /// **'Saldo'**
  String get widgetBalance;

  /// No description provided for @widgetTodayOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar hari ini'**
  String get widgetTodayOut;

  /// No description provided for @widgetTodaySuffix.
  ///
  /// In id, this message translates to:
  /// **'keluar hari ini'**
  String get widgetTodaySuffix;

  /// No description provided for @widgetJournalTitle.
  ///
  /// In id, this message translates to:
  /// **'Jurnal hari ini'**
  String get widgetJournalTitle;

  /// No description provided for @widgetJournalSummary.
  ///
  /// In id, this message translates to:
  /// **'{count} entri · terakhir {time}'**
  String widgetJournalSummary(int count, String time);

  /// No description provided for @widgetJournalEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Gimana harimu?'**
  String get widgetJournalEmptyTitle;

  /// No description provided for @widgetJournalEmptySub.
  ///
  /// In id, this message translates to:
  /// **'Belum ada cerita hari ini'**
  String get widgetJournalEmptySub;

  /// No description provided for @widgetBudgetOver.
  ///
  /// In id, this message translates to:
  /// **'Budget {month} lewat {amount}'**
  String widgetBudgetOver(String month, String amount);

  /// No description provided for @overBudget.
  ///
  /// In id, this message translates to:
  /// **'Lewat budget {amount}'**
  String overBudget(String amount);

  /// No description provided for @noBudget.
  ///
  /// In id, this message translates to:
  /// **'Tanpa budget'**
  String get noBudget;

  /// No description provided for @budgetLimit.
  ///
  /// In id, this message translates to:
  /// **'Batas per bulan'**
  String get budgetLimit;

  /// No description provided for @budgetHint.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan untuk tanpa budget'**
  String get budgetHint;

  /// No description provided for @budgetAppliesFrom.
  ///
  /// In id, this message translates to:
  /// **'Berlaku mulai {month} dan bulan-bulan berikutnya.'**
  String budgetAppliesFrom(String month);

  /// No description provided for @budgetSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Atur batas pengeluaran bulanan per kategori'**
  String get budgetSubtitle;

  /// No description provided for @budgetTotal.
  ///
  /// In id, this message translates to:
  /// **'Total budget'**
  String get budgetTotal;

  /// No description provided for @data.
  ///
  /// In id, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @account.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get account;

  /// No description provided for @signInPrompt.
  ///
  /// In id, this message translates to:
  /// **'Masuk supaya data tersimpan di server dan bisa dipakai di beberapa perangkat.'**
  String get signInPrompt;

  /// No description provided for @signIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get signIn;

  /// No description provided for @register.
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get register;

  /// No description provided for @signOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In id, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In id, this message translates to:
  /// **'Minimal 8 karakter'**
  String get passwordHint;

  /// No description provided for @errConfirmEmail.
  ///
  /// In id, this message translates to:
  /// **'Cek email kamu dan klik link konfirmasi, lalu masuk.'**
  String get errConfirmEmail;

  /// No description provided for @backendNotConfigured.
  ///
  /// In id, this message translates to:
  /// **'Sinkronisasi belum diatur di build ini.'**
  String get backendNotConfigured;

  /// No description provided for @exportBackup.
  ///
  /// In id, this message translates to:
  /// **'Ekspor backup'**
  String get exportBackup;

  /// No description provided for @exportBackupSub.
  ///
  /// In id, this message translates to:
  /// **'Semua data dalam satu file JSON'**
  String get exportBackupSub;

  /// No description provided for @exportExcel.
  ///
  /// In id, this message translates to:
  /// **'Ekspor ke Excel'**
  String get exportExcel;

  /// No description provided for @exportExcelSub.
  ///
  /// In id, this message translates to:
  /// **'Transaksi, jurnal, dompet, dan budget dalam satu file .xlsx'**
  String get exportExcelSub;

  /// No description provided for @sheetTransactions.
  ///
  /// In id, this message translates to:
  /// **'Transaksi'**
  String get sheetTransactions;

  /// No description provided for @currentBalance.
  ///
  /// In id, this message translates to:
  /// **'Saldo sekarang'**
  String get currentBalance;

  /// No description provided for @spent.
  ///
  /// In id, this message translates to:
  /// **'Terpakai'**
  String get spent;

  /// No description provided for @remaining.
  ///
  /// In id, this message translates to:
  /// **'Sisa'**
  String get remaining;

  /// No description provided for @importBackup.
  ///
  /// In id, this message translates to:
  /// **'Impor backup'**
  String get importBackup;

  /// No description provided for @importBackupSub.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan data dari file backup'**
  String get importBackupSub;

  /// No description provided for @importConfirm.
  ///
  /// In id, this message translates to:
  /// **'Impor {file}?'**
  String importConfirm(String file);

  /// No description provided for @importConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Isi file digabung dengan data yang ada. Tidak ada yang dihapus; kalau ada data yang sama, versi yang lebih baru yang dipakai.'**
  String get importConfirmBody;

  /// No description provided for @importAction.
  ///
  /// In id, this message translates to:
  /// **'Impor'**
  String get importAction;

  /// No description provided for @importDone.
  ///
  /// In id, this message translates to:
  /// **'{imported} data diimpor, {skipped} sudah ada'**
  String importDone(int imported, int skipped);

  /// No description provided for @importInvalid.
  ///
  /// In id, this message translates to:
  /// **'File ini bukan backup Nyawtat yang valid.'**
  String get importInvalid;

  /// No description provided for @exportFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengekspor data.'**
  String get exportFailed;

  /// No description provided for @security.
  ///
  /// In id, this message translates to:
  /// **'Keamanan'**
  String get security;

  /// No description provided for @lockWithPin.
  ///
  /// In id, this message translates to:
  /// **'Kunci dengan PIN'**
  String get lockWithPin;

  /// No description provided for @lockWithPinSub.
  ///
  /// In id, this message translates to:
  /// **'Minta PIN saat app dibuka'**
  String get lockWithPinSub;

  /// No description provided for @unlockWithBiometric.
  ///
  /// In id, this message translates to:
  /// **'Buka dengan biometrik'**
  String get unlockWithBiometric;

  /// No description provided for @unlockWithBiometricSub.
  ///
  /// In id, this message translates to:
  /// **'Sidik jari atau wajah'**
  String get unlockWithBiometricSub;

  /// No description provided for @biometricUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Tidak tersedia di perangkat ini'**
  String get biometricUnavailable;

  /// No description provided for @lockNow.
  ///
  /// In id, this message translates to:
  /// **'Kunci aplikasi sekarang'**
  String get lockNow;

  /// No description provided for @hideAmounts.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan nominal'**
  String get hideAmounts;

  /// No description provided for @showAmounts.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan nominal'**
  String get showAmounts;

  /// No description provided for @hideAmountsSub.
  ///
  /// In id, this message translates to:
  /// **'Samarkan saldo dan nominal uang di seluruh aplikasi'**
  String get hideAmountsSub;

  /// No description provided for @enterPin.
  ///
  /// In id, this message translates to:
  /// **'Masukkan PIN untuk membuka'**
  String get enterPin;

  /// No description provided for @wrongPin.
  ///
  /// In id, this message translates to:
  /// **'PIN salah'**
  String get wrongPin;

  /// No description provided for @tooManyAttempts.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak percobaan. Coba lagi dalam {seconds} detik.'**
  String tooManyAttempts(int seconds);

  /// No description provided for @useBiometric.
  ///
  /// In id, this message translates to:
  /// **'Pakai biometrik'**
  String get useBiometric;

  /// No description provided for @biometricReason.
  ///
  /// In id, this message translates to:
  /// **'Buka Nyawtat'**
  String get biometricReason;

  /// No description provided for @forgotPin.
  ///
  /// In id, this message translates to:
  /// **'Lupa PIN?'**
  String get forgotPin;

  /// No description provided for @forgotPinTitle.
  ///
  /// In id, this message translates to:
  /// **'Reset PIN?'**
  String get forgotPinTitle;

  /// No description provided for @forgotPinBody.
  ///
  /// In id, this message translates to:
  /// **'Kamu akan keluar dari akun dan data di HP ini dihapus. Data yang sudah tersinkron tetap aman di server dan kembali saat kamu masuk lagi.'**
  String get forgotPinBody;

  /// No description provided for @forgotPinBodyLocal.
  ///
  /// In id, this message translates to:
  /// **'Semua data di HP ini akan dihapus permanen karena kamu belum masuk ke akun (belum ada salinan di server).'**
  String get forgotPinBodyLocal;

  /// No description provided for @resetPin.
  ///
  /// In id, this message translates to:
  /// **'Reset'**
  String get resetPin;

  /// No description provided for @createPin.
  ///
  /// In id, this message translates to:
  /// **'Buat PIN'**
  String get createPin;

  /// No description provided for @createPinHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih 4 angka yang mudah kamu ingat'**
  String get createPinHint;

  /// No description provided for @confirmPin.
  ///
  /// In id, this message translates to:
  /// **'Ulangi PIN'**
  String get confirmPin;

  /// No description provided for @confirmPinHint.
  ///
  /// In id, this message translates to:
  /// **'Ketik PIN yang sama sekali lagi'**
  String get confirmPinHint;

  /// No description provided for @pinMismatch.
  ///
  /// In id, this message translates to:
  /// **'PIN tidak sama. Ulangi dari awal.'**
  String get pinMismatch;

  /// No description provided for @currentPin.
  ///
  /// In id, this message translates to:
  /// **'PIN saat ini'**
  String get currentPin;

  /// No description provided for @currentPinHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan PIN untuk melanjutkan'**
  String get currentPinHint;

  /// No description provided for @deleteDigit.
  ///
  /// In id, this message translates to:
  /// **'Hapus digit'**
  String get deleteDigit;

  /// No description provided for @transfer.
  ///
  /// In id, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @csvDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get csvDate;

  /// No description provided for @csvTime.
  ///
  /// In id, this message translates to:
  /// **'Jam'**
  String get csvTime;

  /// No description provided for @csvType.
  ///
  /// In id, this message translates to:
  /// **'Jenis'**
  String get csvType;

  /// No description provided for @csvToWallet.
  ///
  /// In id, this message translates to:
  /// **'Dompet tujuan'**
  String get csvToWallet;

  /// No description provided for @haveAccount.
  ///
  /// In id, this message translates to:
  /// **'Sudah punya akun? Masuk'**
  String get haveAccount;

  /// No description provided for @noAccount.
  ///
  /// In id, this message translates to:
  /// **'Belum punya akun? Daftar'**
  String get noAccount;

  /// No description provided for @syncNow.
  ///
  /// In id, this message translates to:
  /// **'Sinkronkan'**
  String get syncNow;

  /// No description provided for @syncing.
  ///
  /// In id, this message translates to:
  /// **'Menyinkronkan…'**
  String get syncing;

  /// No description provided for @lastSynced.
  ///
  /// In id, this message translates to:
  /// **'Terakhir sinkron: {time}'**
  String lastSynced(String time);

  /// No description provided for @neverSynced.
  ///
  /// In id, this message translates to:
  /// **'Belum pernah sinkron'**
  String get neverSynced;

  /// No description provided for @signOutBody.
  ///
  /// In id, this message translates to:
  /// **'Data di perangkat ini akan dihapus. Data yang sudah tersinkron tetap aman di server dan kembali saat kamu masuk lagi.'**
  String get signOutBody;

  /// No description provided for @signOutUnsynced.
  ///
  /// In id, this message translates to:
  /// **'Ada perubahan yang belum tersinkron dan akan hilang kalau kamu keluar sekarang.'**
  String get signOutUnsynced;

  /// No description provided for @errNetwork.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa terhubung ke server. Cek alamat server dan koneksi.'**
  String get errNetwork;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In id, this message translates to:
  /// **'Email atau password salah.'**
  String get errInvalidCredentials;

  /// No description provided for @errEmailTaken.
  ///
  /// In id, this message translates to:
  /// **'Email ini sudah terdaftar. Coba masuk.'**
  String get errEmailTaken;

  /// No description provided for @errInvalidEmail.
  ///
  /// In id, this message translates to:
  /// **'Format email tidak valid.'**
  String get errInvalidEmail;

  /// No description provided for @errPasswordTooShort.
  ///
  /// In id, this message translates to:
  /// **'Password minimal 8 karakter.'**
  String get errPasswordTooShort;

  /// No description provided for @errSessionExpired.
  ///
  /// In id, this message translates to:
  /// **'Sesi berakhir. Silakan masuk lagi.'**
  String get errSessionExpired;

  /// No description provided for @errServer.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan di server. Coba lagi nanti.'**
  String get errServer;

  /// No description provided for @mascotTodayEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Hai! Hari ini masih kosong'**
  String get mascotTodayEmptyTitle;

  /// No description provided for @mascotJournalEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan'**
  String get mascotJournalEmptyTitle;

  /// No description provided for @mascotJournalEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Tulis sedikit tentang harimu: mood, cerita, atau pengeluaran.'**
  String get mascotJournalEmptyBody;

  /// No description provided for @mascotWriteEntry.
  ///
  /// In id, this message translates to:
  /// **'Tulis catatan'**
  String get mascotWriteEntry;

  /// No description provided for @mascotTxEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada transaksi'**
  String get mascotTxEmptyTitle;

  /// No description provided for @mascotTxEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Catat pemasukan atau pengeluaran pertamamu.'**
  String get mascotTxEmptyBody;

  /// No description provided for @mascotRecordTx.
  ///
  /// In id, this message translates to:
  /// **'Catat transaksi'**
  String get mascotRecordTx;

  /// No description provided for @mascotFilterEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ketemu'**
  String get mascotFilterEmptyTitle;

  /// No description provided for @mascotFilterEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Belum ada transaksi untuk filter ini.'**
  String get mascotFilterEmptyBody;

  /// No description provided for @mascotReportEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data bulan ini'**
  String get mascotReportEmptyTitle;

  /// No description provided for @mascotReportEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Laporan muncul setelah kamu mencatat pengeluaran.'**
  String get mascotReportEmptyBody;

  /// No description provided for @mascotNoBudgetTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada budget'**
  String get mascotNoBudgetTitle;

  /// No description provided for @mascotNoBudgetBody.
  ///
  /// In id, this message translates to:
  /// **'Atur budget supaya pengeluaranmu terpantau.'**
  String get mascotNoBudgetBody;

  /// No description provided for @mascotBudgetOkTitle.
  ///
  /// In id, this message translates to:
  /// **'Semua budget masih aman'**
  String get mascotBudgetOkTitle;

  /// No description provided for @mascotBudgetOkBody.
  ///
  /// In id, this message translates to:
  /// **'Pertahankan sampai akhir bulan!'**
  String get mascotBudgetOkBody;

  /// No description provided for @mascotBudgetOverTitle.
  ///
  /// In id, this message translates to:
  /// **'{count} kategori lewat budget'**
  String mascotBudgetOverTitle(int count);

  /// No description provided for @mascotBudgetOverBody.
  ///
  /// In id, this message translates to:
  /// **'{names}. Coba rem sedikit, ya.'**
  String mascotBudgetOverBody(String names);

  /// No description provided for @toastEntrySaved.
  ///
  /// In id, this message translates to:
  /// **'Catatan tersimpan'**
  String get toastEntrySaved;

  /// No description provided for @toastEntryUpdated.
  ///
  /// In id, this message translates to:
  /// **'Catatan diperbarui'**
  String get toastEntryUpdated;

  /// No description provided for @toastTxSaved.
  ///
  /// In id, this message translates to:
  /// **'Transaksi tersimpan'**
  String get toastTxSaved;

  /// No description provided for @toastBudgetOver.
  ///
  /// In id, this message translates to:
  /// **'Budget {category} terlewati'**
  String toastBudgetOver(String category);

  /// No description provided for @toastSynced.
  ///
  /// In id, this message translates to:
  /// **'Sinkron selesai'**
  String get toastSynced;

  /// No description provided for @importMm.
  ///
  /// In id, this message translates to:
  /// **'Impor dari Money Manager'**
  String get importMm;

  /// No description provided for @importMmSub.
  ///
  /// In id, this message translates to:
  /// **'File cadangan .mmbak atau ekspor .xlsx dari Money Manager (Realbyte)'**
  String get importMmSub;

  /// No description provided for @importMmReading.
  ///
  /// In id, this message translates to:
  /// **'Membaca file…'**
  String get importMmReading;

  /// No description provided for @importMmNew.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi baru'**
  String importMmNew(int count);

  /// No description provided for @importMmBreakdown.
  ///
  /// In id, this message translates to:
  /// **'{expense} pengeluaran · {income} pemasukan · {transfer} transfer'**
  String importMmBreakdown(int expense, int income, int transfer);

  /// No description provided for @importMmPeriod.
  ///
  /// In id, this message translates to:
  /// **'Periode: {from} – {to}'**
  String importMmPeriod(String from, String to);

  /// No description provided for @importMmAlready.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi sudah pernah diimpor, dilewati.'**
  String importMmAlready(int count);

  /// No description provided for @importMmSkipped.
  ///
  /// In id, this message translates to:
  /// **'{count} transfer ke dompet yang sama dilewati.'**
  String importMmSkipped(int count);

  /// No description provided for @importMmAdjust.
  ///
  /// In id, this message translates to:
  /// **'{count} baris \"Edit saldo\" dimasukkan ke saldo awal dompet.'**
  String importMmAdjust(int count);

  /// No description provided for @importMmWallets.
  ///
  /// In id, this message translates to:
  /// **'Dompet'**
  String get importMmWallets;

  /// No description provided for @importMmNewWallet.
  ///
  /// In id, this message translates to:
  /// **'dompet baru'**
  String get importMmNewWallet;

  /// No description provided for @importMmNewCategories.
  ///
  /// In id, this message translates to:
  /// **'Kategori baru ({count})'**
  String importMmNewCategories(int count);

  /// No description provided for @importMmOverlap.
  ///
  /// In id, this message translates to:
  /// **'Transaksi yang kamu catat sendiri di Nyawtat tidak dicocokkan. Setelah impor, cek tanggal yang tumpang tindih supaya tidak dobel.'**
  String get importMmOverlap;

  /// No description provided for @importMmNothing.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada data baru di file ini.'**
  String get importMmNothing;

  /// No description provided for @importMmDone.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi diimpor'**
  String importMmDone(int count);

  /// No description provided for @importMmInvalid.
  ///
  /// In id, this message translates to:
  /// **'File tidak dikenali sebagai data Money Manager.'**
  String get importMmInvalid;

  /// No description provided for @archiveWallet.
  ///
  /// In id, this message translates to:
  /// **'Arsipkan dompet'**
  String get archiveWallet;

  /// No description provided for @unarchiveWallet.
  ///
  /// In id, this message translates to:
  /// **'Keluarkan dari arsip'**
  String get unarchiveWallet;

  /// No description provided for @archiveWalletHint.
  ///
  /// In id, this message translates to:
  /// **'Dompet arsip tidak tampil di daftar dan total saldo, tapi transaksinya tetap ada di riwayat dan laporan.'**
  String get archiveWalletHint;

  /// No description provided for @archivedWalletsCard.
  ///
  /// In id, this message translates to:
  /// **'Arsip ({count})'**
  String archivedWalletsCard(int count);

  /// No description provided for @archivedWalletsTitle.
  ///
  /// In id, this message translates to:
  /// **'Dompet diarsipkan'**
  String get archivedWalletsTitle;

  /// No description provided for @walletArchivedBadge.
  ///
  /// In id, this message translates to:
  /// **'Diarsipkan'**
  String get walletArchivedBadge;

  /// No description provided for @toastWalletArchived.
  ///
  /// In id, this message translates to:
  /// **'Dompet diarsipkan'**
  String get toastWalletArchived;

  /// No description provided for @toastWalletUnarchived.
  ///
  /// In id, this message translates to:
  /// **'Dompet dikeluarkan dari arsip'**
  String get toastWalletUnarchived;

  /// No description provided for @importMmArchived.
  ///
  /// In id, this message translates to:
  /// **'diarsipkan'**
  String get importMmArchived;

  /// No description provided for @importMmMoved.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi yang sudah diimpor dipindah ke dompet yang benar.'**
  String importMmMoved(int count);

  /// No description provided for @currentBalanceHint.
  ///
  /// In id, this message translates to:
  /// **'Kalau saldo diubah, selisihnya dicatat sebagai transaksi Lainnya.'**
  String get currentBalanceHint;

  /// No description provided for @balanceAdjustmentNote.
  ///
  /// In id, this message translates to:
  /// **'Penyesuaian saldo'**
  String get balanceAdjustmentNote;

  /// No description provided for @manageWallets.
  ///
  /// In id, this message translates to:
  /// **'Kelola dompet'**
  String get manageWallets;

  /// No description provided for @manageAction.
  ///
  /// In id, this message translates to:
  /// **'Kelola'**
  String get manageAction;

  /// No description provided for @activeWallets.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get activeWallets;

  /// No description provided for @walletsTotal.
  ///
  /// In id, this message translates to:
  /// **'Total saldo {count} dompet aktif'**
  String walletsTotal(int count);

  /// No description provided for @walletTxCount.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi'**
  String walletTxCount(int count);

  /// No description provided for @archivedWalletLine.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi · saldo {amount}'**
  String archivedWalletLine(int count, String amount);

  /// No description provided for @unarchiveShort.
  ///
  /// In id, this message translates to:
  /// **'Keluarkan'**
  String get unarchiveShort;

  /// No description provided for @manageCategories.
  ///
  /// In id, this message translates to:
  /// **'Kelola kategori'**
  String get manageCategories;

  /// No description provided for @categoriesSub.
  ///
  /// In id, this message translates to:
  /// **'Urutkan, sembunyikan, atau gabungkan kategori'**
  String get categoriesSub;

  /// No description provided for @categoryReorderHint.
  ///
  /// In id, this message translates to:
  /// **'Tahan lalu geser kategori untuk mengubah urutan. Urutan ini juga dipakai di form catat transaksi.'**
  String get categoryReorderHint;

  /// No description provided for @categorySystemBadge.
  ///
  /// In id, this message translates to:
  /// **'bawaan'**
  String get categorySystemBadge;

  /// No description provided for @categoryBudgetMeta.
  ///
  /// In id, this message translates to:
  /// **'budget {amount}'**
  String categoryBudgetMeta(String amount);

  /// No description provided for @hiddenCategoriesTitle.
  ///
  /// In id, this message translates to:
  /// **'Disembunyikan ({count})'**
  String hiddenCategoriesTitle(int count);

  /// No description provided for @hiddenCategoriesHint.
  ///
  /// In id, this message translates to:
  /// **'Tidak muncul di form catat transaksi. Transaksi lamanya tetap memakai kategori ini.'**
  String get hiddenCategoriesHint;

  /// No description provided for @noHiddenCategories.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kategori yang disembunyikan.'**
  String get noHiddenCategories;

  /// No description provided for @showCategory.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan'**
  String get showCategory;

  /// No description provided for @newExpenseCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori pengeluaran baru'**
  String get newExpenseCategory;

  /// No description provided for @newIncomeCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori pemasukan baru'**
  String get newIncomeCategory;

  /// No description provided for @editCategory.
  ///
  /// In id, this message translates to:
  /// **'Ubah kategori'**
  String get editCategory;

  /// No description provided for @categoryName.
  ///
  /// In id, this message translates to:
  /// **'Nama kategori'**
  String get categoryName;

  /// No description provided for @categoryNameHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Kuota, Admin bank'**
  String get categoryNameHint;

  /// No description provided for @categoryNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Isi nama kategori dulu ya.'**
  String get categoryNameRequired;

  /// No description provided for @systemCategoryNameNote.
  ///
  /// In id, this message translates to:
  /// **'Nama kategori bawaan mengikuti bahasa app.'**
  String get systemCategoryNameNote;

  /// No description provided for @categoryColor.
  ///
  /// In id, this message translates to:
  /// **'Warna'**
  String get categoryColor;

  /// No description provided for @hideFromForm.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan dari form'**
  String get hideFromForm;

  /// No description provided for @showInForm.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan lagi di form'**
  String get showInForm;

  /// No description provided for @mergeCategory.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan ke kategori lain…'**
  String get mergeCategory;

  /// No description provided for @mergeCategoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan {name} ke…'**
  String mergeCategoryTitle(String name);

  /// No description provided for @mergeCategoryHint.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi akan dipindah, lalu kategori {name} dihapus.'**
  String mergeCategoryHint(int count, String name);

  /// No description provided for @mergeConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan kategori?'**
  String get mergeConfirmTitle;

  /// No description provided for @mergeConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi di {from} akan dipindah ke {to}, lalu {from} dihapus. Ini tidak bisa dibatalkan.'**
  String mergeConfirmBody(int count, String from, String to);

  /// No description provided for @mergeAction.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan'**
  String get mergeAction;

  /// No description provided for @deleteCategory.
  ///
  /// In id, this message translates to:
  /// **'Hapus kategori'**
  String get deleteCategory;

  /// No description provided for @deleteSystemCategoryHint.
  ///
  /// In id, this message translates to:
  /// **'Kategori bawaan tidak bisa dihapus, tapi bisa disembunyikan.'**
  String get deleteSystemCategoryHint;

  /// No description provided for @deleteUsedCategoryHint.
  ///
  /// In id, this message translates to:
  /// **'Masih dipakai {count} transaksi. Gabungkan dulu ke kategori lain.'**
  String deleteUsedCategoryHint(int count);

  /// No description provided for @toastCategorySaved.
  ///
  /// In id, this message translates to:
  /// **'Kategori tersimpan'**
  String get toastCategorySaved;

  /// No description provided for @toastCategoryHidden.
  ///
  /// In id, this message translates to:
  /// **'{name} disembunyikan'**
  String toastCategoryHidden(String name);

  /// No description provided for @toastCategoryShown.
  ///
  /// In id, this message translates to:
  /// **'{name} ditampilkan lagi'**
  String toastCategoryShown(String name);

  /// No description provided for @toastCategoryMerged.
  ///
  /// In id, this message translates to:
  /// **'{from} digabung ke {to}'**
  String toastCategoryMerged(String from, String to);

  /// No description provided for @toastCategoryDeleted.
  ///
  /// In id, this message translates to:
  /// **'Kategori dihapus'**
  String get toastCategoryDeleted;

  /// No description provided for @categoryIcon.
  ///
  /// In id, this message translates to:
  /// **'Ikon'**
  String get categoryIcon;

  /// No description provided for @categoryIconNone.
  ///
  /// In id, this message translates to:
  /// **'Tanpa ikon (huruf awal)'**
  String get categoryIconNone;

  /// No description provided for @iconFood.
  ///
  /// In id, this message translates to:
  /// **'Makan'**
  String get iconFood;

  /// No description provided for @iconCoffee.
  ///
  /// In id, this message translates to:
  /// **'Kopi'**
  String get iconCoffee;

  /// No description provided for @iconCar.
  ///
  /// In id, this message translates to:
  /// **'Mobil'**
  String get iconCar;

  /// No description provided for @iconMotorbike.
  ///
  /// In id, this message translates to:
  /// **'Motor'**
  String get iconMotorbike;

  /// No description provided for @iconShopping.
  ///
  /// In id, this message translates to:
  /// **'Belanja'**
  String get iconShopping;

  /// No description provided for @iconBills.
  ///
  /// In id, this message translates to:
  /// **'Tagihan'**
  String get iconBills;

  /// No description provided for @iconData.
  ///
  /// In id, this message translates to:
  /// **'Kuota'**
  String get iconData;

  /// No description provided for @iconEntertainment.
  ///
  /// In id, this message translates to:
  /// **'Hiburan'**
  String get iconEntertainment;

  /// No description provided for @iconHealth.
  ///
  /// In id, this message translates to:
  /// **'Kesehatan'**
  String get iconHealth;

  /// No description provided for @iconEducation.
  ///
  /// In id, this message translates to:
  /// **'Pendidikan'**
  String get iconEducation;

  /// No description provided for @iconGift.
  ///
  /// In id, this message translates to:
  /// **'Hadiah'**
  String get iconGift;

  /// No description provided for @iconClothes.
  ///
  /// In id, this message translates to:
  /// **'Pakaian'**
  String get iconClothes;

  /// No description provided for @iconHome.
  ///
  /// In id, this message translates to:
  /// **'Rumah'**
  String get iconHome;

  /// No description provided for @iconFriends.
  ///
  /// In id, this message translates to:
  /// **'Teman'**
  String get iconFriends;

  /// No description provided for @iconCharity.
  ///
  /// In id, this message translates to:
  /// **'Sedekah'**
  String get iconCharity;

  /// No description provided for @iconSalary.
  ///
  /// In id, this message translates to:
  /// **'Gaji'**
  String get iconSalary;

  /// No description provided for @iconSavings.
  ///
  /// In id, this message translates to:
  /// **'Tabungan'**
  String get iconSavings;

  /// No description provided for @iconInvestment.
  ///
  /// In id, this message translates to:
  /// **'Investasi'**
  String get iconInvestment;

  /// No description provided for @iconTravel.
  ///
  /// In id, this message translates to:
  /// **'Perjalanan'**
  String get iconTravel;

  /// No description provided for @search.
  ///
  /// In id, this message translates to:
  /// **'Cari'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari jurnal, catatan, kategori, nominal…'**
  String get searchHint;

  /// No description provided for @clearText.
  ///
  /// In id, this message translates to:
  /// **'Hapus teks'**
  String get clearText;

  /// No description provided for @searchScopeAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get searchScopeAll;

  /// No description provided for @searchScopeTx.
  ///
  /// In id, this message translates to:
  /// **'Transaksi'**
  String get searchScopeTx;

  /// No description provided for @periodAll.
  ///
  /// In id, this message translates to:
  /// **'Semua waktu'**
  String get periodAll;

  /// No description provided for @periodThisMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan ini'**
  String get periodThisMonth;

  /// No description provided for @periodThreeMonths.
  ///
  /// In id, this message translates to:
  /// **'3 bulan'**
  String get periodThreeMonths;

  /// No description provided for @recentSearches.
  ///
  /// In id, this message translates to:
  /// **'Pencarian terakhir'**
  String get recentSearches;

  /// No description provided for @clearRecentSearches.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get clearRecentSearches;

  /// No description provided for @trySearching.
  ///
  /// In id, this message translates to:
  /// **'Coba cari'**
  String get trySearching;

  /// No description provided for @searchCountEntries.
  ///
  /// In id, this message translates to:
  /// **'{count} jurnal'**
  String searchCountEntries(int count);

  /// No description provided for @searchSumOut.
  ///
  /// In id, this message translates to:
  /// **'keluar {amount}'**
  String searchSumOut(String amount);

  /// No description provided for @searchSumIn.
  ///
  /// In id, this message translates to:
  /// **'masuk {amount}'**
  String searchSumIn(String amount);

  /// No description provided for @searchNotFound.
  ///
  /// In id, this message translates to:
  /// **'Tidak ketemu'**
  String get searchNotFound;

  /// No description provided for @searchNotFoundBody.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada jurnal atau transaksi yang cocok dengan \"{query}\".'**
  String searchNotFoundBody(String query);

  /// No description provided for @searchNotFoundPeriodBody.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada jurnal atau transaksi yang cocok dengan \"{query}\" di periode ini.'**
  String searchNotFoundPeriodBody(String query);

  /// No description provided for @voiceNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan suara'**
  String get voiceNote;

  /// No description provided for @recordVoice.
  ///
  /// In id, this message translates to:
  /// **'Rekam suara'**
  String get recordVoice;

  /// No description provided for @recordAgain.
  ///
  /// In id, this message translates to:
  /// **'Rekam ulang'**
  String get recordAgain;

  /// No description provided for @recordingVoice.
  ///
  /// In id, this message translates to:
  /// **'Merekam suara...'**
  String get recordingVoice;

  /// No description provided for @transcription.
  ///
  /// In id, this message translates to:
  /// **'Transkripsi suara'**
  String get transcription;

  /// No description provided for @copyToStory.
  ///
  /// In id, this message translates to:
  /// **'Salin ke cerita'**
  String get copyToStory;

  /// No description provided for @copiedToStory.
  ///
  /// In id, this message translates to:
  /// **'Transkripsi disalin ke cerita'**
  String get copiedToStory;

  /// No description provided for @deleteVoiceConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus rekaman suara ini?'**
  String get deleteVoiceConfirm;

  /// No description provided for @quickAddVoice.
  ///
  /// In id, this message translates to:
  /// **'Catatan suara'**
  String get quickAddVoice;

  /// No description provided for @quickAddVoiceSub.
  ///
  /// In id, this message translates to:
  /// **'Rekam cerita & transkripsi otomatis'**
  String get quickAddVoiceSub;

  /// No description provided for @micPermissionRequired.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon diperlukan untuk merekam suara.'**
  String get micPermissionRequired;

  /// No description provided for @chartDistribution.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get chartDistribution;

  /// No description provided for @chartWeekly.
  ///
  /// In id, this message translates to:
  /// **'Mingguan'**
  String get chartWeekly;

  /// No description provided for @chartExpenseAnalysis.
  ///
  /// In id, this message translates to:
  /// **'Analisis Pengeluaran'**
  String get chartExpenseAnalysis;

  /// No description provided for @chartExpenseByCategory.
  ///
  /// In id, this message translates to:
  /// **'Distribusi Kategori'**
  String get chartExpenseByCategory;

  /// No description provided for @chartWeeklyTrend.
  ///
  /// In id, this message translates to:
  /// **'Tren Mingguan'**
  String get chartWeeklyTrend;

  /// No description provided for @chartAllCategories.
  ///
  /// In id, this message translates to:
  /// **'Semua kategori ({count})'**
  String chartAllCategories(int count);

  /// No description provided for @chartShowLess.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan'**
  String get chartShowLess;

  /// No description provided for @chartAvgWeekly.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata/minggu'**
  String get chartAvgWeekly;

  /// No description provided for @chartHighestWeek.
  ///
  /// In id, this message translates to:
  /// **'Tertinggi: M{week}'**
  String chartHighestWeek(int week);

  /// No description provided for @prevMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan sebelumnya'**
  String get prevMonth;

  /// No description provided for @nextMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan berikutnya'**
  String get nextMonth;

  /// No description provided for @thisMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan ini'**
  String get thisMonth;

  /// No description provided for @totalExpense.
  ///
  /// In id, this message translates to:
  /// **'Total Pengeluaran'**
  String get totalExpense;

  /// No description provided for @categoryCount.
  ///
  /// In id, this message translates to:
  /// **'{count} kategori'**
  String categoryCount(int count);

  /// No description provided for @googleDriveConnected.
  ///
  /// In id, this message translates to:
  /// **'Terhubung'**
  String get googleDriveConnected;

  /// No description provided for @googleDriveNotConnected.
  ///
  /// In id, this message translates to:
  /// **'Belum terhubung'**
  String get googleDriveNotConnected;

  /// No description provided for @googleDriveLastBackup.
  ///
  /// In id, this message translates to:
  /// **'Cadangan terakhir: {time}'**
  String googleDriveLastBackup(String time);

  /// No description provided for @googleDriveNever.
  ///
  /// In id, this message translates to:
  /// **'Belum pernah dicadangkan'**
  String get googleDriveNever;

  /// No description provided for @googleDriveSheetsPreview.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau Sheets'**
  String get googleDriveSheetsPreview;

  /// No description provided for @googleSignIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Google'**
  String get googleSignIn;

  /// No description provided for @googleSignInPrompt.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan akun Google untuk sinkronisasi otomatis ke Google Drive.'**
  String get googleSignInPrompt;

  /// No description provided for @guestMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Tamu (Offline)'**
  String get guestMode;

  /// No description provided for @guestModePrompt.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Google atau Email server untuk mencadangkan data.'**
  String get guestModePrompt;

  /// No description provided for @settingsApp.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi'**
  String get settingsApp;

  /// No description provided for @settingsAppearance.
  ///
  /// In id, this message translates to:
  /// **'Tampilan & bahasa'**
  String get settingsAppearance;

  /// No description provided for @settingsFinanceSub.
  ///
  /// In id, this message translates to:
  /// **'Dompet, kategori, budget'**
  String get settingsFinanceSub;

  /// No description provided for @manageWalletsSub.
  ///
  /// In id, this message translates to:
  /// **'Tambah, ubah saldo, arsip'**
  String get manageWalletsSub;

  /// No description provided for @settingsBackup.
  ///
  /// In id, this message translates to:
  /// **'Cadangan & pemulihan'**
  String get settingsBackup;

  /// No description provided for @settingsBackupDriveSub.
  ///
  /// In id, this message translates to:
  /// **'Google Drive, ekspor, impor'**
  String get settingsBackupDriveSub;

  /// No description provided for @settingsBackupLocalSub.
  ///
  /// In id, this message translates to:
  /// **'Ekspor dan impor file'**
  String get settingsBackupLocalSub;

  /// No description provided for @settingsPinOn.
  ///
  /// In id, this message translates to:
  /// **'PIN aktif'**
  String get settingsPinOn;

  /// No description provided for @settingsPinBioOn.
  ///
  /// In id, this message translates to:
  /// **'PIN dan biometrik aktif'**
  String get settingsPinBioOn;

  /// No description provided for @settingsPinOff.
  ///
  /// In id, this message translates to:
  /// **'PIN tidak aktif'**
  String get settingsPinOff;

  /// No description provided for @settingsVersion.
  ///
  /// In id, this message translates to:
  /// **'Versi & update'**
  String get settingsVersion;

  /// No description provided for @changePin.
  ///
  /// In id, this message translates to:
  /// **'Ganti PIN'**
  String get changePin;

  /// No description provided for @openBackup.
  ///
  /// In id, this message translates to:
  /// **'Buka cadangan'**
  String get openBackup;

  /// No description provided for @serverTagOff.
  ///
  /// In id, this message translates to:
  /// **'Belum masuk'**
  String get serverTagOff;

  /// No description provided for @driveNotConnected.
  ///
  /// In id, this message translates to:
  /// **'Google Drive belum terhubung'**
  String get driveNotConnected;

  /// No description provided for @backupRangeHint.
  ///
  /// In id, this message translates to:
  /// **'Periode tabel yang tampil. Data pemulihan selalu lengkap.'**
  String get backupRangeHint;

  /// No description provided for @disconnectDriveConfirm.
  ///
  /// In id, this message translates to:
  /// **'Putuskan Google Drive?'**
  String get disconnectDriveConfirm;

  /// No description provided for @disconnectDriveBody.
  ///
  /// In id, this message translates to:
  /// **'Data di perangkat dan cadangan di Drive tetap ada. Login server tidak berubah.'**
  String get disconnectDriveBody;

  /// No description provided for @stayConnected.
  ///
  /// In id, this message translates to:
  /// **'Tetap terhubung'**
  String get stayConnected;

  /// No description provided for @disconnect.
  ///
  /// In id, this message translates to:
  /// **'Putuskan'**
  String get disconnect;

  /// No description provided for @backupFirst.
  ///
  /// In id, this message translates to:
  /// **'Cadangkan dulu'**
  String get backupFirst;

  /// No description provided for @signOutAck.
  ///
  /// In id, this message translates to:
  /// **'Saya mengerti data di perangkat ini akan dihapus'**
  String get signOutAck;

  /// No description provided for @signOutAndDelete.
  ///
  /// In id, this message translates to:
  /// **'Keluar dan hapus data'**
  String get signOutAndDelete;

  /// No description provided for @serverName.
  ///
  /// In id, this message translates to:
  /// **'Server Nyawtat'**
  String get serverName;

  /// No description provided for @serverNotSignedIn.
  ///
  /// In id, this message translates to:
  /// **'Belum masuk, data belum tersinkron'**
  String get serverNotSignedIn;

  /// No description provided for @serverAutoSynced.
  ///
  /// In id, this message translates to:
  /// **'Sinkron otomatis · terakhir {time}'**
  String serverAutoSynced(String time);

  /// No description provided for @connect.
  ///
  /// In id, this message translates to:
  /// **'Hubungkan'**
  String get connect;

  /// No description provided for @retry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get retry;

  /// No description provided for @serverSignInTitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk ke server'**
  String get serverSignInTitle;

  /// No description provided for @serverRegisterTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar akun server'**
  String get serverRegisterTitle;

  /// No description provided for @serverDriveStays.
  ///
  /// In id, this message translates to:
  /// **'Google Drive tetap terhubung. Akun server terpisah dari akun Google.'**
  String get serverDriveStays;

  /// No description provided for @serverDataScope.
  ///
  /// In id, this message translates to:
  /// **'Dikirim ke server: jurnal (teks), transaksi, dompet, kategori, dan budget. Tagihan, impian, rencana, pengingat, lampiran, dan rekaman suara tetap hanya di perangkat ini.'**
  String get serverDataScope;

  /// No description provided for @googleDriveOnlyHint.
  ///
  /// In id, this message translates to:
  /// **'Google hanya untuk cadangan Drive. Atau pakai server:'**
  String get googleDriveOnlyHint;

  /// No description provided for @disconnectDrive.
  ///
  /// In id, this message translates to:
  /// **'Putuskan Google Drive'**
  String get disconnectDrive;

  /// No description provided for @disconnectDriveSub.
  ///
  /// In id, this message translates to:
  /// **'Data di perangkat ini tetap ada'**
  String get disconnectDriveSub;

  /// No description provided for @signOutServer.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari server'**
  String get signOutServer;

  /// No description provided for @signOutServerSub.
  ///
  /// In id, this message translates to:
  /// **'Data di perangkat ini akan dihapus'**
  String get signOutServerSub;

  /// No description provided for @signOutServerConfirm.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari server?'**
  String get signOutServerConfirm;

  /// No description provided for @signOutLocalOnly.
  ///
  /// In id, this message translates to:
  /// **'Tagihan, impian, rencana, pengingat, lampiran, dan rekaman suara tidak ada di server dan akan hilang. Cadangkan dulu kalau masih dipakai.'**
  String get signOutLocalOnly;

  /// No description provided for @rangeAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Riwayat'**
  String get rangeAll;

  /// No description provided for @rangeThisYear.
  ///
  /// In id, this message translates to:
  /// **'Tahun Ini'**
  String get rangeThisYear;

  /// No description provided for @rangeThisMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan Ini'**
  String get rangeThisMonth;

  /// No description provided for @rangeCustom.
  ///
  /// In id, this message translates to:
  /// **'Rentang Kustom'**
  String get rangeCustom;

  /// No description provided for @rangeCustomFrom.
  ///
  /// In id, this message translates to:
  /// **'Dari'**
  String get rangeCustomFrom;

  /// No description provided for @rangeCustomTo.
  ///
  /// In id, this message translates to:
  /// **'Sampai'**
  String get rangeCustomTo;

  /// No description provided for @backupNow.
  ///
  /// In id, this message translates to:
  /// **'Cadangkan ke Drive'**
  String get backupNow;

  /// No description provided for @backupNowSuccess.
  ///
  /// In id, this message translates to:
  /// **'Berhasil dicadangkan ke Google Drive!'**
  String get backupNowSuccess;

  /// No description provided for @backupNowLoading.
  ///
  /// In id, this message translates to:
  /// **'Mengunggah ke Drive...'**
  String get backupNowLoading;

  /// No description provided for @openInSheets.
  ///
  /// In id, this message translates to:
  /// **'Buka di Sheets'**
  String get openInSheets;

  /// No description provided for @restoreFromDrive.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan dari Drive'**
  String get restoreFromDrive;

  /// No description provided for @restoreFromDriveConfirm.
  ///
  /// In id, this message translates to:
  /// **'Cadangan digabung ke data di perangkat. Catatan yang lebih baru di perangkat tidak ditimpa, dan akunmu tetap masuk.'**
  String get restoreFromDriveConfirm;

  /// No description provided for @restoreFromDriveSuccess.
  ///
  /// In id, this message translates to:
  /// **'Data berhasil dipulihkan dari Google Drive!'**
  String get restoreFromDriveSuccess;

  /// No description provided for @driveIncludeMedia.
  ///
  /// In id, this message translates to:
  /// **'Sertakan foto & suara'**
  String get driveIncludeMedia;

  /// No description provided for @driveIncludeMediaSub.
  ///
  /// In id, this message translates to:
  /// **'{photos} foto · {voices} rekaman · {size}, memakai ruang Drive-mu'**
  String driveIncludeMediaSub(int photos, int voices, String size);

  /// No description provided for @driveIncludeMediaOff.
  ///
  /// In id, this message translates to:
  /// **'Hanya catatan dan transaksi yang dicadangkan'**
  String get driveIncludeMediaOff;

  /// No description provided for @driveWifiOnly.
  ///
  /// In id, this message translates to:
  /// **'Unggah media hanya lewat Wi-Fi'**
  String get driveWifiOnly;

  /// No description provided for @driveWifiOnlySub.
  ///
  /// In id, this message translates to:
  /// **'Catatan tetap diunggah lewat data seluler'**
  String get driveWifiOnlySub;

  /// No description provided for @driveFinding.
  ///
  /// In id, this message translates to:
  /// **'Mencari cadangan…'**
  String get driveFinding;

  /// No description provided for @driveBackingUp.
  ///
  /// In id, this message translates to:
  /// **'Mencadangkan…'**
  String get driveBackingUp;

  /// No description provided for @driveRestoring.
  ///
  /// In id, this message translates to:
  /// **'Memulihkan…'**
  String get driveRestoring;

  /// No description provided for @driveKeepOpen.
  ///
  /// In id, this message translates to:
  /// **'Jangan tutup Nyawtat sampai selesai.'**
  String get driveKeepOpen;

  /// No description provided for @driveStepData.
  ///
  /// In id, this message translates to:
  /// **'Catatan & transaksi'**
  String get driveStepData;

  /// No description provided for @driveStepPhotos.
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get driveStepPhotos;

  /// No description provided for @driveStepVoices.
  ///
  /// In id, this message translates to:
  /// **'Rekaman suara'**
  String get driveStepVoices;

  /// No description provided for @driveStepDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get driveStepDone;

  /// No description provided for @driveStepWaiting.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get driveStepWaiting;

  /// No description provided for @driveStepWorking.
  ///
  /// In id, this message translates to:
  /// **'Memproses…'**
  String get driveStepWorking;

  /// No description provided for @driveCancel.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get driveCancel;

  /// No description provided for @driveSkipped.
  ///
  /// In id, this message translates to:
  /// **'dilewati'**
  String get driveSkipped;

  /// No description provided for @driveBackupDoneTitle.
  ///
  /// In id, this message translates to:
  /// **'Cadangan tersimpan'**
  String get driveBackupDoneTitle;

  /// No description provided for @driveRestoreDoneTitle.
  ///
  /// In id, this message translates to:
  /// **'Data dipulihkan'**
  String get driveRestoreDoneTitle;

  /// No description provided for @driveFailedTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum berhasil'**
  String get driveFailedTitle;

  /// No description provided for @driveSavedWhere.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan di folder Nyawtat di Google Drive.'**
  String get driveSavedWhere;

  /// No description provided for @driveBackupDoneMedia.
  ///
  /// In id, this message translates to:
  /// **'{records} catatan, {photos} foto, dan {voices} rekaman aman. Berikutnya hanya file baru yang diunggah.'**
  String driveBackupDoneMedia(int records, int photos, int voices);

  /// No description provided for @driveBackupDoneData.
  ///
  /// In id, this message translates to:
  /// **'{records} catatan aman. Foto dan suara tidak ikut.'**
  String driveBackupDoneData(int records);

  /// No description provided for @driveWaitingWifi.
  ///
  /// In id, this message translates to:
  /// **'Catatan aman. Foto dan suara belum diunggah karena sedang memakai data seluler; cadangkan lagi saat tersambung Wi-Fi.'**
  String get driveWaitingWifi;

  /// No description provided for @driveRestoreDoneMedia.
  ///
  /// In id, this message translates to:
  /// **'{records} catatan dan {files} file foto & suara kembali.'**
  String driveRestoreDoneMedia(int records, int files);

  /// No description provided for @driveRestoreDoneData.
  ///
  /// In id, this message translates to:
  /// **'{records} catatan kembali.'**
  String driveRestoreDoneData(int records);

  /// No description provided for @driveMissingFiles.
  ///
  /// In id, this message translates to:
  /// **'{count} file tidak ditemukan di Drive. Catatannya tetap dipulihkan, tanpa file itu.'**
  String driveMissingFiles(int count);

  /// No description provided for @driveLatestBackup.
  ///
  /// In id, this message translates to:
  /// **'Cadangan terbaru: {time}'**
  String driveLatestBackup(String time);

  /// No description provided for @driveDataSaved.
  ///
  /// In id, this message translates to:
  /// **'Catatan dan transaksi sudah tersimpan di Drive.'**
  String get driveDataSaved;

  /// No description provided for @driveErrorOffline.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada internet. Coba lagi setelah tersambung.'**
  String get driveErrorOffline;

  /// No description provided for @driveErrorQuota.
  ///
  /// In id, this message translates to:
  /// **'Ruang Google Drive penuh. Kosongkan ruang, atau cadangkan tanpa foto dan suara.'**
  String get driveErrorQuota;

  /// No description provided for @driveErrorNoBackup.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada file cadangan di Google Drive.'**
  String get driveErrorNoBackup;

  /// No description provided for @driveErrorSignIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk lagi ke akun Google, lalu coba lagi.'**
  String get driveErrorSignIn;

  /// No description provided for @driveErrorOther.
  ///
  /// In id, this message translates to:
  /// **'Gagal. Coba lagi.'**
  String get driveErrorOther;

  /// No description provided for @localDataTitle.
  ///
  /// In id, this message translates to:
  /// **'Penyimpanan Lokal'**
  String get localDataTitle;

  /// No description provided for @localBackup.
  ///
  /// In id, this message translates to:
  /// **'Cadangkan Data (Ekspor)'**
  String get localBackup;

  /// No description provided for @localBackupSub.
  ///
  /// In id, this message translates to:
  /// **'Simpan file Excel (.xlsx) atau Cadangan (.json) ke HP, tanpa foto dan suara'**
  String get localBackupSub;

  /// No description provided for @localRestore.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan / Impor Data'**
  String get localRestore;

  /// No description provided for @localRestoreSub.
  ///
  /// In id, this message translates to:
  /// **'Deteksi otomatis file Nyawtat atau Money Manager'**
  String get localRestoreSub;

  /// No description provided for @formatExcel.
  ///
  /// In id, this message translates to:
  /// **'Laporan Excel (.xlsx)'**
  String get formatExcel;

  /// No description provided for @formatExcelDesc.
  ///
  /// In id, this message translates to:
  /// **'Bisa dibuka, dianalisis, dan dicetak di Google Sheets / Microsoft Excel.'**
  String get formatExcelDesc;

  /// No description provided for @formatJson.
  ///
  /// In id, this message translates to:
  /// **'File Cadangan Nyawtat (.json)'**
  String get formatJson;

  /// No description provided for @formatJsonDesc.
  ///
  /// In id, this message translates to:
  /// **'Cadangan lengkap dengan relasi data untuk dipulihkan ke HP lain.'**
  String get formatJsonDesc;

  /// No description provided for @exportAction.
  ///
  /// In id, this message translates to:
  /// **'Ekspor & Bagikan File'**
  String get exportAction;

  /// No description provided for @selectBackupFile.
  ///
  /// In id, this message translates to:
  /// **'Pilih File Cadangan'**
  String get selectBackupFile;

  /// No description provided for @selectBackupFileHint.
  ///
  /// In id, this message translates to:
  /// **'Mendukung .json (Nyawtat) atau .mmbak / .sqlite / .xlsx (Money Manager)'**
  String get selectBackupFileHint;

  /// No description provided for @unsupportedFileFormat.
  ///
  /// In id, this message translates to:
  /// **'Format file tidak dikenali. Pilih file backup .json atau file Money Manager.'**
  String get unsupportedFileFormat;

  /// No description provided for @addSubcategory.
  ///
  /// In id, this message translates to:
  /// **'Subkategori'**
  String get addSubcategory;

  /// No description provided for @allOfCategory.
  ///
  /// In id, this message translates to:
  /// **'Semua {name}'**
  String allOfCategory(String name);

  /// No description provided for @subcategoryCount.
  ///
  /// In id, this message translates to:
  /// **'{count} subkategori'**
  String subcategoryCount(int count);

  /// No description provided for @newSubcategory.
  ///
  /// In id, this message translates to:
  /// **'Subkategori baru di {parent}'**
  String newSubcategory(String parent);

  /// No description provided for @editSubcategory.
  ///
  /// In id, this message translates to:
  /// **'Ubah subkategori'**
  String get editSubcategory;

  /// No description provided for @subcategoryColorNote.
  ///
  /// In id, this message translates to:
  /// **'Warna mengikuti kategori {parent}.'**
  String subcategoryColorNote(String parent);

  /// No description provided for @greetingMorning.
  ///
  /// In id, this message translates to:
  /// **'Selamat pagi!'**
  String get greetingMorning;

  /// No description provided for @greetingNoon.
  ///
  /// In id, this message translates to:
  /// **'Selamat siang!'**
  String get greetingNoon;

  /// No description provided for @greetingAfternoon.
  ///
  /// In id, this message translates to:
  /// **'Selamat sore!'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In id, this message translates to:
  /// **'Selamat malam!'**
  String get greetingEvening;

  /// No description provided for @greetingCount.
  ///
  /// In id, this message translates to:
  /// **'Sudah {count} catatan hari ini. Mantap!'**
  String greetingCount(int count);

  /// No description provided for @greetingEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan hari ini. Yuk mulai!'**
  String get greetingEmpty;

  /// No description provided for @journalPromptTitle.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan hari ini'**
  String get journalPromptTitle;

  /// No description provided for @journalPromptAction.
  ///
  /// In id, this message translates to:
  /// **'Tulis jawaban ›'**
  String get journalPromptAction;

  /// No description provided for @journalPrompt1.
  ///
  /// In id, this message translates to:
  /// **'Apa hal kecil yang bikin kamu senyum hari ini?'**
  String get journalPrompt1;

  /// No description provided for @journalPrompt2.
  ///
  /// In id, this message translates to:
  /// **'Apa yang paling kamu syukuri hari ini?'**
  String get journalPrompt2;

  /// No description provided for @journalPrompt3.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran apa hari ini yang paling worth it?'**
  String get journalPrompt3;

  /// No description provided for @journalPrompt4.
  ///
  /// In id, this message translates to:
  /// **'Apa yang ingin kamu lakukan lebih baik besok?'**
  String get journalPrompt4;

  /// No description provided for @journalPrompt5.
  ///
  /// In id, this message translates to:
  /// **'Siapa yang membuat harimu lebih ringan?'**
  String get journalPrompt5;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In id, this message translates to:
  /// **'Ada versi baru!'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In id, this message translates to:
  /// **'Nyawtat {version} sudah tersedia{size}. Datamu tetap aman saat update.'**
  String updateAvailableBody(String version, String size);

  /// No description provided for @updateDownload.
  ///
  /// In id, this message translates to:
  /// **'Unduh'**
  String get updateDownload;

  /// No description provided for @updateWhatsNew.
  ///
  /// In id, this message translates to:
  /// **'Apa yang baru?'**
  String get updateWhatsNew;

  /// No description provided for @updateLater.
  ///
  /// In id, this message translates to:
  /// **'Nanti saja'**
  String get updateLater;

  /// No description provided for @updateDownloading.
  ///
  /// In id, this message translates to:
  /// **'Mengunduh {version}…'**
  String updateDownloading(String version);

  /// No description provided for @updateDownloadProgress.
  ///
  /// In id, this message translates to:
  /// **'{done} / {total} · app tetap bisa dipakai'**
  String updateDownloadProgress(String done, String total);

  /// No description provided for @updateCancel.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get updateCancel;

  /// No description provided for @updateReadyTitle.
  ///
  /// In id, this message translates to:
  /// **'Siap dipasang!'**
  String get updateReadyTitle;

  /// No description provided for @updateReadyBody.
  ///
  /// In id, this message translates to:
  /// **'File sudah dicek keasliannya. Pemasangan cuma butuh beberapa detik.'**
  String get updateReadyBody;

  /// No description provided for @updateInstallNow.
  ///
  /// In id, this message translates to:
  /// **'Pasang sekarang'**
  String get updateInstallNow;

  /// No description provided for @updateWhatsNewTitle.
  ///
  /// In id, this message translates to:
  /// **'Apa yang baru di {version}'**
  String updateWhatsNewTitle(String version);

  /// No description provided for @updateReleased.
  ///
  /// In id, this message translates to:
  /// **'Dirilis {date}'**
  String updateReleased(String date);

  /// No description provided for @updateInstallHint.
  ///
  /// In id, this message translates to:
  /// **'Diunduh di dalam app, lalu Android akan minta konfirmasi pemasangan. Pemasangan pertama minta izin \"Instal aplikasi tak dikenal\" untuk Nyawtat. Datamu tetap aman.'**
  String get updateInstallHint;

  /// No description provided for @updateDownloadAndInstall.
  ///
  /// In id, this message translates to:
  /// **'Unduh & pasang'**
  String get updateDownloadAndInstall;

  /// No description provided for @updateOpenRelease.
  ///
  /// In id, this message translates to:
  /// **'Buka halaman rilis'**
  String get updateOpenRelease;

  /// No description provided for @updateRemindLater.
  ///
  /// In id, this message translates to:
  /// **'Ingatkan nanti'**
  String get updateRemindLater;

  /// No description provided for @updateErrorNetwork.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengunduh. Periksa internet lalu coba lagi.'**
  String get updateErrorNetwork;

  /// No description provided for @updateErrorChecksum.
  ///
  /// In id, this message translates to:
  /// **'File update tidak cocok dengan rilis resmi, jadi tidak dipasang.'**
  String get updateErrorChecksum;

  /// No description provided for @updateErrorPermission.
  ///
  /// In id, this message translates to:
  /// **'Izinkan Nyawtat memasang aplikasi, lalu ketuk Pasang sekarang lagi.'**
  String get updateErrorPermission;

  /// No description provided for @updateErrorSource.
  ///
  /// In id, this message translates to:
  /// **'File update bukan dari rilis resmi Nyawtat.'**
  String get updateErrorSource;

  /// No description provided for @aboutTitle.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In id, this message translates to:
  /// **'Versi {version} ({build})'**
  String aboutVersion(String version, String build);

  /// No description provided for @updateLastChecked.
  ///
  /// In id, this message translates to:
  /// **'Terakhir dicek: {when}'**
  String updateLastChecked(String when);

  /// No description provided for @updateCheckNow.
  ///
  /// In id, this message translates to:
  /// **'Cek update'**
  String get updateCheckNow;

  /// No description provided for @updateChecking.
  ///
  /// In id, this message translates to:
  /// **'Nyaw sedang mengecek…'**
  String get updateChecking;

  /// No description provided for @updateVersionAvailable.
  ///
  /// In id, this message translates to:
  /// **'Versi {version} tersedia'**
  String updateVersionAvailable(String version);

  /// No description provided for @updateUpToDate.
  ///
  /// In id, this message translates to:
  /// **'Sudah versi terbaru'**
  String get updateUpToDate;

  /// No description provided for @updateCheckFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengecek. Periksa koneksi internet.'**
  String get updateCheckFailed;

  /// No description provided for @updateAuto.
  ///
  /// In id, this message translates to:
  /// **'Cek update otomatis'**
  String get updateAuto;

  /// No description provided for @updateAutoSub.
  ///
  /// In id, this message translates to:
  /// **'Sekali sehari saat ada internet'**
  String get updateAutoSub;

  /// No description provided for @updatePrivacyNote.
  ///
  /// In id, this message translates to:
  /// **'Nyawtat hanya membaca daftar rilis di GitHub. Tidak ada data pribadi yang dikirim.'**
  String get updatePrivacyNote;

  /// No description provided for @aboutReleases.
  ///
  /// In id, this message translates to:
  /// **'Riwayat versi'**
  String get aboutReleases;

  /// No description provided for @aboutReleasesSub.
  ///
  /// In id, this message translates to:
  /// **'Apa yang berubah di tiap versi'**
  String get aboutReleasesSub;

  /// No description provided for @historyMine.
  ///
  /// In id, this message translates to:
  /// **'Versi kamu'**
  String get historyMine;

  /// No description provided for @historyUpdateHint.
  ///
  /// In id, this message translates to:
  /// **'Perbarui untuk dapat fitur baru'**
  String get historyUpdateHint;

  /// No description provided for @historyView.
  ///
  /// In id, this message translates to:
  /// **'Lihat'**
  String get historyView;

  /// No description provided for @historyOffline.
  ///
  /// In id, this message translates to:
  /// **'Riwayat ini tersimpan di dalam app dan bisa dibuka tanpa internet.'**
  String get historyOffline;

  /// No description provided for @aboutTester.
  ///
  /// In id, this message translates to:
  /// **'Jadi tester'**
  String get aboutTester;

  /// No description provided for @aboutTesterSub.
  ///
  /// In id, this message translates to:
  /// **'Dapat versi baru lebih dulu'**
  String get aboutTesterSub;

  /// No description provided for @updateSnoozed.
  ///
  /// In id, this message translates to:
  /// **'Oke! Nyaw ingatkan lagi besok.'**
  String get updateSnoozed;

  /// No description provided for @games.
  ///
  /// In id, this message translates to:
  /// **'Permainan'**
  String get games;

  /// No description provided for @gamesSub.
  ///
  /// In id, this message translates to:
  /// **'Lagi penat? Rehat sebentar bareng Nyaw.'**
  String get gamesSub;

  /// No description provided for @gameWheel.
  ///
  /// In id, this message translates to:
  /// **'Roda putar'**
  String get gameWheel;

  /// No description provided for @gameRps.
  ///
  /// In id, this message translates to:
  /// **'Batu gunting kertas'**
  String get gameRps;

  /// No description provided for @gameWheelFood.
  ///
  /// In id, this message translates to:
  /// **'Makan apa?'**
  String get gameWheelFood;

  /// No description provided for @gameWheelDrink.
  ///
  /// In id, this message translates to:
  /// **'Minum apa?'**
  String get gameWheelDrink;

  /// No description provided for @gameWheelYesNo.
  ///
  /// In id, this message translates to:
  /// **'Ya / Tidak'**
  String get gameWheelYesNo;

  /// No description provided for @gameWheelActivity.
  ///
  /// In id, this message translates to:
  /// **'Mau ngapain?'**
  String get gameWheelActivity;

  /// No description provided for @gameWheelFoodDefaults.
  ///
  /// In id, this message translates to:
  /// **'Nasi padang|Bakso|Mie ayam|Soto|Ayam geprek|Gado-gado'**
  String get gameWheelFoodDefaults;

  /// No description provided for @gameWheelDrinkDefaults.
  ///
  /// In id, this message translates to:
  /// **'Kopi susu|Es teh|Jus alpukat|Air putih'**
  String get gameWheelDrinkDefaults;

  /// No description provided for @gameWheelYesNoDefaults.
  ///
  /// In id, this message translates to:
  /// **'Ya|Tidak'**
  String get gameWheelYesNoDefaults;

  /// No description provided for @gameWheelActivityDefaults.
  ///
  /// In id, this message translates to:
  /// **'Baca buku|Jalan sore|Nonton film|Tidur siang|Beres-beres'**
  String get gameWheelActivityDefaults;

  /// No description provided for @gameSpin.
  ///
  /// In id, this message translates to:
  /// **'Putar'**
  String get gameSpin;

  /// No description provided for @gameSpinAgain.
  ///
  /// In id, this message translates to:
  /// **'Putar lagi'**
  String get gameSpinAgain;

  /// No description provided for @gameReady.
  ///
  /// In id, this message translates to:
  /// **'Siap?'**
  String get gameReady;

  /// No description provided for @gameTapSpin.
  ///
  /// In id, this message translates to:
  /// **'Ketuk Putar'**
  String get gameTapSpin;

  /// No description provided for @gameSpinning.
  ///
  /// In id, this message translates to:
  /// **'Muter… muter…'**
  String get gameSpinning;

  /// No description provided for @gameWait.
  ///
  /// In id, this message translates to:
  /// **'Tunggu ya'**
  String get gameWait;

  /// No description provided for @gameNyawPicks.
  ///
  /// In id, this message translates to:
  /// **'Nyaw pilih'**
  String get gameNyawPicks;

  /// No description provided for @gameRecordExpense.
  ///
  /// In id, this message translates to:
  /// **'Catat pengeluaran'**
  String get gameRecordExpense;

  /// No description provided for @gameWheelItems.
  ///
  /// In id, this message translates to:
  /// **'Isi roda'**
  String get gameWheelItems;

  /// No description provided for @gameWheelCount.
  ///
  /// In id, this message translates to:
  /// **'{count} dari maks {max}'**
  String gameWheelCount(int count, int max);

  /// No description provided for @gameWheelAddHint.
  ///
  /// In id, this message translates to:
  /// **'Tambah pilihan, mis. Bakso'**
  String get gameWheelAddHint;

  /// No description provided for @gameRemoveOption.
  ///
  /// In id, this message translates to:
  /// **'Hapus {name}'**
  String gameRemoveOption(String name);

  /// No description provided for @gameWheelColors.
  ///
  /// In id, this message translates to:
  /// **'Warna roda'**
  String get gameWheelColors;

  /// No description provided for @gameWheelPaletteRainbow.
  ///
  /// In id, this message translates to:
  /// **'Pelangi'**
  String get gameWheelPaletteRainbow;

  /// No description provided for @gameWheelPaletteAccent.
  ///
  /// In id, this message translates to:
  /// **'Aksen'**
  String get gameWheelPaletteAccent;

  /// No description provided for @gameWheelPalettePastel.
  ///
  /// In id, this message translates to:
  /// **'Pastel'**
  String get gameWheelPalettePastel;

  /// No description provided for @gameWheelPaletteSunset.
  ///
  /// In id, this message translates to:
  /// **'Senja'**
  String get gameWheelPaletteSunset;

  /// No description provided for @gameWheelPaletteOcean.
  ///
  /// In id, this message translates to:
  /// **'Laut'**
  String get gameWheelPaletteOcean;

  /// No description provided for @gameWheelPaletteForest.
  ///
  /// In id, this message translates to:
  /// **'Hutan'**
  String get gameWheelPaletteForest;

  /// No description provided for @gameWheelPaletteCustom.
  ///
  /// In id, this message translates to:
  /// **'Kustom'**
  String get gameWheelPaletteCustom;

  /// No description provided for @gameWheelCustomHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk nomor irisan, lalu pilih warnanya. Warna berulang tiap 6 irisan.'**
  String get gameWheelCustomHint;

  /// No description provided for @gameWheelSlot.
  ///
  /// In id, this message translates to:
  /// **'Warna irisan {n}'**
  String gameWheelSlot(int n);

  /// No description provided for @gameWheelUseColor.
  ///
  /// In id, this message translates to:
  /// **'Pakai warna {hex}'**
  String gameWheelUseColor(String hex);

  /// No description provided for @gameWheelOtherColor.
  ///
  /// In id, this message translates to:
  /// **'Warna lain'**
  String get gameWheelOtherColor;

  /// No description provided for @gameWheelResetColors.
  ///
  /// In id, this message translates to:
  /// **'Atur ulang'**
  String get gameWheelResetColors;

  /// No description provided for @gameWheelColorsNote.
  ///
  /// In id, this message translates to:
  /// **'Berlaku untuk semua roda. Di warna kustom, tulisan otomatis hitam/putih agar tetap terbaca.'**
  String get gameWheelColorsNote;

  /// No description provided for @gameYou.
  ///
  /// In id, this message translates to:
  /// **'Kamu'**
  String get gameYou;

  /// No description provided for @gameRock.
  ///
  /// In id, this message translates to:
  /// **'Batu'**
  String get gameRock;

  /// No description provided for @gameScissors.
  ///
  /// In id, this message translates to:
  /// **'Gunting'**
  String get gameScissors;

  /// No description provided for @gamePaper.
  ///
  /// In id, this message translates to:
  /// **'Kertas'**
  String get gamePaper;

  /// No description provided for @gamePickHand.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanganmu'**
  String get gamePickHand;

  /// No description provided for @gameCounting.
  ///
  /// In id, this message translates to:
  /// **'Batu… gunting… kertas!'**
  String get gameCounting;

  /// No description provided for @gameWin.
  ///
  /// In id, this message translates to:
  /// **'Kamu menang!'**
  String get gameWin;

  /// No description provided for @gameLose.
  ///
  /// In id, this message translates to:
  /// **'Nyaw menang'**
  String get gameLose;

  /// No description provided for @gameTie.
  ///
  /// In id, this message translates to:
  /// **'Seri, coba lagi'**
  String get gameTie;

  /// No description provided for @gameTieLabel.
  ///
  /// In id, this message translates to:
  /// **'Seri'**
  String get gameTieLabel;

  /// No description provided for @gameScore.
  ///
  /// In id, this message translates to:
  /// **'Skor'**
  String get gameScore;

  /// No description provided for @gameResetScore.
  ///
  /// In id, this message translates to:
  /// **'Ulang'**
  String get gameResetScore;

  /// No description provided for @gameHubTitle.
  ///
  /// In id, this message translates to:
  /// **'Rehat dulu, yuk'**
  String get gameHubTitle;

  /// No description provided for @gameHubHint.
  ///
  /// In id, this message translates to:
  /// **'Lagi penat? Main sebentar bareng Nyaw, nanti lanjut lagi.'**
  String get gameHubHint;

  /// No description provided for @gameHubFootnote.
  ///
  /// In id, this message translates to:
  /// **'Skor dan rekor tersimpan di HP-mu saja, tidak ikut tersinkron.'**
  String get gameHubFootnote;

  /// No description provided for @gameRest.
  ///
  /// In id, this message translates to:
  /// **'Rehat sebentar'**
  String get gameRest;

  /// No description provided for @gameRestAll.
  ///
  /// In id, this message translates to:
  /// **'Semua permainan'**
  String get gameRestAll;

  /// No description provided for @gameShortWheel.
  ///
  /// In id, this message translates to:
  /// **'Roda'**
  String get gameShortWheel;

  /// No description provided for @gameShortRps.
  ///
  /// In id, this message translates to:
  /// **'Suit'**
  String get gameShortRps;

  /// No description provided for @gameShortMemory.
  ///
  /// In id, this message translates to:
  /// **'Kartu'**
  String get gameShortMemory;

  /// No description provided for @gameShortPrompt.
  ///
  /// In id, this message translates to:
  /// **'Kocok ide'**
  String get gameShortPrompt;

  /// No description provided for @gameWheelDesc.
  ///
  /// In id, this message translates to:
  /// **'Bingung mau makan apa? Biar roda yang pilih.'**
  String get gameWheelDesc;

  /// No description provided for @gameRpsDesc.
  ///
  /// In id, this message translates to:
  /// **'Adu hoki lawan Nyaw, skor dihitung.'**
  String get gameRpsDesc;

  /// No description provided for @gameMemory.
  ///
  /// In id, this message translates to:
  /// **'Memory kartu'**
  String get gameMemory;

  /// No description provided for @gameMemoryDesc.
  ///
  /// In id, this message translates to:
  /// **'Cocokkan pasangan pose Nyaw.'**
  String get gameMemoryDesc;

  /// No description provided for @gameMemorySub.
  ///
  /// In id, this message translates to:
  /// **'Cocokkan 6 pasang pose Nyaw.'**
  String get gameMemorySub;

  /// No description provided for @gameMemoryRecord.
  ///
  /// In id, this message translates to:
  /// **'Rekor {moves} langkah'**
  String gameMemoryRecord(int moves);

  /// No description provided for @gameMoves.
  ///
  /// In id, this message translates to:
  /// **'Langkah'**
  String get gameMoves;

  /// No description provided for @gamePairs.
  ///
  /// In id, this message translates to:
  /// **'Pasangan'**
  String get gamePairs;

  /// No description provided for @gameBest.
  ///
  /// In id, this message translates to:
  /// **'Rekor'**
  String get gameBest;

  /// No description provided for @gameMemoryDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai dalam {moves} langkah'**
  String gameMemoryDone(int moves);

  /// No description provided for @gameMemoryNewBest.
  ///
  /// In id, this message translates to:
  /// **'Rekor baru: {moves} langkah!'**
  String gameMemoryNewBest(int moves);

  /// No description provided for @gameMemoryBestLine.
  ///
  /// In id, this message translates to:
  /// **'Rekor terbaikmu {moves} langkah.'**
  String gameMemoryBestLine(int moves);

  /// No description provided for @gamePlayAgain.
  ///
  /// In id, this message translates to:
  /// **'Main lagi'**
  String get gamePlayAgain;

  /// No description provided for @gameReshuffle.
  ///
  /// In id, this message translates to:
  /// **'Acak ulang'**
  String get gameReshuffle;

  /// No description provided for @gameCardClosed.
  ///
  /// In id, this message translates to:
  /// **'Kartu tertutup {n}'**
  String gameCardClosed(int n);

  /// No description provided for @gameCardOpen.
  ///
  /// In id, this message translates to:
  /// **'Kartu terbuka'**
  String get gameCardOpen;

  /// No description provided for @gamePrompt.
  ///
  /// In id, this message translates to:
  /// **'Kocok pertanyaan'**
  String get gamePrompt;

  /// No description provided for @gamePromptDesc.
  ///
  /// In id, this message translates to:
  /// **'Bingung mau nulis apa? Ambil satu ide.'**
  String get gamePromptDesc;

  /// No description provided for @gamePromptLabel.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan untukmu'**
  String get gamePromptLabel;

  /// No description provided for @gamePromptShuffle.
  ///
  /// In id, this message translates to:
  /// **'Kocok lagi'**
  String get gamePromptShuffle;

  /// No description provided for @gamePromptWrite.
  ///
  /// In id, this message translates to:
  /// **'Tulis jawabannya'**
  String get gamePromptWrite;

  /// No description provided for @gamePromptNote.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan dipakai sebagai judul jurnal baru, yang bisa kamu ubah. Tidak ada yang tersimpan sebelum kamu menekan Simpan.'**
  String get gamePromptNote;

  /// No description provided for @gamePromptGratitude.
  ///
  /// In id, this message translates to:
  /// **'Syukur'**
  String get gamePromptGratitude;

  /// No description provided for @gamePromptReflection.
  ///
  /// In id, this message translates to:
  /// **'Refleksi'**
  String get gamePromptReflection;

  /// No description provided for @gamePromptRelax.
  ///
  /// In id, this message translates to:
  /// **'Santai'**
  String get gamePromptRelax;

  /// No description provided for @gamePromptDreams.
  ///
  /// In id, this message translates to:
  /// **'Mimpi'**
  String get gamePromptDreams;

  /// No description provided for @gamePromptGratitudeList.
  ///
  /// In id, this message translates to:
  /// **'Hal kecil apa yang bikin kamu senyum hari ini?|Siapa yang ingin kamu ucapkan terima kasih hari ini, dan kenapa?|Apa hal sederhana yang kamu syukuri minggu ini?|Makanan apa yang paling enak hari ini?|Siapa orang yang kehadirannya bikin harimu lebih ringan?|Apa yang tubuhmu bisa lakukan hari ini dan layak disyukuri?|Kejadian tak terduga apa yang ternyata menyenangkan hari ini?|Barang apa di sekitarmu yang diam-diam sangat membantu hidupmu?|Kebaikan kecil apa yang kamu terima dari orang lain baru-baru ini?|Tempat mana yang membuatmu merasa tenang, dan kenapa kamu bersyukur punya itu?|Apa satu hal dari pagi tadi yang berjalan lebih baik dari dugaanmu?|Siapa guru atau teman yang pelajarannya masih kamu bawa sampai sekarang?|Kenangan lama apa yang masih membuatmu hangat saat diingat?|Masalah apa yang dulu terasa berat, tapi sekarang sudah lewat?|Apa yang kamu punya sekarang yang dulu hanya angan-angan?|Suara, aroma, atau pemandangan apa yang paling kamu nikmati hari ini?|Kesempatan apa yang datang minggu ini dan ingin kamu hargai?|Apa kemudahan kecil yang sering kamu lupakan, seperti air bersih atau kasur empuk?|Siapa yang diam-diam mendukungmu tanpa kamu minta?|Apa yang kamu pelajari dari kesalahan terakhirmu dan layak disyukuri?|Apa bagian dari rutinitasmu yang sebenarnya kamu sukai?|Pujian atau kata baik apa yang terakhir kamu dengar?|Apa yang membuatmu merasa cukup hari ini?|Kalau harus menulis surat terima kasih untuk dirimu sendiri, apa isinya?'**
  String get gamePromptGratitudeList;

  /// No description provided for @gamePromptReflectionList.
  ///
  /// In id, this message translates to:
  /// **'Apa yang kamu pelajari hari ini?|Kalau diulang, apa yang ingin kamu lakukan beda hari ini?|Apa yang paling menguras energimu minggu ini?|Apa satu hal yang ingin kamu lepaskan?|Kapan terakhir kali kamu merasa benar-benar jadi dirimu sendiri?|Keputusan apa yang kamu tunda, dan apa yang membuatmu ragu?|Apa yang kamu hindari belakangan ini, dan kenapa?|Hal apa yang kamu lakukan hanya karena kebiasaan, bukan karena mau?|Apa yang sebenarnya kamu butuhkan sekarang, bukan sekadar inginkan?|Kata apa yang paling menggambarkan minggu ini, dan kenapa?|Kebiasaan kecil apa yang paling berpengaruh pada suasana hatimu?|Kapan kamu merasa paling bertenaga hari ini?|Percakapan apa yang masih terngiang di kepalamu?|Apa yang kamu sesali dan apa yang bisa kamu lakukan soal itu?|Batas apa yang perlu kamu tegaskan pada orang lain atau dirimu sendiri?|Apa yang membuatmu bangga bulan ini, sekecil apa pun?|Pekerjaan atau tugas apa yang terasa paling bermakna akhir-akhir ini?|Apa yang kamu cemaskan, dan seberapa besar kemungkinannya terjadi?|Kalau kamu menasihati dirimu setahun lalu, apa katamu?|Apa yang membuatmu merasa terburu-buru, dan apakah itu perlu?|Siapa yang perlu kamu hubungi atau mintai maaf?|Apa yang ingin kamu lakukan lebih sedikit mulai besok?|Pola apa yang kamu lihat saat uangmu terasa cepat habis?|Apa satu langkah kecil yang bisa kamu ambil minggu ini?'**
  String get gamePromptReflectionList;

  /// No description provided for @gamePromptRelaxList.
  ///
  /// In id, this message translates to:
  /// **'Kalau hari ini sebuah lagu, judulnya apa?|Ceritakan satu obrolan lucu hari ini.|Kalau besok libur, kamu mau ke mana?|Apa yang bikin kamu tertawa terakhir kali?|Kalau hari ini sebuah film, genre dan judulnya apa?|Camilan apa yang paling pas menemani hari ini?|Kalau kamu punya satu jam kosong tanpa gangguan, mau diapakan?|Hewan apa yang paling menggambarkan suasana hatimu sekarang?|Warna apa yang cocok untuk harimu, dan kenapa?|Kalau bisa makan siang bersama siapa pun, kamu pilih siapa?|Apa kebiasaan anehmu yang diam-diam kamu sukai?|Lagu apa yang akhir-akhir ini sering kamu putar ulang?|Kalau kamu punya kekuatan super kecil tapi berguna, apa itu?|Tempat jajan favoritmu apa, dan pesananmu biasanya apa?|Ceritakan hal paling absurd yang kamu lihat minggu ini.|Kalau Nyaw bisa menemanimu seharian, kalian akan ngapain?|Apa hal paling nyaman yang bisa kamu lakukan saat hujan?|Kalau hidupmu punya soundtrack, lagu pembukanya apa?|Apa tontonan atau bacaan yang ingin kamu selesaikan?|Kalau kamu buka kedai kecil, kamu jual apa?|Kalau hari ini bebas anggaran tapi hanya boleh beli satu hal, apa yang kamu pilih?|Apa permainan masa kecil yang paling kamu rindukan?|Kalau besok bisa tidur sampai siang, mimpi apa yang kamu harap?|Apa yang membuat akhir pekan terasa seperti akhir pekan bagimu?'**
  String get gamePromptRelaxList;

  /// No description provided for @gamePromptDreamsList.
  ///
  /// In id, this message translates to:
  /// **'Apa satu hal yang ingin kamu capai bulan ini?|Kalau uang bukan masalah, apa yang pertama kamu beli?|Kamu ingin jadi apa lima tahun lagi?|Apa kebiasaan baik yang ingin kamu mulai?|Keterampilan apa yang ingin kamu kuasai tahun ini?|Kota atau negara mana yang ingin kamu kunjungi, dan kenapa?|Seperti apa hari yang sempurna menurutmu, dari bangun sampai tidur?|Apa yang ingin kamu tabung, dan berapa lama kamu rela menunggu?|Kalau kamu bisa mengganti satu hal di hidupmu sekarang, apa itu?|Rumah seperti apa yang kamu impikan?|Proyek kecil apa yang ingin kamu mulai sebelum akhir tahun?|Siapa yang ingin kamu temui atau hubungi lagi?|Apa yang ingin kamu ajarkan pada orang lain suatu hari nanti?|Kalau gagal itu mustahil, apa yang akan kamu coba?|Pengalaman apa yang ingin kamu rasakan sekali seumur hidup?|Apa yang ingin kamu ingat tentang tahun ini?|Buku apa yang ingin kamu baca atau tulis?|Seperti apa pekerjaan idealmu dalam satu kalimat?|Apa satu ketakutan yang ingin kamu taklukkan?|Kebiasaan buruk apa yang ingin kamu ganti dengan yang lebih baik?|Apa tujuan keuanganmu yang paling dekat?|Hal apa yang ingin kamu lakukan bersama keluarga atau teman tahun ini?|Apa yang ingin kamu katakan pada dirimu lima tahun lagi?|Apa satu mimpi lama yang masih ingin kamu hidupkan?'**
  String get gamePromptDreamsList;

  /// No description provided for @updateCheckNotFound.
  ///
  /// In id, this message translates to:
  /// **'Rilis belum ditemukan di GitHub. Coba lagi nanti.'**
  String get updateCheckNotFound;

  /// No description provided for @updateCheckRateLimited.
  ///
  /// In id, this message translates to:
  /// **'Terlalu sering mengecek. Coba lagi beberapa menit lagi.'**
  String get updateCheckRateLimited;

  /// No description provided for @updateCheckServer.
  ///
  /// In id, this message translates to:
  /// **'Server GitHub sedang bermasalah. Coba lagi nanti.'**
  String get updateCheckServer;

  /// No description provided for @calPrevMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan sebelumnya'**
  String get calPrevMonth;

  /// No description provided for @calNextMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan berikutnya'**
  String get calNextMonth;

  /// No description provided for @calHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk tanggal untuk melihat transaksi hari itu.'**
  String get calHint;

  /// No description provided for @calShowAllDays.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan semua hari'**
  String get calShowAllDays;

  /// No description provided for @calOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get calOut;

  /// No description provided for @calIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get calIn;

  /// No description provided for @calDayEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada transaksi di tanggal ini.'**
  String get calDayEmpty;

  /// No description provided for @calRecord.
  ///
  /// In id, this message translates to:
  /// **'Catat'**
  String get calRecord;

  /// No description provided for @calNoData.
  ///
  /// In id, this message translates to:
  /// **'belum ada data'**
  String get calNoData;

  /// No description provided for @remSection.
  ///
  /// In id, this message translates to:
  /// **'PENGINGAT DARI CERITAMU'**
  String get remSection;

  /// No description provided for @remNone.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tanggal atau jam di ceritamu. Kalau kamu menyebut rencana, Nyaw menawarkan pengingat di sini.'**
  String get remNone;

  /// No description provided for @remDetected.
  ///
  /// In id, this message translates to:
  /// **'Terdeteksi acara'**
  String get remDetected;

  /// No description provided for @remWillRemind.
  ///
  /// In id, this message translates to:
  /// **'Akan diingatkan'**
  String get remWillRemind;

  /// No description provided for @remAllDay.
  ///
  /// In id, this message translates to:
  /// **'Sepanjang hari'**
  String get remAllDay;

  /// No description provided for @remTomorrow.
  ///
  /// In id, this message translates to:
  /// **'Besok'**
  String get remTomorrow;

  /// No description provided for @remDaysLeft.
  ///
  /// In id, this message translates to:
  /// **'{days} hari lagi'**
  String remDaysLeft(int days);

  /// No description provided for @remAmbiguous.
  ///
  /// In id, this message translates to:
  /// **'Jamnya belum jelas. Maksudmu yang mana?'**
  String get remAmbiguous;

  /// No description provided for @remMismatch.
  ///
  /// In id, this message translates to:
  /// **'{date} jatuh hari {actual}, bukan {said}. Nyaw memakai tanggalnya.'**
  String remMismatch(String date, String actual, String said);

  /// No description provided for @remAccept.
  ///
  /// In id, this message translates to:
  /// **'Ingatkan aku'**
  String get remAccept;

  /// No description provided for @remEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get remEdit;

  /// No description provided for @remDismiss.
  ///
  /// In id, this message translates to:
  /// **'Abaikan'**
  String get remDismiss;

  /// No description provided for @remActive.
  ///
  /// In id, this message translates to:
  /// **'Pengingat aktif · {lead}'**
  String remActive(String lead);

  /// No description provided for @remLeadAt.
  ///
  /// In id, this message translates to:
  /// **'saat acara'**
  String get remLeadAt;

  /// No description provided for @remLeadHour.
  ///
  /// In id, this message translates to:
  /// **'1 jam sebelum'**
  String get remLeadHour;

  /// No description provided for @remLeadDay.
  ///
  /// In id, this message translates to:
  /// **'1 hari sebelum'**
  String get remLeadDay;

  /// No description provided for @remLeadMorning.
  ///
  /// In id, this message translates to:
  /// **'pagi hari-H, 07.00'**
  String get remLeadMorning;

  /// No description provided for @remLeadMorningShort.
  ///
  /// In id, this message translates to:
  /// **'pagi hari-H'**
  String get remLeadMorningShort;

  /// No description provided for @remPrivacy.
  ///
  /// In id, this message translates to:
  /// **'Dikenali di HP-mu sendiri, tanpa internet.'**
  String get remPrivacy;

  /// No description provided for @remEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah pengingat'**
  String get remEditTitle;

  /// No description provided for @remEditSub.
  ///
  /// In id, this message translates to:
  /// **'Perbaiki kalau tebakan Nyaw kurang pas.'**
  String get remEditSub;

  /// No description provided for @remFieldTitle.
  ///
  /// In id, this message translates to:
  /// **'Judul acara'**
  String get remFieldTitle;

  /// No description provided for @remFieldDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get remFieldDate;

  /// No description provided for @remFieldTime.
  ///
  /// In id, this message translates to:
  /// **'Jam'**
  String get remFieldTime;

  /// No description provided for @remFieldLead.
  ///
  /// In id, this message translates to:
  /// **'Ingatkan'**
  String get remFieldLead;

  /// No description provided for @remSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan pengingat'**
  String get remSave;

  /// No description provided for @remDefaultTitle.
  ///
  /// In id, this message translates to:
  /// **'Acara'**
  String get remDefaultTitle;

  /// No description provided for @remPermTitle.
  ///
  /// In id, this message translates to:
  /// **'Izinkan notifikasi?'**
  String get remPermTitle;

  /// No description provided for @remPermBody.
  ///
  /// In id, this message translates to:
  /// **'Supaya Nyawtat bisa mengingatkanmu tepat waktu. Hanya ditanya sekali.'**
  String get remPermBody;

  /// No description provided for @remPermHint.
  ///
  /// In id, this message translates to:
  /// **'Tanpa izin, acara tetap tersimpan dan tampil di Hari Ini, tapi tidak ada notifikasi.'**
  String get remPermHint;

  /// No description provided for @remPermLater.
  ///
  /// In id, this message translates to:
  /// **'Nanti saja'**
  String get remPermLater;

  /// No description provided for @remPermAllow.
  ///
  /// In id, this message translates to:
  /// **'Izinkan'**
  String get remPermAllow;

  /// No description provided for @remUpcoming.
  ///
  /// In id, this message translates to:
  /// **'Acara mendatang'**
  String get remUpcoming;

  /// No description provided for @remDenied.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi belum diizinkan, jadi acara hanya tampil di daftar ini.'**
  String get remDenied;

  /// No description provided for @remAllowButton.
  ///
  /// In id, this message translates to:
  /// **'Izinkan notifikasi'**
  String get remAllowButton;

  /// No description provided for @remLeadLine.
  ///
  /// In id, this message translates to:
  /// **'Diingatkan {lead}'**
  String remLeadLine(String lead);

  /// No description provided for @remFrom.
  ///
  /// In id, this message translates to:
  /// **'Dari catatan {date}'**
  String remFrom(String date);

  /// No description provided for @remDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus pengingat'**
  String get remDelete;

  /// No description provided for @remClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get remClose;

  /// No description provided for @remNotifHour.
  ///
  /// In id, this message translates to:
  /// **'1 jam lagi'**
  String get remNotifHour;

  /// No description provided for @remNotifNow.
  ///
  /// In id, this message translates to:
  /// **'Sekarang'**
  String get remNotifNow;

  /// No description provided for @remCreated.
  ///
  /// In id, this message translates to:
  /// **'{count} pengingat dibuat'**
  String remCreated(int count);

  /// No description provided for @fbTitle.
  ///
  /// In id, this message translates to:
  /// **'Kirim masukan'**
  String get fbTitle;

  /// No description provided for @fbSub.
  ///
  /// In id, this message translates to:
  /// **'Lapor bug atau usul fitur'**
  String get fbSub;

  /// No description provided for @fbBug.
  ///
  /// In id, this message translates to:
  /// **'Lapor bug'**
  String get fbBug;

  /// No description provided for @fbFeature.
  ///
  /// In id, this message translates to:
  /// **'Usul fitur'**
  String get fbFeature;

  /// No description provided for @fbArea.
  ///
  /// In id, this message translates to:
  /// **'Bagian app'**
  String get fbArea;

  /// No description provided for @fbAreaReminders.
  ///
  /// In id, this message translates to:
  /// **'Pengingat'**
  String get fbAreaReminders;

  /// No description provided for @fbAreaBackup.
  ///
  /// In id, this message translates to:
  /// **'Backup & sync'**
  String get fbAreaBackup;

  /// No description provided for @fbAreaOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get fbAreaOther;

  /// No description provided for @fbBugTitle.
  ///
  /// In id, this message translates to:
  /// **'Apa yang bermasalah?'**
  String get fbBugTitle;

  /// No description provided for @fbBugTitleHint.
  ///
  /// In id, this message translates to:
  /// **'mis. Grafik laporan tidak muncul'**
  String get fbBugTitleHint;

  /// No description provided for @fbBugBody.
  ///
  /// In id, this message translates to:
  /// **'Ceritakan langkahnya'**
  String get fbBugBody;

  /// No description provided for @fbBugBodyHint.
  ///
  /// In id, this message translates to:
  /// **'Buka halaman apa, tekan apa, lalu apa yang terjadi'**
  String get fbBugBodyHint;

  /// No description provided for @fbFeatureTitle.
  ///
  /// In id, this message translates to:
  /// **'Fitur apa yang kamu mau?'**
  String get fbFeatureTitle;

  /// No description provided for @fbFeatureTitleHint.
  ///
  /// In id, this message translates to:
  /// **'mis. Widget ringkasan mingguan'**
  String get fbFeatureTitleHint;

  /// No description provided for @fbFeatureBody.
  ///
  /// In id, this message translates to:
  /// **'Kenapa berguna buatmu?'**
  String get fbFeatureBody;

  /// No description provided for @fbFeatureBodyHint.
  ///
  /// In id, this message translates to:
  /// **'Ceritakan kapan kamu butuh fitur ini'**
  String get fbFeatureBodyHint;

  /// No description provided for @fbTitleError.
  ///
  /// In id, this message translates to:
  /// **'Isi minimal 5 huruf.'**
  String get fbTitleError;

  /// No description provided for @fbBodyError.
  ///
  /// In id, this message translates to:
  /// **'Isi minimal 10 huruf.'**
  String get fbBodyError;

  /// No description provided for @fbSeverity.
  ///
  /// In id, this message translates to:
  /// **'Seberapa mengganggu?'**
  String get fbSeverity;

  /// No description provided for @fbSevLow.
  ///
  /// In id, this message translates to:
  /// **'Sedikit'**
  String get fbSevLow;

  /// No description provided for @fbSevMedium.
  ///
  /// In id, this message translates to:
  /// **'Cukup'**
  String get fbSevMedium;

  /// No description provided for @fbSevHigh.
  ///
  /// In id, this message translates to:
  /// **'Parah'**
  String get fbSevHigh;

  /// No description provided for @fbDevice.
  ///
  /// In id, this message translates to:
  /// **'Sertakan info perangkat'**
  String get fbDevice;

  /// No description provided for @fbDeviceSub.
  ///
  /// In id, this message translates to:
  /// **'Versi app, versi sistem, dan tipe perangkat'**
  String get fbDeviceSub;

  /// No description provided for @fbPrivacy.
  ///
  /// In id, this message translates to:
  /// **'Dikirim dari email kamu, jadi alamatmu terlihat oleh pembuat Nyawtat. Jurnal dan data keuanganmu tidak ikut. Jangan tulis nominal atau PIN di sini.'**
  String get fbPrivacy;

  /// No description provided for @fbOpenMail.
  ///
  /// In id, this message translates to:
  /// **'Buka aplikasi email'**
  String get fbOpenMail;

  /// No description provided for @fbPreview.
  ///
  /// In id, this message translates to:
  /// **'Lihat yang akan dikirim'**
  String get fbPreview;

  /// No description provided for @fbPreviewTitle.
  ///
  /// In id, this message translates to:
  /// **'Yang akan dikirim'**
  String get fbPreviewTitle;

  /// No description provided for @fbNoTitle.
  ///
  /// In id, this message translates to:
  /// **'(judul belum diisi)'**
  String get fbNoTitle;

  /// No description provided for @fbNoBody.
  ///
  /// In id, this message translates to:
  /// **'(cerita belum diisi)'**
  String get fbNoBody;

  /// No description provided for @fbPreviewSub.
  ///
  /// In id, this message translates to:
  /// **'Hanya teks ini. Masih bisa diubah di aplikasi email.'**
  String get fbPreviewSub;

  /// No description provided for @fbTo.
  ///
  /// In id, this message translates to:
  /// **'Ke'**
  String get fbTo;

  /// No description provided for @fbSubject.
  ///
  /// In id, this message translates to:
  /// **'Subjek'**
  String get fbSubject;

  /// No description provided for @fbClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get fbClose;

  /// No description provided for @fbNoMail.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi email tidak ditemukan'**
  String get fbNoMail;

  /// No description provided for @fbNoMailSub.
  ///
  /// In id, this message translates to:
  /// **'Salin teksnya, lalu kirim dari email mana pun ke alamat ini.'**
  String get fbNoMailSub;

  /// No description provided for @fbCopyAddress.
  ///
  /// In id, this message translates to:
  /// **'Salin alamat'**
  String get fbCopyAddress;

  /// No description provided for @fbCopyText.
  ///
  /// In id, this message translates to:
  /// **'Salin teks'**
  String get fbCopyText;

  /// No description provided for @fbCopied.
  ///
  /// In id, this message translates to:
  /// **'Tersalin'**
  String get fbCopied;

  /// No description provided for @fbDoneTitle.
  ///
  /// In id, this message translates to:
  /// **'Sudah tekan kirim di email?'**
  String get fbDoneTitle;

  /// No description provided for @fbDoneBody.
  ///
  /// In id, this message translates to:
  /// **'Kalau sudah, makasih ya! Kalau belum, tulisanmu masih ada di sini.'**
  String get fbDoneBody;

  /// No description provided for @fbDoneSent.
  ///
  /// In id, this message translates to:
  /// **'Sudah dikirim'**
  String get fbDoneSent;

  /// No description provided for @fbDoneAgain.
  ///
  /// In id, this message translates to:
  /// **'Buka email lagi'**
  String get fbDoneAgain;

  /// No description provided for @fbDoneEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah tulisan'**
  String get fbDoneEdit;

  /// No description provided for @fbDiscardTitle.
  ///
  /// In id, this message translates to:
  /// **'Buang masukan ini?'**
  String get fbDiscardTitle;

  /// No description provided for @fbDiscardBody.
  ///
  /// In id, this message translates to:
  /// **'Tulisanmu belum dikirim dan akan hilang.'**
  String get fbDiscardBody;

  /// No description provided for @fbDiscard.
  ///
  /// In id, this message translates to:
  /// **'Buang'**
  String get fbDiscard;

  /// No description provided for @fbKeep.
  ///
  /// In id, this message translates to:
  /// **'Lanjut menulis'**
  String get fbKeep;

  /// No description provided for @fbMailArea.
  ///
  /// In id, this message translates to:
  /// **'Bagian: {area}'**
  String fbMailArea(String area);

  /// No description provided for @fbMailSeverity.
  ///
  /// In id, this message translates to:
  /// **'Mengganggu: {level}'**
  String fbMailSeverity(String level);

  /// No description provided for @planTitle.
  ///
  /// In id, this message translates to:
  /// **'Rencana harian'**
  String get planTitle;

  /// No description provided for @planTomorrow.
  ///
  /// In id, this message translates to:
  /// **'Besok'**
  String get planTomorrow;

  /// No description provided for @planTodayTitle.
  ///
  /// In id, this message translates to:
  /// **'Rencana hari ini'**
  String get planTodayTitle;

  /// No description provided for @planSummary.
  ///
  /// In id, this message translates to:
  /// **'{done} dari {total} selesai'**
  String planSummary(int done, int total);

  /// No description provided for @planNone.
  ///
  /// In id, this message translates to:
  /// **'Belum ada rencana'**
  String get planNone;

  /// No description provided for @planAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get planAll;

  /// No description provided for @planMore.
  ///
  /// In id, this message translates to:
  /// **'+{count} lainnya'**
  String planMore(int count);

  /// No description provided for @planAllDone.
  ///
  /// In id, this message translates to:
  /// **'Semua rencana hari ini selesai. Keren!'**
  String get planAllDone;

  /// No description provided for @planPercent.
  ///
  /// In id, this message translates to:
  /// **'{percent} persen selesai'**
  String planPercent(int percent);

  /// No description provided for @planTomorrowAsk.
  ///
  /// In id, this message translates to:
  /// **'Mau ngapain besok?'**
  String get planTomorrowAsk;

  /// No description provided for @planTomorrowTitle.
  ///
  /// In id, this message translates to:
  /// **'Rencana besok'**
  String get planTomorrowTitle;

  /// No description provided for @planTomorrowNone.
  ///
  /// In id, this message translates to:
  /// **'Belum ada rencana untuk besok'**
  String get planTomorrowNone;

  /// No description provided for @planTomorrowCount.
  ///
  /// In id, this message translates to:
  /// **'{count} rencana · {day}'**
  String planTomorrowCount(int count, String day);

  /// No description provided for @planHint.
  ///
  /// In id, this message translates to:
  /// **'mis. Olahraga pagi'**
  String get planHint;

  /// No description provided for @planAddToday.
  ///
  /// In id, this message translates to:
  /// **'Tambah rencana hari ini'**
  String get planAddToday;

  /// No description provided for @planAddTomorrow.
  ///
  /// In id, this message translates to:
  /// **'Tambah rencana besok'**
  String get planAddTomorrow;

  /// No description provided for @planLeft.
  ///
  /// In id, this message translates to:
  /// **'{count} rencana sebelumnya belum selesai'**
  String planLeft(int count);

  /// No description provided for @planLeftKeep.
  ///
  /// In id, this message translates to:
  /// **'Biarkan'**
  String get planLeftKeep;

  /// No description provided for @planMoveToday.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan ke hari ini'**
  String get planMoveToday;

  /// No description provided for @planMoveTomorrow.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan ke besok'**
  String get planMoveTomorrow;

  /// No description provided for @planCount.
  ///
  /// In id, this message translates to:
  /// **'{count} rencana'**
  String planCount(int count);

  /// No description provided for @planDoneCount.
  ///
  /// In id, this message translates to:
  /// **'{done}/{total} selesai'**
  String planDoneCount(int done, int total);

  /// No description provided for @planEmptyToday.
  ///
  /// In id, this message translates to:
  /// **'Belum ada rencana untuk hari ini.'**
  String get planEmptyToday;

  /// No description provided for @planEmptyTomorrow.
  ///
  /// In id, this message translates to:
  /// **'Tulis hal yang ingin kamu lakukan besok. Besok daftarnya muncul di Hari Ini.'**
  String get planEmptyTomorrow;

  /// No description provided for @planWeek.
  ///
  /// In id, this message translates to:
  /// **'Progres 7 hari'**
  String get planWeek;

  /// No description provided for @planWeekDone.
  ///
  /// In id, this message translates to:
  /// **'{count} hari tuntas'**
  String planWeekDone(int count);

  /// No description provided for @planEdit.
  ///
  /// In id, this message translates to:
  /// **'Atur rencana'**
  String get planEdit;

  /// No description provided for @planField.
  ///
  /// In id, this message translates to:
  /// **'Isi rencana'**
  String get planField;

  /// No description provided for @planMenu.
  ///
  /// In id, this message translates to:
  /// **'Atur {title}'**
  String planMenu(String title);

  /// No description provided for @planCard.
  ///
  /// In id, this message translates to:
  /// **'Rencana'**
  String get planCard;

  /// No description provided for @planCardEmpty.
  ///
  /// In id, this message translates to:
  /// **'Mau ngapain hari ini atau besok? Tulis satu hal kecil dulu.'**
  String get planCardEmpty;

  /// No description provided for @planCreate.
  ///
  /// In id, this message translates to:
  /// **'Buat rencana'**
  String get planCreate;

  /// No description provided for @planWhen.
  ///
  /// In id, this message translates to:
  /// **'Untuk kapan?'**
  String get planWhen;

  /// No description provided for @planTodayAsk.
  ///
  /// In id, this message translates to:
  /// **'Mau ngapain hari ini?'**
  String get planTodayAsk;

  /// No description provided for @planAddToList.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan ke daftar'**
  String get planAddToList;

  /// No description provided for @planUndo.
  ///
  /// In id, this message translates to:
  /// **'Batalkan {title}'**
  String planUndo(String title);

  /// No description provided for @planDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get planDone;

  /// No description provided for @planSwipeTomorrow.
  ///
  /// In id, this message translates to:
  /// **'Geser: besok'**
  String get planSwipeTomorrow;

  /// No description provided for @planSwipeToday.
  ///
  /// In id, this message translates to:
  /// **'Geser: hari ini'**
  String get planSwipeToday;

  /// No description provided for @planSeeToday.
  ///
  /// In id, this message translates to:
  /// **'Lihat rencana hari ini'**
  String get planSeeToday;

  /// No description provided for @planSeeTomorrow.
  ///
  /// In id, this message translates to:
  /// **'Lihat rencana besok'**
  String get planSeeTomorrow;

  /// No description provided for @xlSheetSummary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan'**
  String get xlSheetSummary;

  /// No description provided for @xlTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Nyawtat'**
  String get xlTitle;

  /// No description provided for @xlAsOf.
  ///
  /// In id, this message translates to:
  /// **'Data sampai'**
  String get xlAsOf;

  /// No description provided for @xlPickMonth.
  ///
  /// In id, this message translates to:
  /// **'Pilih bulan'**
  String get xlPickMonth;

  /// No description provided for @xlPickMonthHint.
  ///
  /// In id, this message translates to:
  /// **'‹ ubah lewat dropdown'**
  String get xlPickMonthHint;

  /// No description provided for @xlSelectedMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan dipilih'**
  String get xlSelectedMonth;

  /// No description provided for @xlValue.
  ///
  /// In id, this message translates to:
  /// **'Nilai'**
  String get xlValue;

  /// No description provided for @xlNet.
  ///
  /// In id, this message translates to:
  /// **'Selisih'**
  String get xlNet;

  /// No description provided for @xlAvgPerDay.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata pengeluaran per hari'**
  String get xlAvgPerDay;

  /// No description provided for @xlTxCount.
  ///
  /// In id, this message translates to:
  /// **'Jumlah transaksi'**
  String get xlTxCount;

  /// No description provided for @xlTotalBalance.
  ///
  /// In id, this message translates to:
  /// **'Total saldo dompet'**
  String get xlTotalBalance;

  /// No description provided for @xlPerMonth.
  ///
  /// In id, this message translates to:
  /// **'Per bulan'**
  String get xlPerMonth;

  /// No description provided for @xlByCategory.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran per kategori'**
  String get xlByCategory;

  /// No description provided for @xlShare.
  ///
  /// In id, this message translates to:
  /// **'Porsi'**
  String get xlShare;

  /// No description provided for @xlOthers.
  ///
  /// In id, this message translates to:
  /// **'Lainnya (gabungan)'**
  String get xlOthers;

  /// No description provided for @xlMoodOfMonth.
  ///
  /// In id, this message translates to:
  /// **'Mood jurnal (bulan dipilih)'**
  String get xlMoodOfMonth;

  /// No description provided for @xlEntryCount.
  ///
  /// In id, this message translates to:
  /// **'Jumlah entri'**
  String get xlEntryCount;

  /// No description provided for @xlFilterTotal.
  ///
  /// In id, this message translates to:
  /// **'Total mengikuti filter (Nominal = masuk − keluar, transfer tidak dihitung)'**
  String get xlFilterTotal;

  /// No description provided for @xlIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get xlIn;

  /// No description provided for @xlOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get xlOut;

  /// No description provided for @xlMainCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori utama'**
  String get xlMainCategory;

  /// No description provided for @xlChange.
  ///
  /// In id, this message translates to:
  /// **'Perubahan'**
  String get xlChange;

  /// No description provided for @xlBalanceBefore.
  ///
  /// In id, this message translates to:
  /// **'Saldo sebelum periode'**
  String get xlBalanceBefore;

  /// No description provided for @xlBalanceEnd.
  ///
  /// In id, this message translates to:
  /// **'Saldo akhir periode'**
  String get xlBalanceEnd;

  /// No description provided for @xlTotal.
  ///
  /// In id, this message translates to:
  /// **'Total'**
  String get xlTotal;

  /// No description provided for @xlBudgetMonth.
  ///
  /// In id, this message translates to:
  /// **'Budget bulan'**
  String get xlBudgetMonth;

  /// No description provided for @xlUsedPercent.
  ///
  /// In id, this message translates to:
  /// **'Terpakai %'**
  String get xlUsedPercent;

  /// No description provided for @xlChartCategory.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran bulan dipilih'**
  String get xlChartCategory;

  /// No description provided for @xlChartMonthly.
  ///
  /// In id, this message translates to:
  /// **'Pemasukan dan pengeluaran per bulan'**
  String get xlChartMonthly;

  /// No description provided for @xlChartMood.
  ///
  /// In id, this message translates to:
  /// **'Mood jurnal'**
  String get xlChartMood;

  /// No description provided for @xlChartWallet.
  ///
  /// In id, this message translates to:
  /// **'Saldo per dompet'**
  String get xlChartWallet;

  /// No description provided for @xlChartBudget.
  ///
  /// In id, this message translates to:
  /// **'Batas dan terpakai'**
  String get xlChartBudget;

  /// No description provided for @xlMillion.
  ///
  /// In id, this message translates to:
  /// **'jt'**
  String get xlMillion;

  /// No description provided for @xlLimit.
  ///
  /// In id, this message translates to:
  /// **'Batas'**
  String get xlLimit;

  /// No description provided for @moreCount.
  ///
  /// In id, this message translates to:
  /// **'+{count} lagi'**
  String moreCount(int count);

  /// No description provided for @noteEditAction.
  ///
  /// In id, this message translates to:
  /// **'Edit catatan'**
  String get noteEditAction;

  /// No description provided for @noteKeyboard.
  ///
  /// In id, this message translates to:
  /// **'Ketik'**
  String get noteKeyboard;

  /// No description provided for @noteToolMoney.
  ///
  /// In id, this message translates to:
  /// **'Uang'**
  String get noteToolMoney;

  /// No description provided for @noteToolPhoto.
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get noteToolPhoto;

  /// No description provided for @noteToolRecord.
  ///
  /// In id, this message translates to:
  /// **'Rekam'**
  String get noteToolRecord;

  /// No description provided for @noteToolRecordAgain.
  ///
  /// In id, this message translates to:
  /// **'Ulang'**
  String get noteToolRecordAgain;

  /// No description provided for @noteToolDictate.
  ///
  /// In id, this message translates to:
  /// **'Dikte'**
  String get noteToolDictate;

  /// No description provided for @noteToolTag.
  ///
  /// In id, this message translates to:
  /// **'Tag'**
  String get noteToolTag;

  /// No description provided for @noteAddTime.
  ///
  /// In id, this message translates to:
  /// **'+ Jam'**
  String get noteAddTime;

  /// No description provided for @noteMoodAsk.
  ///
  /// In id, this message translates to:
  /// **'Bagaimana perasaanmu?'**
  String get noteMoodAsk;

  /// No description provided for @noteMoodUndo.
  ///
  /// In id, this message translates to:
  /// **'Ketuk lagi untuk membatalkan pilihan.'**
  String get noteMoodUndo;

  /// No description provided for @noteTagHint.
  ///
  /// In id, this message translates to:
  /// **'mis. teman, kerja'**
  String get noteTagHint;

  /// No description provided for @noteTagLabel.
  ///
  /// In id, this message translates to:
  /// **'Tag (pisahkan dengan koma)'**
  String get noteTagLabel;

  /// No description provided for @noteTagEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tag.'**
  String get noteTagEmpty;

  /// No description provided for @noteTagRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus tag {tag}'**
  String noteTagRemove(String tag);

  /// No description provided for @notePhotoLabel.
  ///
  /// In id, this message translates to:
  /// **'Lihat foto {n}'**
  String notePhotoLabel(int n);

  /// No description provided for @notePhotoRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus foto'**
  String get notePhotoRemove;

  /// No description provided for @notePhotoMax.
  ///
  /// In id, this message translates to:
  /// **'Maksimal 10 gambar'**
  String get notePhotoMax;

  /// No description provided for @noteDiscardTitle.
  ///
  /// In id, this message translates to:
  /// **'Simpan catatan ini?'**
  String get noteDiscardTitle;

  /// No description provided for @noteDiscardBody.
  ///
  /// In id, this message translates to:
  /// **'Ada tulisan yang belum disimpan.'**
  String get noteDiscardBody;

  /// No description provided for @noteKeepWriting.
  ///
  /// In id, this message translates to:
  /// **'Lanjut menulis'**
  String get noteKeepWriting;

  /// No description provided for @noteDiscard.
  ///
  /// In id, this message translates to:
  /// **'Buang'**
  String get noteDiscard;

  /// No description provided for @noteTxPanel.
  ///
  /// In id, this message translates to:
  /// **'Transaksi dari catatan'**
  String get noteTxPanel;

  /// No description provided for @noteTxEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tulis nominal di ceritamu, misalnya “kopi 25rb pakai GoPay”. Nyaw menawarkannya jadi transaksi, jadi tidak perlu dicatat dua kali.'**
  String get noteTxEmpty;

  /// No description provided for @noteTxRecord.
  ///
  /// In id, this message translates to:
  /// **'Catat'**
  String get noteTxRecord;

  /// No description provided for @noteTxRecordAll.
  ///
  /// In id, this message translates to:
  /// **'Catat semua'**
  String get noteTxRecordAll;

  /// No description provided for @noteTxRecorded.
  ///
  /// In id, this message translates to:
  /// **'Dicatat'**
  String get noteTxRecorded;

  /// No description provided for @noteTxExists.
  ///
  /// In id, this message translates to:
  /// **'Sudah ada'**
  String get noteTxExists;

  /// No description provided for @noteTxDismiss.
  ///
  /// In id, this message translates to:
  /// **'Jangan catat'**
  String get noteTxDismiss;

  /// No description provided for @noteTxCount.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi'**
  String noteTxCount(int count);

  /// No description provided for @noteTxSaved.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi dicatat'**
  String noteTxSaved(int count);

  /// No description provided for @noteTxNew.
  ///
  /// In id, this message translates to:
  /// **'Baru'**
  String get noteTxNew;

  /// No description provided for @noteTxWithSave.
  ///
  /// In id, this message translates to:
  /// **'ikut Simpan'**
  String get noteTxWithSave;

  /// No description provided for @noteTxAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah transaksi'**
  String get noteTxAdd;

  /// No description provided for @noteTxEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah transaksi'**
  String get noteTxEdit;

  /// No description provided for @noteTxWhen.
  ///
  /// In id, this message translates to:
  /// **'Tanggal dan jam ikut catatan ini. Dicatat saat catatan disimpan.'**
  String get noteTxWhen;

  /// No description provided for @noteTxNone.
  ///
  /// In id, this message translates to:
  /// **'Belum ada'**
  String get noteTxNone;

  /// No description provided for @noteTxReceipt.
  ///
  /// In id, this message translates to:
  /// **'Nota belanja (opsional)'**
  String get noteTxReceipt;

  /// No description provided for @noteTxReceiptFromNote.
  ///
  /// In id, this message translates to:
  /// **'Pakai foto dari catatan ini'**
  String get noteTxReceiptFromNote;

  /// No description provided for @noteTxPhotoN.
  ///
  /// In id, this message translates to:
  /// **'Foto {n}'**
  String noteTxPhotoN(int n);

  /// No description provided for @noteTxPhotoFree.
  ///
  /// In id, this message translates to:
  /// **'Belum dipakai'**
  String get noteTxPhotoFree;

  /// No description provided for @noteTxPhotoUsed.
  ///
  /// In id, this message translates to:
  /// **'Dipakai {name}'**
  String noteTxPhotoUsed(String name);

  /// No description provided for @noteTxPhotoPick.
  ///
  /// In id, this message translates to:
  /// **'Pakai foto {n} sebagai nota'**
  String noteTxPhotoPick(int n);

  /// No description provided for @noteTxCamera.
  ///
  /// In id, this message translates to:
  /// **'Kamera'**
  String get noteTxCamera;

  /// No description provided for @noteTxGallery.
  ///
  /// In id, this message translates to:
  /// **'Galeri'**
  String get noteTxGallery;

  /// No description provided for @noteTxReceiptFromPhoto.
  ///
  /// In id, this message translates to:
  /// **'Foto {n} dari catatan ini. Foto tetap ada di catatan.'**
  String noteTxReceiptFromPhoto(int n);

  /// No description provided for @noteTxReceiptOwn.
  ///
  /// In id, this message translates to:
  /// **'Hanya tersimpan di transaksi.'**
  String get noteTxReceiptOwn;

  /// No description provided for @noteTxReceiptView.
  ///
  /// In id, this message translates to:
  /// **'Lihat nota'**
  String get noteTxReceiptView;

  /// No description provided for @noteTxReceiptRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus nota'**
  String get noteTxReceiptRemove;

  /// No description provided for @noteTxReceiptTag.
  ///
  /// In id, this message translates to:
  /// **'nota foto {n}'**
  String noteTxReceiptTag(int n);

  /// No description provided for @noteTxReceiptAny.
  ///
  /// In id, this message translates to:
  /// **'ada nota'**
  String get noteTxReceiptAny;

  /// No description provided for @noteNoWallet.
  ///
  /// In id, this message translates to:
  /// **'Buat dompet dulu di Keuangan untuk mencatat transaksi.'**
  String get noteNoWallet;

  /// No description provided for @payCycleLine.
  ///
  /// In id, this message translates to:
  /// **'Siklus gajian {range}'**
  String payCycleLine(String range);

  /// No description provided for @allowanceTitle.
  ///
  /// In id, this message translates to:
  /// **'Jatah aman hari ini'**
  String get allowanceTitle;

  /// No description provided for @allowanceSet.
  ///
  /// In id, this message translates to:
  /// **'Atur'**
  String get allowanceSet;

  /// No description provided for @allowanceSafe.
  ///
  /// In id, this message translates to:
  /// **'Aman'**
  String get allowanceSafe;

  /// No description provided for @allowanceNear.
  ///
  /// In id, this message translates to:
  /// **'Hampir habis'**
  String get allowanceNear;

  /// No description provided for @allowanceOver.
  ///
  /// In id, this message translates to:
  /// **'Lewat jatah'**
  String get allowanceOver;

  /// No description provided for @allowanceSpentToday.
  ///
  /// In id, this message translates to:
  /// **'Terpakai hari ini {amount}'**
  String allowanceSpentToday(String amount);

  /// No description provided for @allowanceLeft.
  ///
  /// In id, this message translates to:
  /// **'Sisa jatah hari ini {left}. Kalau tidak dipakai, jatah besok jadi {tomorrow}.'**
  String allowanceLeft(String left, String tomorrow);

  /// No description provided for @allowanceOverLine.
  ///
  /// In id, this message translates to:
  /// **'Lewat {amount} dari jatah. Jatah besok turun jadi {tomorrow}.'**
  String allowanceOverLine(String amount, String tomorrow);

  /// No description provided for @allowanceLastDay.
  ///
  /// In id, this message translates to:
  /// **'Sisa jatah hari ini {left}. Besok gajian, siklus baru dimulai.'**
  String allowanceLastDay(String left);

  /// No description provided for @allowanceLastDayOver.
  ///
  /// In id, this message translates to:
  /// **'Lewat {amount} dari jatah. Besok gajian, siklus baru dimulai.'**
  String allowanceLastDayOver(String amount);

  /// No description provided for @allowanceRemaining.
  ///
  /// In id, this message translates to:
  /// **'Sisa target {amount} untuk {days} hari sampai gajian {date}.'**
  String allowanceRemaining(String amount, int days, String date);

  /// No description provided for @allowanceTrack.
  ///
  /// In id, this message translates to:
  /// **'Terpakai {pct} persen dari jatah hari ini'**
  String allowanceTrack(int pct);

  /// No description provided for @allowanceEmpty.
  ///
  /// In id, this message translates to:
  /// **'Atur target per siklus gajian untuk melihat berapa yang aman dibelanjakan tiap hari.'**
  String get allowanceEmpty;

  /// No description provided for @budgetTargetTitle.
  ///
  /// In id, this message translates to:
  /// **'Target budget'**
  String get budgetTargetTitle;

  /// No description provided for @periodWeekly.
  ///
  /// In id, this message translates to:
  /// **'Mingguan'**
  String get periodWeekly;

  /// No description provided for @periodMonthly.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get periodMonthly;

  /// No description provided for @budgetOfTarget.
  ///
  /// In id, this message translates to:
  /// **'dari {amount}'**
  String budgetOfTarget(String amount);

  /// No description provided for @budgetNoTarget.
  ///
  /// In id, this message translates to:
  /// **'belum ada target'**
  String get budgetNoTarget;

  /// No description provided for @budgetLeftLine.
  ///
  /// In id, this message translates to:
  /// **'Sisa: {amount}'**
  String budgetLeftLine(String amount);

  /// No description provided for @budgetOverLine.
  ///
  /// In id, this message translates to:
  /// **'Lewat target {amount}'**
  String budgetOverLine(String amount);

  /// No description provided for @budgetNear.
  ///
  /// In id, this message translates to:
  /// **'Mendekati batas'**
  String get budgetNear;

  /// No description provided for @budgetExceeded.
  ///
  /// In id, this message translates to:
  /// **'Target terlampaui'**
  String get budgetExceeded;

  /// No description provided for @budgetSetHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk \"Atur\" untuk menetapkan target.'**
  String get budgetSetHint;

  /// No description provided for @budgetSheetSub.
  ///
  /// In id, this message translates to:
  /// **'Target bulanan dan jatah aman per hari mengikuti siklus gajian.'**
  String get budgetSheetSub;

  /// No description provided for @targetWeekly.
  ///
  /// In id, this message translates to:
  /// **'Target mingguan'**
  String get targetWeekly;

  /// No description provided for @targetMonthly.
  ///
  /// In id, this message translates to:
  /// **'Target bulanan (per siklus gajian)'**
  String get targetMonthly;

  /// No description provided for @payday.
  ///
  /// In id, this message translates to:
  /// **'Tanggal gajian'**
  String get payday;

  /// No description provided for @paydayEarlier.
  ///
  /// In id, this message translates to:
  /// **'Kurangi tanggal gajian'**
  String get paydayEarlier;

  /// No description provided for @paydayLater.
  ///
  /// In id, this message translates to:
  /// **'Tambah tanggal gajian'**
  String get paydayLater;

  /// No description provided for @paydayThisCycle.
  ///
  /// In id, this message translates to:
  /// **'Siklus ini'**
  String get paydayThisCycle;

  /// No description provided for @paydayNote.
  ///
  /// In id, this message translates to:
  /// **'Tanggal 1 = bulan kalender. Kalau tanggalnya tidak ada di bulan itu, dipakai hari terakhir bulan.'**
  String get paydayNote;

  /// No description provided for @splitHelper.
  ///
  /// In id, this message translates to:
  /// **'Bantu hitung 50/30/20'**
  String get splitHelper;

  /// No description provided for @splitHelperSub.
  ///
  /// In id, this message translates to:
  /// **'Dari gaji bersih per bulan'**
  String get splitHelperSub;

  /// No description provided for @salary.
  ///
  /// In id, this message translates to:
  /// **'Gaji bersih'**
  String get salary;

  /// No description provided for @splitNeeds.
  ///
  /// In id, this message translates to:
  /// **'Kebutuhan 50%'**
  String get splitNeeds;

  /// No description provided for @splitWants.
  ///
  /// In id, this message translates to:
  /// **'Keinginan 30%'**
  String get splitWants;

  /// No description provided for @splitSave.
  ///
  /// In id, this message translates to:
  /// **'Tabungan 20% (tidak dibelanjakan)'**
  String get splitSave;

  /// No description provided for @splitUse.
  ///
  /// In id, this message translates to:
  /// **'Pakai {amount} sebagai target bulanan'**
  String splitUse(String amount);

  /// No description provided for @cardBalanceLabel.
  ///
  /// In id, this message translates to:
  /// **'Saldo'**
  String get cardBalanceLabel;

  /// No description provided for @cardTapHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk kartu untuk melihat aktivitasnya'**
  String get cardTapHint;

  /// No description provided for @walletManageOrder.
  ///
  /// In id, this message translates to:
  /// **'Atur urutan & arsip'**
  String get walletManageOrder;

  /// No description provided for @seeAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get seeAll;

  /// No description provided for @walletActivity.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas {name}'**
  String walletActivity(String name);

  /// No description provided for @walletOpenActivity.
  ///
  /// In id, this message translates to:
  /// **'Buka aktivitas {name}'**
  String walletOpenActivity(String name);

  /// No description provided for @walletCloseActivity.
  ///
  /// In id, this message translates to:
  /// **'Tutup aktivitas {name}'**
  String walletCloseActivity(String name);

  /// No description provided for @walletActLook.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get walletActLook;

  /// No description provided for @walletRecentTx.
  ///
  /// In id, this message translates to:
  /// **'TRANSAKSI TERAKHIR'**
  String get walletRecentTx;

  /// No description provided for @walletNoTx.
  ///
  /// In id, this message translates to:
  /// **'Belum ada transaksi di dompet ini.'**
  String get walletNoTx;

  /// No description provided for @coverTitle.
  ///
  /// In id, this message translates to:
  /// **'Tampilan kartu'**
  String get coverTitle;

  /// No description provided for @coverWalletLine.
  ///
  /// In id, this message translates to:
  /// **'Dompet {name}'**
  String coverWalletLine(String name);

  /// No description provided for @coverStyle.
  ///
  /// In id, this message translates to:
  /// **'Gaya kartu'**
  String get coverStyle;

  /// No description provided for @coverColor.
  ///
  /// In id, this message translates to:
  /// **'Warna'**
  String get coverColor;

  /// No description provided for @coverGradient.
  ///
  /// In id, this message translates to:
  /// **'Gradien'**
  String get coverGradient;

  /// No description provided for @coverImage.
  ///
  /// In id, this message translates to:
  /// **'Gambar'**
  String get coverImage;

  /// No description provided for @coverPickPhoto.
  ///
  /// In id, this message translates to:
  /// **'Pakai foto kartu sendiri'**
  String get coverPickPhoto;

  /// No description provided for @coverReplacePhoto.
  ///
  /// In id, this message translates to:
  /// **'Ganti foto kartu'**
  String get coverReplacePhoto;

  /// No description provided for @coverOrSample.
  ///
  /// In id, this message translates to:
  /// **'Atau pakai contoh:'**
  String get coverOrSample;

  /// No description provided for @coverAdjust.
  ///
  /// In id, this message translates to:
  /// **'Sesuaikan foto'**
  String get coverAdjust;

  /// No description provided for @coverZoom.
  ///
  /// In id, this message translates to:
  /// **'Perbesar'**
  String get coverZoom;

  /// No description provided for @coverPosition.
  ///
  /// In id, this message translates to:
  /// **'Geser atas–bawah'**
  String get coverPosition;

  /// No description provided for @coverRemovePhoto.
  ///
  /// In id, this message translates to:
  /// **'Hapus foto'**
  String get coverRemovePhoto;

  /// No description provided for @coverTextTitle.
  ///
  /// In id, this message translates to:
  /// **'Teks di atas kartu'**
  String get coverTextTitle;

  /// No description provided for @coverTextFull.
  ///
  /// In id, this message translates to:
  /// **'Nama + saldo'**
  String get coverTextFull;

  /// No description provided for @coverTextBalance.
  ///
  /// In id, this message translates to:
  /// **'Saldo saja'**
  String get coverTextBalance;

  /// No description provided for @coverTextNone.
  ///
  /// In id, this message translates to:
  /// **'Tanpa teks'**
  String get coverTextNone;

  /// No description provided for @coverTextHint.
  ///
  /// In id, this message translates to:
  /// **'Pakai \"Saldo saja\" kalau foto kartu sudah memuat logo bank.'**
  String get coverTextHint;

  /// No description provided for @coverBlur.
  ///
  /// In id, this message translates to:
  /// **'Samarkan nomor kartu'**
  String get coverBlur;

  /// No description provided for @coverBlurSub.
  ///
  /// In id, this message translates to:
  /// **'Tutup baris nomor dengan efek buram'**
  String get coverBlurSub;

  /// No description provided for @coverBlurPos.
  ///
  /// In id, this message translates to:
  /// **'Posisi samaran'**
  String get coverBlurPos;

  /// No description provided for @coverHideBalance.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan saldo di kartu'**
  String get coverHideBalance;

  /// No description provided for @coverHideBalanceSub.
  ///
  /// In id, this message translates to:
  /// **'Saldo diganti titik di kartu ini'**
  String get coverHideBalanceSub;

  /// No description provided for @coverPrivacy.
  ///
  /// In id, this message translates to:
  /// **'Foto bagian depan kartu saja, jangan bagian belakang (ada CVV). Foto diproses dan disimpan di HP ini saja, tidak ikut sinkron atau backup. Di HP lain, kartu memakai desain atau warna yang kamu pilih.'**
  String get coverPrivacy;

  /// No description provided for @coverPreview.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau kartu {name}'**
  String coverPreview(String name);

  /// No description provided for @presetHijau.
  ///
  /// In id, this message translates to:
  /// **'Hijau'**
  String get presetHijau;

  /// No description provided for @presetBiru.
  ///
  /// In id, this message translates to:
  /// **'Biru'**
  String get presetBiru;

  /// No description provided for @presetUngu.
  ///
  /// In id, this message translates to:
  /// **'Ungu'**
  String get presetUngu;

  /// No description provided for @presetMerah.
  ///
  /// In id, this message translates to:
  /// **'Merah'**
  String get presetMerah;

  /// No description provided for @presetCokelat.
  ///
  /// In id, this message translates to:
  /// **'Cokelat'**
  String get presetCokelat;

  /// No description provided for @presetArang.
  ///
  /// In id, this message translates to:
  /// **'Arang'**
  String get presetArang;

  /// No description provided for @presetTeal.
  ///
  /// In id, this message translates to:
  /// **'Teal'**
  String get presetTeal;

  /// No description provided for @presetZaitun.
  ///
  /// In id, this message translates to:
  /// **'Zaitun'**
  String get presetZaitun;

  /// No description provided for @presetHutan.
  ///
  /// In id, this message translates to:
  /// **'Hutan'**
  String get presetHutan;

  /// No description provided for @presetLaut.
  ///
  /// In id, this message translates to:
  /// **'Laut'**
  String get presetLaut;

  /// No description provided for @presetBara.
  ///
  /// In id, this message translates to:
  /// **'Bara'**
  String get presetBara;

  /// No description provided for @presetAnggur.
  ///
  /// In id, this message translates to:
  /// **'Anggur'**
  String get presetAnggur;

  /// No description provided for @presetMalam.
  ///
  /// In id, this message translates to:
  /// **'Malam'**
  String get presetMalam;

  /// No description provided for @presetMawar.
  ///
  /// In id, this message translates to:
  /// **'Mawar'**
  String get presetMawar;

  /// No description provided for @presetKopi.
  ///
  /// In id, this message translates to:
  /// **'Kopi'**
  String get presetKopi;

  /// No description provided for @presetLumut.
  ///
  /// In id, this message translates to:
  /// **'Lumut'**
  String get presetLumut;

  /// No description provided for @presetKartu.
  ///
  /// In id, this message translates to:
  /// **'Biru klasik'**
  String get presetKartu;

  /// No description provided for @presetOmbak.
  ///
  /// In id, this message translates to:
  /// **'Ombak'**
  String get presetOmbak;

  /// No description provided for @presetBatik.
  ///
  /// In id, this message translates to:
  /// **'Batik'**
  String get presetBatik;

  /// No description provided for @presetSenja.
  ///
  /// In id, this message translates to:
  /// **'Senja'**
  String get presetSenja;

  /// No description provided for @presetTitan.
  ///
  /// In id, this message translates to:
  /// **'Titanium'**
  String get presetTitan;

  /// No description provided for @presetEmas.
  ///
  /// In id, this message translates to:
  /// **'Emas'**
  String get presetEmas;

  /// No description provided for @presetHitam.
  ///
  /// In id, this message translates to:
  /// **'Hitam'**
  String get presetHitam;

  /// No description provided for @presetSamudra.
  ///
  /// In id, this message translates to:
  /// **'Samudra'**
  String get presetSamudra;

  /// No description provided for @presetZamrud.
  ///
  /// In id, this message translates to:
  /// **'Zamrud'**
  String get presetZamrud;

  /// No description provided for @presetSegar.
  ///
  /// In id, this message translates to:
  /// **'Hijau segar'**
  String get presetSegar;

  /// No description provided for @presetViolet.
  ///
  /// In id, this message translates to:
  /// **'Ungu titik'**
  String get presetViolet;

  /// No description provided for @presetLangit.
  ///
  /// In id, this message translates to:
  /// **'Biru langit'**
  String get presetLangit;

  /// No description provided for @presetJingga.
  ///
  /// In id, this message translates to:
  /// **'Jingga'**
  String get presetJingga;

  /// No description provided for @presetMarun.
  ///
  /// In id, this message translates to:
  /// **'Marun'**
  String get presetMarun;

  /// No description provided for @presetHolo.
  ///
  /// In id, this message translates to:
  /// **'Holografik'**
  String get presetHolo;

  /// No description provided for @presetParang.
  ///
  /// In id, this message translates to:
  /// **'Parang'**
  String get presetParang;

  /// No description provided for @presetKawung.
  ///
  /// In id, this message translates to:
  /// **'Kawung'**
  String get presetKawung;

  /// No description provided for @presetNeon.
  ///
  /// In id, this message translates to:
  /// **'Garis neon'**
  String get presetNeon;

  /// No description provided for @coverTabDesign.
  ///
  /// In id, this message translates to:
  /// **'Desain'**
  String get coverTabDesign;

  /// No description provided for @coverTabPhoto.
  ///
  /// In id, this message translates to:
  /// **'Foto kartu'**
  String get coverTabPhoto;

  /// No description provided for @coverSuggested.
  ///
  /// In id, this message translates to:
  /// **'Disarankan untuk {name}'**
  String coverSuggested(String name);

  /// No description provided for @coverGroupBank.
  ///
  /// In id, this message translates to:
  /// **'Bank & debit'**
  String get coverGroupBank;

  /// No description provided for @coverGroupEwallet.
  ///
  /// In id, this message translates to:
  /// **'E-wallet & e-money'**
  String get coverGroupEwallet;

  /// No description provided for @coverGroupMotif.
  ///
  /// In id, this message translates to:
  /// **'Motif'**
  String get coverGroupMotif;

  /// No description provided for @coverDesignNote.
  ///
  /// In id, this message translates to:
  /// **'Desain di tab ini buatan Nyawtat, tanpa logo bank. Mau persis seperti kartumu? Pakai Foto kartu.'**
  String get coverDesignNote;

  /// No description provided for @coverTabTemplate.
  ///
  /// In id, this message translates to:
  /// **'Template'**
  String get coverTabTemplate;

  /// No description provided for @coverTemplateNote.
  ///
  /// In id, this message translates to:
  /// **'Logo BCA, GoPay, dan ShopeePay adalah merek milik masing-masing perusahaan. Nyawtat tidak berafiliasi dengan bank atau e-wallet mana pun.'**
  String get coverTemplateNote;

  /// No description provided for @coverSolid.
  ///
  /// In id, this message translates to:
  /// **'Warna polos'**
  String get coverSolid;

  /// No description provided for @coverScan.
  ///
  /// In id, this message translates to:
  /// **'Foto kartumu'**
  String get coverScan;

  /// No description provided for @coverScanSub.
  ///
  /// In id, this message translates to:
  /// **'Tepi kartu dideteksi, lalu dipotong dan diluruskan otomatis'**
  String get coverScanSub;

  /// No description provided for @coverGallery.
  ///
  /// In id, this message translates to:
  /// **'Pilih dari galeri'**
  String get coverGallery;

  /// No description provided for @coverGallerySub.
  ///
  /// In id, this message translates to:
  /// **'Foto kartu yang sudah ada'**
  String get coverGallerySub;

  /// No description provided for @coverReading.
  ///
  /// In id, this message translates to:
  /// **'Mencari nomor kartu untuk disamarkan…'**
  String get coverReading;

  /// No description provided for @coverScanDone.
  ///
  /// In id, this message translates to:
  /// **'Kartu diluruskan. Nomor kartu disamarkan.'**
  String get coverScanDone;

  /// No description provided for @coverNumberBlurred.
  ///
  /// In id, this message translates to:
  /// **'Nomor kartu disamarkan.'**
  String get coverNumberBlurred;

  /// No description provided for @coverNumberNotFound.
  ///
  /// In id, this message translates to:
  /// **'Nomor kartu tidak terbaca. Geser posisi samaran kalau perlu.'**
  String get coverNumberNotFound;

  /// No description provided for @coverScanUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Pemindai kartu belum tersedia di HP ini. Coba pilih dari galeri.'**
  String get coverScanUnavailable;

  /// No description provided for @cardTipTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat kartunya mirip aslinya'**
  String get cardTipTitle;

  /// No description provided for @cardTipBody.
  ///
  /// In id, this message translates to:
  /// **'Ketuk kartu, lalu Tampilan: pilih desain atau foto kartumu sendiri.'**
  String get cardTipBody;

  /// No description provided for @cardTipClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup petunjuk'**
  String get cardTipClose;

  /// No description provided for @receiptScan.
  ///
  /// In id, this message translates to:
  /// **'Scan struk'**
  String get receiptScan;

  /// No description provided for @receiptScanSub.
  ///
  /// In id, this message translates to:
  /// **'Jumlah, toko, tanggal, dan kategori terisi sendiri'**
  String get receiptScanSub;

  /// No description provided for @receiptOnDevice.
  ///
  /// In id, this message translates to:
  /// **'Struk dibaca di HP ini, tidak dikirim ke server.'**
  String get receiptOnDevice;

  /// No description provided for @receiptCamera.
  ///
  /// In id, this message translates to:
  /// **'Foto struk'**
  String get receiptCamera;

  /// No description provided for @receiptCameraSub.
  ///
  /// In id, this message translates to:
  /// **'Buka kamera'**
  String get receiptCameraSub;

  /// No description provided for @receiptGallery.
  ///
  /// In id, this message translates to:
  /// **'Pilih dari galeri'**
  String get receiptGallery;

  /// No description provided for @receiptGallerySub.
  ///
  /// In id, this message translates to:
  /// **'Foto struk atau screenshot nota online'**
  String get receiptGallerySub;

  /// No description provided for @receiptShareHint.
  ///
  /// In id, this message translates to:
  /// **'Dari aplikasi pembayaran? Tekan Bagikan di sana, lalu pilih Nyawtat.'**
  String get receiptShareHint;

  /// No description provided for @receiptDetach.
  ///
  /// In id, this message translates to:
  /// **'Lepas foto struk'**
  String get receiptDetach;

  /// No description provided for @receiptReading.
  ///
  /// In id, this message translates to:
  /// **'Membaca struk'**
  String get receiptReading;

  /// No description provided for @receiptReadingStep.
  ///
  /// In id, this message translates to:
  /// **'Mencari total, toko, dan tanggal…'**
  String get receiptReadingStep;

  /// No description provided for @receiptSavedSub.
  ///
  /// In id, this message translates to:
  /// **'Diisi dari struk. Cek sebentar, ya.'**
  String get receiptSavedSub;

  /// No description provided for @receiptPhoto.
  ///
  /// In id, this message translates to:
  /// **'Nota'**
  String get receiptPhoto;

  /// No description provided for @receiptPhotoOn.
  ///
  /// In id, this message translates to:
  /// **'Foto terlampir'**
  String get receiptPhotoOn;

  /// No description provided for @receiptEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get receiptEdit;

  /// No description provided for @receiptDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get receiptDone;

  /// No description provided for @receiptUndo.
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get receiptUndo;

  /// No description provided for @receiptUndone.
  ///
  /// In id, this message translates to:
  /// **'Transaksi diurungkan'**
  String get receiptUndone;

  /// No description provided for @receiptAnother.
  ///
  /// In id, this message translates to:
  /// **'Scan struk lain'**
  String get receiptAnother;

  /// No description provided for @receiptUnreadable.
  ///
  /// In id, this message translates to:
  /// **'Struknya belum terbaca'**
  String get receiptUnreadable;

  /// No description provided for @receiptUnreadableSub.
  ///
  /// In id, this message translates to:
  /// **'Coba foto lagi dengan cara ini:'**
  String get receiptUnreadableSub;

  /// No description provided for @receiptTipLight.
  ///
  /// In id, this message translates to:
  /// **'Ratakan struk di tempat yang terang'**
  String get receiptTipLight;

  /// No description provided for @receiptTipTotal.
  ///
  /// In id, this message translates to:
  /// **'Pastikan baris total ikut terfoto'**
  String get receiptTipTotal;

  /// No description provided for @receiptTipLong.
  ///
  /// In id, this message translates to:
  /// **'Struk panjang? Foto bagian totalnya saja'**
  String get receiptTipLong;

  /// No description provided for @receiptRetake.
  ///
  /// In id, this message translates to:
  /// **'Foto ulang'**
  String get receiptRetake;

  /// No description provided for @receiptManual.
  ///
  /// In id, this message translates to:
  /// **'Isi sendiri'**
  String get receiptManual;

  /// No description provided for @receiptManualNote.
  ///
  /// In id, this message translates to:
  /// **'Kalau diisi sendiri, fotonya tetap dilampirkan.'**
  String get receiptManualNote;

  /// No description provided for @receiptDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Struk ini sudah dicatat'**
  String get receiptDuplicate;

  /// No description provided for @receiptDuplicateSub.
  ///
  /// In id, this message translates to:
  /// **'Ada transaksi dengan total dan waktu yang sama.'**
  String get receiptDuplicateSub;

  /// No description provided for @receiptDuplicateSkip.
  ///
  /// In id, this message translates to:
  /// **'Jangan catat lagi'**
  String get receiptDuplicateSkip;

  /// No description provided for @receiptDuplicateKeep.
  ///
  /// In id, this message translates to:
  /// **'Tetap catat'**
  String get receiptDuplicateKeep;

  /// No description provided for @receiptPickTotal.
  ///
  /// In id, this message translates to:
  /// **'Ada beberapa total. Mana yang benar?'**
  String get receiptPickTotal;

  /// No description provided for @receiptCheckTotal.
  ///
  /// In id, this message translates to:
  /// **'Cek totalnya dulu, ya.'**
  String get receiptCheckTotal;

  /// No description provided for @receiptComputed.
  ///
  /// In id, this message translates to:
  /// **'Hasil hitungan'**
  String get receiptComputed;

  /// No description provided for @receiptNotSaved.
  ///
  /// In id, this message translates to:
  /// **'Belum tersimpan'**
  String get receiptNotSaved;

  /// No description provided for @receiptPickWallet.
  ///
  /// In id, this message translates to:
  /// **'Dompetnya belum ketahuan. Pilih dulu, ya.'**
  String get receiptPickWallet;

  /// No description provided for @receiptWalletMissing.
  ///
  /// In id, this message translates to:
  /// **'Dibayar pakai {app}, tapi dompetnya belum ada di sini. Pilih dompetnya dulu, ya.'**
  String receiptWalletMissing(String app);

  /// No description provided for @receiptAttached.
  ///
  /// In id, this message translates to:
  /// **'Nota terlampir'**
  String get receiptAttached;

  /// No description provided for @receiptFilled.
  ///
  /// In id, this message translates to:
  /// **'Diisi dari struk'**
  String get receiptFilled;

  /// No description provided for @receiptReplace.
  ///
  /// In id, this message translates to:
  /// **'Ganti'**
  String get receiptReplace;

  /// No description provided for @segOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get segOut;

  /// No description provided for @segIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get segIn;

  /// No description provided for @segMove.
  ///
  /// In id, this message translates to:
  /// **'Pindah'**
  String get segMove;

  /// No description provided for @quickHint.
  ///
  /// In id, this message translates to:
  /// **'kopi 28 gopay\ngaji 8jt bca'**
  String get quickHint;

  /// No description provided for @quickReadCount.
  ///
  /// In id, this message translates to:
  /// **'Terbaca · {count} transaksi'**
  String quickReadCount(int count);

  /// No description provided for @quickSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan {count} transaksi'**
  String quickSave(int count);

  /// No description provided for @quickSaved.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi dicatat'**
  String quickSaved(int count);

  /// No description provided for @quickTip.
  ///
  /// In id, this message translates to:
  /// **'Ketik seperti chat: nama, nominal (28 = 28rb, 8jt), lalu dompet. Satu baris satu transaksi.'**
  String get quickTip;

  /// No description provided for @quickFullForm.
  ///
  /// In id, this message translates to:
  /// **'Perlu detail? Buka form lengkap'**
  String get quickFullForm;

  /// No description provided for @quickPickCategory.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get quickPickCategory;

  /// No description provided for @quickNeedTarget.
  ///
  /// In id, this message translates to:
  /// **'Sebut dompet tujuan'**
  String get quickNeedTarget;

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// No description provided for @navMoneyShort.
  ///
  /// In id, this message translates to:
  /// **'Uang'**
  String get navMoneyShort;

  /// No description provided for @navInsight.
  ///
  /// In id, this message translates to:
  /// **'Insight'**
  String get navInsight;

  /// No description provided for @homeHello.
  ///
  /// In id, this message translates to:
  /// **'Halo, {name}'**
  String homeHello(String name);

  /// No description provided for @homeSafeToday.
  ///
  /// In id, this message translates to:
  /// **'Sisa aman hari ini'**
  String get homeSafeToday;

  /// No description provided for @homeEnoughFor.
  ///
  /// In id, this message translates to:
  /// **'{amount} cukup untuk {days} hari lagi sampai gajian'**
  String homeEnoughFor(String amount, int days);

  /// No description provided for @homeOverToday.
  ///
  /// In id, this message translates to:
  /// **'Lewat {amount} dari jatah hari ini. Jatah besok menyesuaikan.'**
  String homeOverToday(String amount);

  /// No description provided for @homeOutToday.
  ///
  /// In id, this message translates to:
  /// **'Keluar hari ini'**
  String get homeOutToday;

  /// No description provided for @homeBudgetMonth.
  ///
  /// In id, this message translates to:
  /// **'Budget {month}'**
  String homeBudgetMonth(String month);

  /// No description provided for @homeBudgetUsed.
  ///
  /// In id, this message translates to:
  /// **'{pct}% terpakai'**
  String homeBudgetUsed(int pct);

  /// No description provided for @homeBudgetNone.
  ///
  /// In id, this message translates to:
  /// **'Belum diatur'**
  String get homeBudgetNone;

  /// No description provided for @homeSetTarget.
  ///
  /// In id, this message translates to:
  /// **'Atur target'**
  String get homeSetTarget;

  /// No description provided for @homeQuickHint.
  ///
  /// In id, this message translates to:
  /// **'Ketik cepat: kopi 28 gopay'**
  String get homeQuickHint;

  /// No description provided for @missionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Misi hari ini'**
  String get missionsTitle;

  /// No description provided for @levelXp.
  ///
  /// In id, this message translates to:
  /// **'Lv {level} · {xp} XP'**
  String levelXp(int level, int xp);

  /// No description provided for @missionRecordAll.
  ///
  /// In id, this message translates to:
  /// **'Catat semua pengeluaran'**
  String get missionRecordAll;

  /// No description provided for @missionFrugal.
  ///
  /// In id, this message translates to:
  /// **'Jajan di bawah {amount}'**
  String missionFrugal(String amount);

  /// No description provided for @missionJournal.
  ///
  /// In id, this message translates to:
  /// **'Tulis satu catatan jurnal'**
  String get missionJournal;

  /// No description provided for @missionXp.
  ///
  /// In id, this message translates to:
  /// **'+{xp} XP'**
  String missionXp(int xp);

  /// No description provided for @seeAllLink.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua'**
  String get seeAllLink;

  /// No description provided for @streakDays.
  ///
  /// In id, this message translates to:
  /// **'{count} hari'**
  String streakDays(int count);

  /// No description provided for @txReceipt.
  ///
  /// In id, this message translates to:
  /// **'Struk'**
  String get txReceipt;

  /// No description provided for @txPhotoCount.
  ///
  /// In id, this message translates to:
  /// **'{count} foto'**
  String txPhotoCount(int count);

  /// No description provided for @txLinkedNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan jurnal'**
  String get txLinkedNote;

  /// No description provided for @txRepeat.
  ///
  /// In id, this message translates to:
  /// **'Catat lagi'**
  String get txRepeat;

  /// No description provided for @txDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus transaksi'**
  String get txDelete;

  /// No description provided for @budgetTab.
  ///
  /// In id, this message translates to:
  /// **'Anggaran'**
  String get budgetTab;

  /// No description provided for @historyTab.
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get historyTab;

  /// No description provided for @balanceVsLastMonth.
  ///
  /// In id, this message translates to:
  /// **'{amount} dibanding akhir {month}'**
  String balanceVsLastMonth(String amount, String month);

  /// No description provided for @bankAndEwallet.
  ///
  /// In id, this message translates to:
  /// **'Bank & dompet digital'**
  String get bankAndEwallet;

  /// No description provided for @billsNearest.
  ///
  /// In id, this message translates to:
  /// **'Tagihan terdekat'**
  String get billsNearest;

  /// No description provided for @billsCalendar.
  ///
  /// In id, this message translates to:
  /// **'Kalender'**
  String get billsCalendar;

  /// No description provided for @billsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tagihan yang menunggu.'**
  String get billsEmpty;

  /// No description provided for @billsAdd.
  ///
  /// In id, this message translates to:
  /// **'+ Tagihan'**
  String get billsAdd;

  /// No description provided for @billsNew.
  ///
  /// In id, this message translates to:
  /// **'Tagihan baru'**
  String get billsNew;

  /// No description provided for @billsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tagihan'**
  String get billsTitle;

  /// No description provided for @billsUpcoming.
  ///
  /// In id, this message translates to:
  /// **'Akan datang'**
  String get billsUpcoming;

  /// No description provided for @billsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} tagihan'**
  String billsCount(int count);

  /// No description provided for @billsPaidLeft.
  ///
  /// In id, this message translates to:
  /// **'Dibayar {paid} · Sisa {left}'**
  String billsPaidLeft(String paid, String left);

  /// No description provided for @billOverdue.
  ///
  /// In id, this message translates to:
  /// **'Lewat {days} hari'**
  String billOverdue(int days);

  /// No description provided for @billInDays.
  ///
  /// In id, this message translates to:
  /// **'{days} hari lagi'**
  String billInDays(int days);

  /// No description provided for @billEveryMonthDay.
  ///
  /// In id, this message translates to:
  /// **'tiap tanggal {day}'**
  String billEveryMonthDay(int day);

  /// No description provided for @billEveryYear.
  ///
  /// In id, this message translates to:
  /// **'tiap tahun'**
  String get billEveryYear;

  /// No description provided for @billOnce.
  ///
  /// In id, this message translates to:
  /// **'sekali'**
  String get billOnce;

  /// No description provided for @tomorrow.
  ///
  /// In id, this message translates to:
  /// **'Besok'**
  String get tomorrow;

  /// No description provided for @netWorth.
  ///
  /// In id, this message translates to:
  /// **'Kekayaan bersih'**
  String get netWorth;

  /// No description provided for @netCashAccounts.
  ///
  /// In id, this message translates to:
  /// **'Kas & rekening'**
  String get netCashAccounts;

  /// No description provided for @assetAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah aset atau utang'**
  String get assetAdd;

  /// No description provided for @assetEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah aset'**
  String get assetEdit;

  /// No description provided for @assetDeposit.
  ///
  /// In id, this message translates to:
  /// **'Deposito & tabungan'**
  String get assetDeposit;

  /// No description provided for @assetFund.
  ///
  /// In id, this message translates to:
  /// **'Reksa dana'**
  String get assetFund;

  /// No description provided for @assetGold.
  ///
  /// In id, this message translates to:
  /// **'Emas'**
  String get assetGold;

  /// No description provided for @assetOther.
  ///
  /// In id, this message translates to:
  /// **'Aset lain'**
  String get assetOther;

  /// No description provided for @assetDebt.
  ///
  /// In id, this message translates to:
  /// **'Utang'**
  String get assetDebt;

  /// No description provided for @assetName.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get assetName;

  /// No description provided for @assetNameHint.
  ///
  /// In id, this message translates to:
  /// **'mis. Emas 10 gram, Cicilan HP'**
  String get assetNameHint;

  /// No description provided for @assetValue.
  ///
  /// In id, this message translates to:
  /// **'Nilai sekarang'**
  String get assetValue;

  /// No description provided for @debtLeft.
  ///
  /// In id, this message translates to:
  /// **'Sisa utang'**
  String get debtLeft;

  /// No description provided for @assetValueHint.
  ///
  /// In id, this message translates to:
  /// **'Diubah langsung kapan saja; tidak membuat transaksi.'**
  String get assetValueHint;

  /// No description provided for @assetDeleteConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus {name}?'**
  String assetDeleteConfirm(String name);

  /// No description provided for @budgetMonthTitle.
  ///
  /// In id, this message translates to:
  /// **'Anggaran {month}'**
  String budgetMonthTitle(String month);

  /// No description provided for @budgetNoneYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada anggaran kategori. Ketuk Atur untuk membuatnya.'**
  String get budgetNoneYet;

  /// No description provided for @budgetOfTotal.
  ///
  /// In id, this message translates to:
  /// **'{spent} dari {total}'**
  String budgetOfTotal(String spent, String total);

  /// No description provided for @budgetOver.
  ///
  /// In id, this message translates to:
  /// **'Lewat {amount}'**
  String budgetOver(String amount);

  /// No description provided for @budgetLeftShort.
  ///
  /// In id, this message translates to:
  /// **'Sisa {amount}'**
  String budgetLeftShort(String amount);

  /// No description provided for @targetAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah target'**
  String get targetAdd;

  /// No description provided for @targetLabel.
  ///
  /// In id, this message translates to:
  /// **'Target · {title}'**
  String targetLabel(String title);

  /// No description provided for @targetReached.
  ///
  /// In id, this message translates to:
  /// **'Target tercapai!'**
  String get targetReached;

  /// No description provided for @targetProgress.
  ///
  /// In id, this message translates to:
  /// **'{saved} dari {target} · {perWeek} per minggu'**
  String targetProgress(String saved, String target, String perWeek);

  /// No description provided for @walletLook.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get walletLook;

  /// No description provided for @recentTransactions.
  ///
  /// In id, this message translates to:
  /// **'Transaksi terakhir'**
  String get recentTransactions;

  /// No description provided for @historyMonthCount.
  ///
  /// In id, this message translates to:
  /// **'{month} · {count} transaksi'**
  String historyMonthCount(String month, int count);

  /// No description provided for @historySearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari catatan, kategori, dompet'**
  String get historySearchHint;

  /// No description provided for @spendLessThan.
  ///
  /// In id, this message translates to:
  /// **'{pct}% lebih hemat dari {month}'**
  String spendLessThan(int pct, String month);

  /// No description provided for @spendMoreThan.
  ///
  /// In id, this message translates to:
  /// **'{pct}% lebih boros dari {month}'**
  String spendMoreThan(int pct, String month);

  /// No description provided for @achievementsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pencapaian'**
  String get achievementsTitle;

  /// No description provided for @levelXpLong.
  ///
  /// In id, this message translates to:
  /// **'Level {level} · {xp} XP'**
  String levelXpLong(int level, int xp);

  /// No description provided for @badgeStreak.
  ///
  /// In id, this message translates to:
  /// **'Streak {count}'**
  String badgeStreak(int count);

  /// No description provided for @badgeFrugalWeek.
  ///
  /// In id, this message translates to:
  /// **'Hemat 7 hari'**
  String get badgeFrugalWeek;

  /// No description provided for @badgeJournals.
  ///
  /// In id, this message translates to:
  /// **'30 jurnal'**
  String get badgeJournals;

  /// No description provided for @badgeDebtFree.
  ///
  /// In id, this message translates to:
  /// **'Bebas utang'**
  String get badgeDebtFree;

  /// No description provided for @badgeEarned.
  ///
  /// In id, this message translates to:
  /// **'sudah didapat'**
  String get badgeEarned;

  /// No description provided for @badgeLocked.
  ///
  /// In id, this message translates to:
  /// **'belum didapat'**
  String get badgeLocked;

  /// No description provided for @busiestDayTitle.
  ///
  /// In id, this message translates to:
  /// **'{day} jadi hari paling boros'**
  String busiestDayTitle(String day);

  /// No description provided for @busiestDayAvg.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata {amount}, {ratio}× hari lain.'**
  String busiestDayAvg(String amount, String ratio);

  /// No description provided for @busiestDayMost.
  ///
  /// In id, this message translates to:
  /// **'Kebanyakan untuk {category}.'**
  String busiestDayMost(String category);

  /// No description provided for @recordedDaysTitle.
  ///
  /// In id, this message translates to:
  /// **'Hari tercatat'**
  String get recordedDaysTitle;

  /// No description provided for @recordedDaysCount.
  ///
  /// In id, this message translates to:
  /// **'{count} dari {total} hari'**
  String recordedDaysCount(int count, int total);

  /// No description provided for @recordedDaysLegend.
  ///
  /// In id, this message translates to:
  /// **'Hijau tua = catat uang + tulis jurnal di hari yang sama'**
  String get recordedDaysLegend;

  /// No description provided for @reportDetails.
  ///
  /// In id, this message translates to:
  /// **'Rincian'**
  String get reportDetails;

  /// No description provided for @journalBooksCount.
  ///
  /// In id, this message translates to:
  /// **'{books} buku · {entries} catatan'**
  String journalBooksCount(int books, int entries);

  /// No description provided for @journalDailyBook.
  ///
  /// In id, this message translates to:
  /// **'Jurnal Harian'**
  String get journalDailyBook;

  /// No description provided for @journalDailyLabel.
  ///
  /// In id, this message translates to:
  /// **'Harian'**
  String get journalDailyLabel;

  /// No description provided for @journalNewBook.
  ///
  /// In id, this message translates to:
  /// **'Buku baru'**
  String get journalNewBook;

  /// No description provided for @journalBookEntries.
  ///
  /// In id, this message translates to:
  /// **'{count} catatan'**
  String journalBookEntries(int count);

  /// No description provided for @journalLatestToday.
  ///
  /// In id, this message translates to:
  /// **'Terbaru · hari ini'**
  String get journalLatestToday;

  /// No description provided for @journalTabTimeline.
  ///
  /// In id, this message translates to:
  /// **'Linimasa'**
  String get journalTabTimeline;

  /// No description provided for @journalTabPhotos.
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get journalTabPhotos;

  /// No description provided for @journalTabVoice.
  ///
  /// In id, this message translates to:
  /// **'Suara'**
  String get journalTabVoice;

  /// No description provided for @journalNoPhotos.
  ///
  /// In id, this message translates to:
  /// **'Belum ada foto di catatan.'**
  String get journalNoPhotos;

  /// No description provided for @journalNoVoice.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan suara.'**
  String get journalNoVoice;

  /// No description provided for @journalBookEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan di buku ini.'**
  String get journalBookEmpty;

  /// No description provided for @journalBookName.
  ///
  /// In id, this message translates to:
  /// **'Nama buku'**
  String get journalBookName;

  /// No description provided for @journalBookNameHint.
  ///
  /// In id, this message translates to:
  /// **'mis. Hal Baik'**
  String get journalBookNameHint;

  /// No description provided for @journalBookColor.
  ///
  /// In id, this message translates to:
  /// **'Warna sampul'**
  String get journalBookColor;

  /// No description provided for @journalBookTaken.
  ///
  /// In id, this message translates to:
  /// **'Nama kosong atau sudah dipakai.'**
  String get journalBookTaken;

  /// No description provided for @journalPickBook.
  ///
  /// In id, this message translates to:
  /// **'Pilih buku'**
  String get journalPickBook;

  /// No description provided for @journalAllEntries.
  ///
  /// In id, this message translates to:
  /// **'Semua catatan'**
  String get journalAllEntries;

  /// No description provided for @journalPickDate.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal'**
  String get journalPickDate;

  /// No description provided for @noteWords.
  ///
  /// In id, this message translates to:
  /// **'{count} kata'**
  String noteWords(int count);

  /// No description provided for @noteLinkedTx.
  ///
  /// In id, this message translates to:
  /// **'Transaksi tertaut'**
  String get noteLinkedTx;

  /// No description provided for @noteShare.
  ///
  /// In id, this message translates to:
  /// **'Bagikan'**
  String get noteShare;

  /// No description provided for @noteCopy.
  ///
  /// In id, this message translates to:
  /// **'Salin'**
  String get noteCopy;

  /// No description provided for @noteCopied.
  ///
  /// In id, this message translates to:
  /// **'Catatan disalin.'**
  String get noteCopied;

  /// No description provided for @noteEditShort.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get noteEditShort;

  /// No description provided for @keypadDetail.
  ///
  /// In id, this message translates to:
  /// **'Detail'**
  String get keypadDetail;

  /// No description provided for @amountTapHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk nominal untuk menghitung'**
  String get amountTapHint;

  /// No description provided for @afterTransfer.
  ///
  /// In id, this message translates to:
  /// **'Setelah transfer: {from} {fromBalance}, {to} {toBalance}. Biaya admin dicatat terpisah.'**
  String afterTransfer(
    String from,
    String fromBalance,
    String to,
    String toBalance,
  );

  /// No description provided for @receiptPhotoTitle.
  ///
  /// In id, this message translates to:
  /// **'Foto struk / bukti transaksi'**
  String get receiptPhotoTitle;

  /// No description provided for @receiptPhotoHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional · dari kamera atau galeri'**
  String get receiptPhotoHint;

  /// No description provided for @scanReceiptTooltip.
  ///
  /// In id, this message translates to:
  /// **'Scan struk'**
  String get scanReceiptTooltip;

  /// No description provided for @subcategory.
  ///
  /// In id, this message translates to:
  /// **'Subkategori'**
  String get subcategory;

  /// No description provided for @voiceDictateTitle.
  ///
  /// In id, this message translates to:
  /// **'Dikte ke teks'**
  String get voiceDictateTitle;

  /// No description provided for @voiceAudioSub.
  ///
  /// In id, this message translates to:
  /// **'Rekam suaramu untuk catatan ini.'**
  String get voiceAudioSub;

  /// No description provided for @voiceDictateSub.
  ///
  /// In id, this message translates to:
  /// **'Ucapanmu langsung jadi teks.'**
  String get voiceDictateSub;

  /// No description provided for @voiceModeAudio.
  ///
  /// In id, this message translates to:
  /// **'Rekam suara'**
  String get voiceModeAudio;

  /// No description provided for @voiceModeDictate.
  ///
  /// In id, this message translates to:
  /// **'Dikte'**
  String get voiceModeDictate;

  /// No description provided for @voicePreparing.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan perekam…'**
  String get voicePreparing;

  /// No description provided for @voiceTapPause.
  ///
  /// In id, this message translates to:
  /// **'Merekam… ketuk untuk jeda'**
  String get voiceTapPause;

  /// No description provided for @voiceTapResume.
  ///
  /// In id, this message translates to:
  /// **'Dijeda · ketuk untuk lanjut'**
  String get voiceTapResume;

  /// No description provided for @voiceTapFinish.
  ///
  /// In id, this message translates to:
  /// **'Mendengarkan… ketuk untuk selesai'**
  String get voiceTapFinish;

  /// No description provided for @voicePause.
  ///
  /// In id, this message translates to:
  /// **'Jeda'**
  String get voicePause;

  /// No description provided for @voiceResume.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan rekaman'**
  String get voiceResume;

  /// No description provided for @voiceFinish.
  ///
  /// In id, this message translates to:
  /// **'Selesai merekam'**
  String get voiceFinish;

  /// No description provided for @voiceTranscriptLabel.
  ///
  /// In id, this message translates to:
  /// **'Transkripsi'**
  String get voiceTranscriptLabel;

  /// No description provided for @voiceTranscriptEmpty.
  ///
  /// In id, this message translates to:
  /// **'Mulai bicara, ucapanmu muncul di sini…'**
  String get voiceTranscriptEmpty;

  /// No description provided for @voiceContinue.
  ///
  /// In id, this message translates to:
  /// **'Lanjut ke jurnal'**
  String get voiceContinue;

  /// No description provided for @voiceMicError.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon diperlukan, atau perekam tidak bisa dimulai.'**
  String get voiceMicError;

  /// No description provided for @accountLocalOnly.
  ///
  /// In id, this message translates to:
  /// **'Data hanya di HP ini'**
  String get accountLocalOnly;

  /// No description provided for @themeTitle.
  ///
  /// In id, this message translates to:
  /// **'Tema'**
  String get themeTitle;

  /// No description provided for @dragToReorder.
  ///
  /// In id, this message translates to:
  /// **'Seret untuk mengurutkan'**
  String get dragToReorder;

  /// No description provided for @addCategory.
  ///
  /// In id, this message translates to:
  /// **'Tambah kategori'**
  String get addCategory;

  /// No description provided for @planPercentShort.
  ///
  /// In id, this message translates to:
  /// **'{percent} persen'**
  String planPercentShort(int percent);

  /// No description provided for @planMove.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan'**
  String get planMove;

  /// No description provided for @searchPeriod.
  ///
  /// In id, this message translates to:
  /// **'Pilih periode'**
  String get searchPeriod;

  /// No description provided for @budgetTotalTitle.
  ///
  /// In id, this message translates to:
  /// **'Total anggaran'**
  String get budgetTotalTitle;

  /// No description provided for @budgetSpentPct.
  ///
  /// In id, this message translates to:
  /// **'{amount} terpakai · {pct}%'**
  String budgetSpentPct(String amount, int pct);

  /// No description provided for @chooseMonth.
  ///
  /// In id, this message translates to:
  /// **'Pilih bulan'**
  String get chooseMonth;

  /// No description provided for @perCategory.
  ///
  /// In id, this message translates to:
  /// **'Per kategori'**
  String get perCategory;

  /// No description provided for @billEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah tagihan'**
  String get billEditTitle;

  /// No description provided for @billDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus tagihan'**
  String get billDelete;

  /// No description provided for @billName.
  ///
  /// In id, this message translates to:
  /// **'Nama tagihan'**
  String get billName;

  /// No description provided for @billNameHint.
  ///
  /// In id, this message translates to:
  /// **'mis. Internet rumah'**
  String get billNameHint;

  /// No description provided for @nameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama wajib diisi'**
  String get nameRequired;

  /// No description provided for @billDue.
  ///
  /// In id, this message translates to:
  /// **'Jatuh tempo'**
  String get billDue;

  /// No description provided for @billRepeat.
  ///
  /// In id, this message translates to:
  /// **'Pengulangan'**
  String get billRepeat;

  /// No description provided for @billRepeatMonthly.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get billRepeatMonthly;

  /// No description provided for @billRepeatOnce.
  ///
  /// In id, this message translates to:
  /// **'Sekali'**
  String get billRepeatOnce;

  /// No description provided for @billRepeatYearly.
  ///
  /// In id, this message translates to:
  /// **'Tahunan'**
  String get billRepeatYearly;

  /// No description provided for @payFrom.
  ///
  /// In id, this message translates to:
  /// **'Bayar dari'**
  String get payFrom;

  /// No description provided for @billSchedule.
  ///
  /// In id, this message translates to:
  /// **'Jadwalkan tagihan'**
  String get billSchedule;

  /// No description provided for @billDeleteAsk.
  ///
  /// In id, this message translates to:
  /// **'Hapus tagihan?'**
  String get billDeleteAsk;

  /// No description provided for @billDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'{title} ({amount}) akan dihapus dari daftar. Tindakan ini tidak bisa dibatalkan.'**
  String billDeleteBody(String title, String amount);

  /// No description provided for @targetNew.
  ///
  /// In id, this message translates to:
  /// **'Target baru'**
  String get targetNew;

  /// No description provided for @targetEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah target'**
  String get targetEdit;

  /// No description provided for @targetDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus target'**
  String get targetDelete;

  /// No description provided for @targetName.
  ///
  /// In id, this message translates to:
  /// **'Nama barang atau impian'**
  String get targetName;

  /// No description provided for @targetNameHint.
  ///
  /// In id, this message translates to:
  /// **'mis. Dana darurat'**
  String get targetNameHint;

  /// No description provided for @targetWithin.
  ///
  /// In id, this message translates to:
  /// **'Ingin tercapai dalam'**
  String get targetWithin;

  /// No description provided for @monthsShort.
  ///
  /// In id, this message translates to:
  /// **'{count} bln'**
  String monthsShort(int count);

  /// No description provided for @choose.
  ///
  /// In id, this message translates to:
  /// **'Pilih'**
  String get choose;

  /// No description provided for @targetPerMonth.
  ///
  /// In id, this message translates to:
  /// **'Sisihkan ≈ {amount} per bulan'**
  String targetPerMonth(String amount);

  /// No description provided for @targetPerWeek.
  ///
  /// In id, this message translates to:
  /// **'atau sekitar {amount} per minggu'**
  String targetPerWeek(String amount);

  /// No description provided for @saveIn.
  ///
  /// In id, this message translates to:
  /// **'Simpan di'**
  String get saveIn;

  /// No description provided for @spendPerWeek.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran per minggu'**
  String get spendPerWeek;

  /// No description provided for @spendPerCategory.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran per kategori'**
  String get spendPerCategory;

  /// No description provided for @insightMoodLowMore.
  ///
  /// In id, this message translates to:
  /// **'Di hari kurang enak, rata-rata belanja {low}, lebih tinggi dari hari baik ({good}).'**
  String insightMoodLowMore(String low, String good);

  /// No description provided for @insightMoodGoodMore.
  ///
  /// In id, this message translates to:
  /// **'Di hari baik, rata-rata belanja {good}, lebih tinggi dari hari kurang enak ({low}).'**
  String insightMoodGoodMore(String good, String low);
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
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
