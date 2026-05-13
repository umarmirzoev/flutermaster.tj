import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tg.dart';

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
    Locale('ru'),
    Locale('tg'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Master Chas'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get navServices;

  /// No description provided for @navChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get navChats;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @personalData.
  ///
  /// In en, this message translates to:
  /// **'PERSONAL DATA'**
  String get personalData;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'APPEARANCE'**
  String get appearance;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'REGION'**
  String get region;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS'**
  String get notifications;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phone;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkTheme;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeMode;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @darkOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get darkOn;

  /// No description provided for @darkOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get darkOff;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyTjs.
  ///
  /// In en, this message translates to:
  /// **'Somoni (TJS)'**
  String get currencyTjs;

  /// No description provided for @currencyUsd.
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get currencyUsd;

  /// No description provided for @currencyRub.
  ///
  /// In en, this message translates to:
  /// **'Russian Ruble'**
  String get currencyRub;

  /// No description provided for @push.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get push;

  /// No description provided for @callsInChat.
  ///
  /// In en, this message translates to:
  /// **'In-chat calls'**
  String get callsInChat;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @selectCity.
  ///
  /// In en, this message translates to:
  /// **'Select city'**
  String get selectCity;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editName;

  /// No description provided for @editAge.
  ///
  /// In en, this message translates to:
  /// **'Edit age'**
  String get editAge;

  /// No description provided for @editPhone.
  ///
  /// In en, this message translates to:
  /// **'Edit phone'**
  String get editPhone;

  /// No description provided for @pinLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'PIN login'**
  String get pinLoginTitle;

  /// No description provided for @pinCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create PIN'**
  String get pinCreateTitle;

  /// No description provided for @pinEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get pinEnter;

  /// No description provided for @pinCreateHint.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get pinCreateHint;

  /// No description provided for @pinConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get pinConfirm;

  /// No description provided for @pinLoginSub.
  ///
  /// In en, this message translates to:
  /// **'Use your PIN to sign in'**
  String get pinLoginSub;

  /// No description provided for @pinCreateSub.
  ///
  /// In en, this message translates to:
  /// **'Create a PIN for security'**
  String get pinCreateSub;

  /// No description provided for @pinConfirmSub.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN again to confirm'**
  String get pinConfirmSub;

  /// No description provided for @loginBtn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginBtn;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @confirmBtn.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmBtn;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN!'**
  String get wrongPin;

  /// No description provided for @alreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This number is already registered'**
  String get alreadyRegistered;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match!'**
  String get pinMismatch;

  /// No description provided for @allRoles.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get allRoles;

  /// No description provided for @newUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'New users'**
  String get newUsersTitle;

  /// No description provided for @newUsersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Users who recently registered in the app'**
  String get newUsersSubtitle;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @userLabel.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userLabel;

  /// No description provided for @langRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get langRussian;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langTajik.
  ///
  /// In en, this message translates to:
  /// **'Tajik'**
  String get langTajik;

  /// No description provided for @obTitle.
  ///
  /// In en, this message translates to:
  /// **'Master Chas'**
  String get obTitle;

  /// No description provided for @obSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find a master in a minute'**
  String get obSubtitle;

  /// No description provided for @loginBrand.
  ///
  /// In en, this message translates to:
  /// **'Master Chas'**
  String get loginBrand;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get loginWelcome;

  /// No description provided for @loginHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number — we will send a confirmation code'**
  String get loginHint;

  /// No description provided for @loginPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'PHONE NUMBER'**
  String get loginPhoneLabel;

  /// No description provided for @loginErrLen.
  ///
  /// In en, this message translates to:
  /// **'The number must be 9 digits'**
  String get loginErrLen;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @homeCity.
  ///
  /// In en, this message translates to:
  /// **'Dushanbe'**
  String get homeCity;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find a master or service'**
  String get homeSearchHint;

  /// No description provided for @chipG1.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get chipG1;

  /// No description provided for @chipG2.
  ///
  /// In en, this message translates to:
  /// **'for every job'**
  String get chipG2;

  /// No description provided for @chipV1.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get chipV1;

  /// No description provided for @chipV2.
  ///
  /// In en, this message translates to:
  /// **'184 masters'**
  String get chipV2;

  /// No description provided for @chipT1.
  ///
  /// In en, this message translates to:
  /// **'Within 30 min'**
  String get chipT1;

  /// No description provided for @chipT2.
  ///
  /// In en, this message translates to:
  /// **'arrival time'**
  String get chipT2;

  /// No description provided for @catTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get catTitle;

  /// No description provided for @catAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catAll;

  /// No description provided for @promoOff.
  ///
  /// In en, this message translates to:
  /// **'20% OFF'**
  String get promoOff;

  /// No description provided for @promoTitle.
  ///
  /// In en, this message translates to:
  /// **'First order —\nwith a discount!'**
  String get promoTitle;

  /// No description provided for @promoLbl.
  ///
  /// In en, this message translates to:
  /// **'Promo code:'**
  String get promoLbl;

  /// No description provided for @howTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howTitle;

  /// No description provided for @s1t.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get s1t;

  /// No description provided for @s1s.
  ///
  /// In en, this message translates to:
  /// **'a service'**
  String get s1s;

  /// No description provided for @s2t.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get s2t;

  /// No description provided for @s2s.
  ///
  /// In en, this message translates to:
  /// **'online'**
  String get s2s;

  /// No description provided for @s3t.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get s3t;

  /// No description provided for @s3s.
  ///
  /// In en, this message translates to:
  /// **'after work'**
  String get s3s;

  /// No description provided for @popTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular masters'**
  String get popTitle;

  /// No description provided for @popAll.
  ///
  /// In en, this message translates to:
  /// **'All >'**
  String get popAll;

  /// No description provided for @profOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get profOrders;

  /// No description provided for @profFav.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get profFav;

  /// No description provided for @profSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get profSpent;

  /// No description provided for @svcCats.
  ///
  /// In en, this message translates to:
  /// **'Service categories'**
  String get svcCats;

  /// No description provided for @svcTrust.
  ///
  /// In en, this message translates to:
  /// **'Why people trust us'**
  String get svcTrust;

  /// No description provided for @catElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get catElectricity;

  /// No description provided for @catPlumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get catPlumbing;

  /// No description provided for @catFinishing.
  ///
  /// In en, this message translates to:
  /// **'Finishing'**
  String get catFinishing;

  /// No description provided for @catFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture & doors'**
  String get catFurniture;

  /// No description provided for @catSmartHome.
  ///
  /// In en, this message translates to:
  /// **'Smart home'**
  String get catSmartHome;

  /// No description provided for @catCctv.
  ///
  /// In en, this message translates to:
  /// **'CCTV'**
  String get catCctv;

  /// No description provided for @catCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get catCleaning;

  /// No description provided for @catAc.
  ///
  /// In en, this message translates to:
  /// **'Air conditioning'**
  String get catAc;

  /// No description provided for @catHeating.
  ///
  /// In en, this message translates to:
  /// **'Heating'**
  String get catHeating;

  /// No description provided for @catPainting.
  ///
  /// In en, this message translates to:
  /// **'Painting'**
  String get catPainting;

  /// No description provided for @catFlooring.
  ///
  /// In en, this message translates to:
  /// **'Floors & laminate'**
  String get catFlooring;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other services'**
  String get catOther;

  /// No description provided for @svc000.
  ///
  /// In en, this message translates to:
  /// **'Outlet installation'**
  String get svc000;

  /// No description provided for @svc001.
  ///
  /// In en, this message translates to:
  /// **'Switch replacement'**
  String get svc001;

  /// No description provided for @svc002.
  ///
  /// In en, this message translates to:
  /// **'Chandelier installation'**
  String get svc002;

  /// No description provided for @svc003.
  ///
  /// In en, this message translates to:
  /// **'Wiring'**
  String get svc003;

  /// No description provided for @svc004.
  ///
  /// In en, this message translates to:
  /// **'Electrical panel installation'**
  String get svc004;

  /// No description provided for @svc005.
  ///
  /// In en, this message translates to:
  /// **'Circuit breaker installation'**
  String get svc005;

  /// No description provided for @svc006.
  ///
  /// In en, this message translates to:
  /// **'Electrical diagnostics'**
  String get svc006;

  /// No description provided for @svc007.
  ///
  /// In en, this message translates to:
  /// **'Meter installation'**
  String get svc007;

  /// No description provided for @svc008.
  ///
  /// In en, this message translates to:
  /// **'Mixer replacement'**
  String get svc008;

  /// No description provided for @svc009.
  ///
  /// In en, this message translates to:
  /// **'Toilet installation'**
  String get svc009;

  /// No description provided for @svc010.
  ///
  /// In en, this message translates to:
  /// **'Drain cleaning'**
  String get svc010;

  /// No description provided for @svc011.
  ///
  /// In en, this message translates to:
  /// **'Sink installation'**
  String get svc011;

  /// No description provided for @svc012.
  ///
  /// In en, this message translates to:
  /// **'Pipe replacement'**
  String get svc012;

  /// No description provided for @svc013.
  ///
  /// In en, this message translates to:
  /// **'Boiler installation'**
  String get svc013;

  /// No description provided for @svc014.
  ///
  /// In en, this message translates to:
  /// **'Shower cabin repair'**
  String get svc014;

  /// No description provided for @svc015.
  ///
  /// In en, this message translates to:
  /// **'Water meter installation'**
  String get svc015;

  /// No description provided for @svc016.
  ///
  /// In en, this message translates to:
  /// **'Wall putty'**
  String get svc016;

  /// No description provided for @svc017.
  ///
  /// In en, this message translates to:
  /// **'Wall plastering'**
  String get svc017;

  /// No description provided for @svc018.
  ///
  /// In en, this message translates to:
  /// **'Wallpapering'**
  String get svc018;

  /// No description provided for @svc019.
  ///
  /// In en, this message translates to:
  /// **'Tile installation'**
  String get svc019;

  /// No description provided for @svc020.
  ///
  /// In en, this message translates to:
  /// **'Drywall installation'**
  String get svc020;

  /// No description provided for @svc021.
  ///
  /// In en, this message translates to:
  /// **'Reveals & openings'**
  String get svc021;

  /// No description provided for @svc022.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe assembly'**
  String get svc022;

  /// No description provided for @svc023.
  ///
  /// In en, this message translates to:
  /// **'Kitchen assembly'**
  String get svc023;

  /// No description provided for @svc024.
  ///
  /// In en, this message translates to:
  /// **'Interior door installation'**
  String get svc024;

  /// No description provided for @svc025.
  ///
  /// In en, this message translates to:
  /// **'Lock installation'**
  String get svc025;

  /// No description provided for @svc026.
  ///
  /// In en, this message translates to:
  /// **'Door adjustment'**
  String get svc026;

  /// No description provided for @svc027.
  ///
  /// In en, this message translates to:
  /// **'Shelf mounting'**
  String get svc027;

  /// No description provided for @svc028.
  ///
  /// In en, this message translates to:
  /// **'Video intercom installation'**
  String get svc028;

  /// No description provided for @svc029.
  ///
  /// In en, this message translates to:
  /// **'Smart lock installation'**
  String get svc029;

  /// No description provided for @svc030.
  ///
  /// In en, this message translates to:
  /// **'Motion sensor installation'**
  String get svc030;

  /// No description provided for @svc031.
  ///
  /// In en, this message translates to:
  /// **'Smart lighting installation'**
  String get svc031;

  /// No description provided for @svc032.
  ///
  /// In en, this message translates to:
  /// **'Smart home setup'**
  String get svc032;

  /// No description provided for @svc033.
  ///
  /// In en, this message translates to:
  /// **'Camera installation'**
  String get svc033;

  /// No description provided for @svc034.
  ///
  /// In en, this message translates to:
  /// **'DVR installation'**
  String get svc034;

  /// No description provided for @svc035.
  ///
  /// In en, this message translates to:
  /// **'Camera cable routing'**
  String get svc035;

  /// No description provided for @svc036.
  ///
  /// In en, this message translates to:
  /// **'Remote access setup'**
  String get svc036;

  /// No description provided for @svc037.
  ///
  /// In en, this message translates to:
  /// **'CCTV maintenance'**
  String get svc037;

  /// No description provided for @svc038.
  ///
  /// In en, this message translates to:
  /// **'Deep cleaning'**
  String get svc038;

  /// No description provided for @svc039.
  ///
  /// In en, this message translates to:
  /// **'Post-renovation cleaning'**
  String get svc039;

  /// No description provided for @svc040.
  ///
  /// In en, this message translates to:
  /// **'Window washing'**
  String get svc040;

  /// No description provided for @svc041.
  ///
  /// In en, this message translates to:
  /// **'Upholstery cleaning'**
  String get svc041;

  /// No description provided for @svc042.
  ///
  /// In en, this message translates to:
  /// **'Office cleaning'**
  String get svc042;

  /// No description provided for @svc043.
  ///
  /// In en, this message translates to:
  /// **'Kitchen cleaning'**
  String get svc043;

  /// No description provided for @svc044.
  ///
  /// In en, this message translates to:
  /// **'AC installation'**
  String get svc044;

  /// No description provided for @svc045.
  ///
  /// In en, this message translates to:
  /// **'AC cleaning'**
  String get svc045;

  /// No description provided for @svc046.
  ///
  /// In en, this message translates to:
  /// **'Refrigerant refill'**
  String get svc046;

  /// No description provided for @svc047.
  ///
  /// In en, this message translates to:
  /// **'AC repair'**
  String get svc047;

  /// No description provided for @svc048.
  ///
  /// In en, this message translates to:
  /// **'AC removal'**
  String get svc048;

  /// No description provided for @svc049.
  ///
  /// In en, this message translates to:
  /// **'Radiator installation'**
  String get svc049;

  /// No description provided for @svc050.
  ///
  /// In en, this message translates to:
  /// **'Radiator replacement'**
  String get svc050;

  /// No description provided for @svc051.
  ///
  /// In en, this message translates to:
  /// **'Heating system flush'**
  String get svc051;

  /// No description provided for @svc052.
  ///
  /// In en, this message translates to:
  /// **'Boiler installation'**
  String get svc052;

  /// No description provided for @svc053.
  ///
  /// In en, this message translates to:
  /// **'Boiler repair'**
  String get svc053;

  /// No description provided for @svc054.
  ///
  /// In en, this message translates to:
  /// **'Underfloor heating'**
  String get svc054;

  /// No description provided for @svc055.
  ///
  /// In en, this message translates to:
  /// **'Wall painting'**
  String get svc055;

  /// No description provided for @svc056.
  ///
  /// In en, this message translates to:
  /// **'Ceiling painting'**
  String get svc056;

  /// No description provided for @svc057.
  ///
  /// In en, this message translates to:
  /// **'Facade painting'**
  String get svc057;

  /// No description provided for @svc058.
  ///
  /// In en, this message translates to:
  /// **'Pipe & radiator painting'**
  String get svc058;

  /// No description provided for @svc059.
  ///
  /// In en, this message translates to:
  /// **'Decorative painting'**
  String get svc059;

  /// No description provided for @svc060.
  ///
  /// In en, this message translates to:
  /// **'Laminate installation'**
  String get svc060;

  /// No description provided for @svc061.
  ///
  /// In en, this message translates to:
  /// **'Linoleum installation'**
  String get svc061;

  /// No description provided for @svc062.
  ///
  /// In en, this message translates to:
  /// **'Floor screed'**
  String get svc062;

  /// No description provided for @svc063.
  ///
  /// In en, this message translates to:
  /// **'Parquet installation'**
  String get svc063;

  /// No description provided for @svc064.
  ///
  /// In en, this message translates to:
  /// **'Floor repair'**
  String get svc064;

  /// No description provided for @svc065.
  ///
  /// In en, this message translates to:
  /// **'Self-leveling floor'**
  String get svc065;

  /// No description provided for @svc066.
  ///
  /// In en, this message translates to:
  /// **'Minor repairs'**
  String get svc066;

  /// No description provided for @svc067.
  ///
  /// In en, this message translates to:
  /// **'Curtain rod mounting'**
  String get svc067;

  /// No description provided for @svc068.
  ///
  /// In en, this message translates to:
  /// **'Mirror installation'**
  String get svc068;

  /// No description provided for @svc069.
  ///
  /// In en, this message translates to:
  /// **'TV wall mount'**
  String get svc069;

  /// No description provided for @svc070.
  ///
  /// In en, this message translates to:
  /// **'Accessory assembly & installation'**
  String get svc070;

  /// No description provided for @shopCatAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get shopCatAll;

  /// No description provided for @shopCatPower.
  ///
  /// In en, this message translates to:
  /// **'Power tools'**
  String get shopCatPower;

  /// No description provided for @shopCatHand.
  ///
  /// In en, this message translates to:
  /// **'Hand tools'**
  String get shopCatHand;

  /// No description provided for @masterProfElectrician.
  ///
  /// In en, this message translates to:
  /// **'Electrician'**
  String get masterProfElectrician;

  /// No description provided for @masterProfPlumber.
  ///
  /// In en, this message translates to:
  /// **'Plumber'**
  String get masterProfPlumber;

  /// No description provided for @masterProfRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get masterProfRepair;

  /// No description provided for @masterProfCarpenter.
  ///
  /// In en, this message translates to:
  /// **'Carpenter'**
  String get masterProfCarpenter;

  /// No description provided for @masterProfConstruction.
  ///
  /// In en, this message translates to:
  /// **'Construction'**
  String get masterProfConstruction;

  /// No description provided for @masterProfAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get masterProfAuto;

  /// No description provided for @productAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'{productName} added to cart'**
  String productAddedToCart(String productName);

  /// No description provided for @orderServiceGeneric.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get orderServiceGeneric;

  /// No description provided for @freeTripVisit.
  ///
  /// In en, this message translates to:
  /// **'Free on-site visit'**
  String get freeTripVisit;

  /// No description provided for @serviceInCategory.
  ///
  /// In en, this message translates to:
  /// **'Service in \"{categoryName}\"'**
  String serviceInCategory(String categoryName);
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
      <String>['en', 'ru', 'tg'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'tg':
      return AppLocalizationsTg();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
