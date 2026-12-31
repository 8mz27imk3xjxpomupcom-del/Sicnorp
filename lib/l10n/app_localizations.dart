import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get appTitle;

  /// No description provided for @tabKeypad.
  ///
  /// In en, this message translates to:
  /// **'Keypad'**
  String get tabKeypad;

  /// No description provided for @tabRecents.
  ///
  /// In en, this message translates to:
  /// **'Recents'**
  String get tabRecents;

  /// No description provided for @tabContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get tabContacts;

  /// No description provided for @pasteFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get pasteFromClipboard;

  /// No description provided for @clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty'**
  String get clipboardEmpty;

  /// No description provided for @enterPhoneOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Phone number or email'**
  String get enterPhoneOrEmail;

  /// No description provided for @switchToEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get switchToEmail;

  /// No description provided for @switchToKeypad.
  ///
  /// In en, this message translates to:
  /// **'Keypad'**
  String get switchToKeypad;

  /// No description provided for @btnAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get btnAccept;

  /// No description provided for @btnDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get btnDecline;

  /// No description provided for @btnSicnorp.
  ///
  /// In en, this message translates to:
  /// **'Sicnorp'**
  String get btnSicnorp;

  /// No description provided for @btnPapip.
  ///
  /// In en, this message translates to:
  /// **'Papip'**
  String get btnPapip;

  /// No description provided for @incomingCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming VoIP call'**
  String get incomingCall;

  /// No description provided for @invertedIncomingCall.
  ///
  /// In en, this message translates to:
  /// **'Sicnorped! Call reversed back to you'**
  String get invertedIncomingCall;

  /// No description provided for @outgoingCall.
  ///
  /// In en, this message translates to:
  /// **'Calling...'**
  String get outgoingCall;

  /// No description provided for @invertedOutgoingCall.
  ///
  /// In en, this message translates to:
  /// **'Sicnorped • Outgoing'**
  String get invertedOutgoingCall;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @incoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get incoming;

  /// No description provided for @outgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get outgoing;

  /// No description provided for @paklonkTag.
  ///
  /// In en, this message translates to:
  /// **'Papip'**
  String get paklonkTag;

  /// No description provided for @sicnorpTag.
  ///
  /// In en, this message translates to:
  /// **'Sicnorp'**
  String get sicnorpTag;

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

  /// No description provided for @noRecents.
  ///
  /// In en, this message translates to:
  /// **'No recent calls yet'**
  String get noRecents;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All calls'**
  String get filterAll;

  /// No description provided for @filterMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed only'**
  String get filterMissed;

  /// No description provided for @bannerSpamTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email to keep VoIP calls secure and help friends find you easily.'**
  String get bannerSpamTitle;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @verifyNow.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyNow;

  /// No description provided for @bannerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a display name and phone hash so others can reach you.'**
  String get bannerProfileTitle;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addFavoriteContacts.
  ///
  /// In en, this message translates to:
  /// **'Add favorite contacts'**
  String get addFavoriteContacts;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @noContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet. Tap + to add by email or phone.'**
  String get noContacts;

  /// No description provided for @addContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContactTitle;

  /// No description provided for @contactNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get contactNameLabel;

  /// No description provided for @contactIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or phone number'**
  String get contactIdentifierLabel;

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

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'No registered user matches that email or phone'**
  String get userNotFound;

  /// No description provided for @cannotCallSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot call your own account'**
  String get cannotCallSelf;

  /// No description provided for @menuSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get menuSelect;

  /// No description provided for @menuStorage.
  ///
  /// In en, this message translates to:
  /// **'Sync contacts'**
  String get menuStorage;

  /// No description provided for @menuQr.
  ///
  /// In en, this message translates to:
  /// **'Show my ID'**
  String get menuQr;

  /// No description provided for @menuFavoritesList.
  ///
  /// In en, this message translates to:
  /// **'View favorites'**
  String get menuFavoritesList;

  /// No description provided for @menuClearRecents.
  ///
  /// In en, this message translates to:
  /// **'Clear recents'**
  String get menuClearRecents;

  /// No description provided for @menuSpeedDial.
  ///
  /// In en, this message translates to:
  /// **'Speed dial'**
  String get menuSpeedDial;

  /// No description provided for @menuOpenKeypad.
  ///
  /// In en, this message translates to:
  /// **'Open to keypad'**
  String get menuOpenKeypad;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// No description provided for @callSettings.
  ///
  /// In en, this message translates to:
  /// **'Call settings'**
  String get callSettings;

  /// No description provided for @sectionCallAssist.
  ///
  /// In en, this message translates to:
  /// **'Call assist'**
  String get sectionCallAssist;

  /// No description provided for @autoConnectOnSicnorp.
  ///
  /// In en, this message translates to:
  /// **'Auto-connect on Sicnorp'**
  String get autoConnectOnSicnorp;

  /// No description provided for @autoConnectOnSicnorpSub.
  ///
  /// In en, this message translates to:
  /// **'Connect audio immediately if the callee taps Sicnorp'**
  String get autoConnectOnSicnorpSub;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Language'**
  String get sectionAppearance;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @langSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get langSystem;

  /// No description provided for @langRu.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get langRu;

  /// No description provided for @langEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEn;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark (One UI Black)'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @openToKeypadSub.
  ///
  /// In en, this message translates to:
  /// **'Launch app directly on Keypad tab'**
  String get openToKeypadSub;

  /// No description provided for @sectionBlocking.
  ///
  /// In en, this message translates to:
  /// **'Security & Privacy'**
  String get sectionBlocking;

  /// No description provided for @spamProtection.
  ///
  /// In en, this message translates to:
  /// **'Caller ID & SHA-256 lookup'**
  String get spamProtection;

  /// No description provided for @bindPhone.
  ///
  /// In en, this message translates to:
  /// **'Bind phone number (hashed)'**
  String get bindPhone;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone (+79991234567)'**
  String get phoneNumberLabel;

  /// No description provided for @phoneBound.
  ///
  /// In en, this message translates to:
  /// **'Phone hash updated'**
  String get phoneBound;

  /// No description provided for @sectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get sectionAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password (min 6 chars)'**
  String get passwordLabel;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get displayNameLabel;

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// No description provided for @speaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get speaker;

  /// No description provided for @keypad.
  ///
  /// In en, this message translates to:
  /// **'Keypad'**
  String get keypad;

  /// No description provided for @endCall.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endCall;

  /// No description provided for @aboutPhone.
  ///
  /// In en, this message translates to:
  /// **'About Phone VoIP'**
  String get aboutPhone;

  /// No description provided for @aboutPhoneSub.
  ///
  /// In en, this message translates to:
  /// **'WebRTC DTLS-SRTP • Free Spark + Worker'**
  String get aboutPhoneSub;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionsTitle;

  /// No description provided for @permissionsSub.
  ///
  /// In en, this message translates to:
  /// **'Microphone & Notifications'**
  String get permissionsSub;

  /// No description provided for @verificationSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent'**
  String get verificationSent;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchHint;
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
      <String>['en', 'ru'].contains(locale.languageCode);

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
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
