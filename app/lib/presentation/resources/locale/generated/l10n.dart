import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_en.dart';
import 'l10n_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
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
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S of(BuildContext context) {
    return Localizations.of<S>(context, S)!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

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
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'RS Base'**
  String get appName;

  /// No description provided for @cookiesTitle.
  ///
  /// In en, this message translates to:
  /// **'This website uses cookies'**
  String get cookiesTitle;

  /// No description provided for @cookiesAcceptCTA.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get cookiesAcceptCTA;

  /// No description provided for @cookiesBody.
  ///
  /// In en, this message translates to:
  /// **'We use cookies to personalise content and ads, to provide social media features and to analyse our traffic. We also share information about your use of our site with our social media, advertising and analytics partners who may combine it with other information that you’ve provided to them or that they’ve collected from your use of their services.'**
  String get cookiesBody;

  /// No description provided for @noConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get noConnection;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @pleaseTryAgainLaterWeArenworkingToFixTheIssue.
  ///
  /// In en, this message translates to:
  /// **'Please try again later, we are\nworking to fix the issue.'**
  String get pleaseTryAgainLaterWeArenworkingToFixTheIssue;

  /// No description provided for @sorryWeDidntFindAnyProduct.
  ///
  /// In en, this message translates to:
  /// **'Sorry we didn\'t find any product'**
  String get sorryWeDidntFindAnyProduct;

  /// No description provided for @ctaLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get ctaLogin;

  /// No description provided for @ctaSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get ctaSignUp;

  /// No description provided for @labelEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get labelEmail;

  /// No description provided for @labelPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get labelPassword;

  /// No description provided for @labelConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get labelConfirmPassword;

  /// No description provided for @errorPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get errorPasswordsDoNotMatch;

  /// No description provided for @passwordInstructions.
  ///
  /// In en, this message translates to:
  /// **'Min 8 characters long: 1 uppercase letter, 1 lowercase letter, 1 number, and 1 special character.'**
  String get passwordInstructions;

  /// No description provided for @labelAgreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms and Conditions'**
  String get labelAgreeToTerms;

  /// No description provided for @errorEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get errorEmailRequired;

  /// No description provided for @errorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get errorPasswordRequired;

  /// No description provided for @titleLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get titleLogin;

  /// No description provided for @titleSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get titleSignUp;

  /// No description provided for @titleLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your email and password to login to your account.'**
  String get titleLoginSubtitle;

  /// No description provided for @titleSignUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account using your email and password.'**
  String get titleSignUpSubtitle;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak.'**
  String get errorPasswordWeak;

  /// No description provided for @loginErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get loginErrorInvalidCredentials;

  /// No description provided for @hintTermsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'This should open the terms and conditions URL.'**
  String get hintTermsAndConditions;

  /// No description provided for @debugModeLabel.
  ///
  /// In en, this message translates to:
  /// **'DEV'**
  String get debugModeLabel;

  /// No description provided for @debugModeResetApp.
  ///
  /// In en, this message translates to:
  /// **'RESET'**
  String get debugModeResetApp;

  /// No description provided for @debugModeResetAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset App'**
  String get debugModeResetAppTitle;

  /// No description provided for @debugModeResetAppMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset the app?'**
  String get debugModeResetAppMessage;

  /// No description provided for @debugModeCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get debugModeCancel;

  /// No description provided for @debugModeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get debugModeConfirm;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get onboardingStart;

  /// No description provided for @onboardingPage1Title.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get onboardingPage1Title;

  /// No description provided for @onboardingPage1Description.
  ///
  /// In en, this message translates to:
  /// **'This is the first page of the onboarding flow'**
  String get onboardingPage1Description;

  /// No description provided for @onboardingPage2Title.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get onboardingPage2Title;

  /// No description provided for @onboardingPage2Description.
  ///
  /// In en, this message translates to:
  /// **'This is the second page of the onboarding flow'**
  String get onboardingPage2Description;

  /// No description provided for @onboardingPage3Title.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get onboardingPage3Title;

  /// No description provided for @onboardingPage3Description.
  ///
  /// In en, this message translates to:
  /// **'This is the third page of the onboarding flow'**
  String get onboardingPage3Description;

  /// No description provided for @onboardingPage4Title.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingPage4Title;

  /// No description provided for @onboardingPage4Description.
  ///
  /// In en, this message translates to:
  /// **'This is the fourth page of the onboarding flow'**
  String get onboardingPage4Description;

  /// No description provided for @onboardingPageIndicator.
  ///
  /// In en, this message translates to:
  /// **'Page {currentPage} of {totalPages}'**
  String onboardingPageIndicator(Object currentPage, Object totalPages);
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SEn();
    case 'es':
      return SEs();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
