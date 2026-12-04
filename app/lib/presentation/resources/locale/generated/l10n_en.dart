// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SEn extends S {
  SEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'RS Base';

  @override
  String get cookiesTitle => 'This website uses cookies';

  @override
  String get cookiesAcceptCTA => 'Accept';

  @override
  String get cookiesBody =>
      'We use cookies to personalise content and ads, to provide social media features and to analyse our traffic. We also share information about your use of our site with our social media, advertising and analytics partners who may combine it with other information that you’ve provided to them or that they’ve collected from your use of their services.';

  @override
  String get noConnection => 'No connection';

  @override
  String get retry => 'Retry';

  @override
  String get pleaseTryAgainLaterWeArenworkingToFixTheIssue =>
      'Please try again later, we are\nworking to fix the issue.';

  @override
  String get sorryWeDidntFindAnyProduct => 'Sorry we didn\'t find any product';

  @override
  String get ctaLogin => 'Login';

  @override
  String get ctaSignUp => 'Sign Up';

  @override
  String get labelEmail => 'Email';

  @override
  String get labelPassword => 'Password';

  @override
  String get labelConfirmPassword => 'Confirm Password';

  @override
  String get errorPasswordsDoNotMatch => 'Passwords do not match.';

  @override
  String get passwordInstructions =>
      'Min 8 characters long: 1 uppercase letter, 1 lowercase letter, 1 number, and 1 special character.';

  @override
  String get labelAgreeToTerms => 'I agree to the Terms and Conditions';

  @override
  String get errorEmailRequired => 'Email is required.';

  @override
  String get errorPasswordRequired => 'Password is required.';

  @override
  String get titleLogin => 'Login';

  @override
  String get titleSignUp => 'Sign Up';

  @override
  String get titleLoginSubtitle =>
      'Use your email and password to login to your account.';

  @override
  String get titleSignUpSubtitle =>
      'Create an account using your email and password.';

  @override
  String get errorEmailInvalid => 'Please enter a valid email address.';

  @override
  String get errorPasswordWeak => 'Password is too weak.';

  @override
  String get loginErrorInvalidCredentials => 'Invalid email or password.';

  @override
  String get hintTermsAndConditions =>
      'This should open the terms and conditions URL.';

  @override
  String get debugModeLabel => 'DEV';

  @override
  String get debugModeResetApp => 'RESET';

  @override
  String get debugModeResetAppTitle => 'Reset App';

  @override
  String get debugModeResetAppMessage =>
      'Are you sure you want to reset the app?';

  @override
  String get debugModeCancel => 'Cancel';

  @override
  String get debugModeConfirm => 'Confirm';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Start';

  @override
  String get onboardingPage1Title => 'Welcome';

  @override
  String get onboardingPage1Description =>
      'This is the first page of the onboarding flow';

  @override
  String get onboardingPage2Title => 'Discover';

  @override
  String get onboardingPage2Description =>
      'This is the second page of the onboarding flow';

  @override
  String get onboardingPage3Title => 'Connect';

  @override
  String get onboardingPage3Description =>
      'This is the third page of the onboarding flow';

  @override
  String get onboardingPage4Title => 'Get Started';

  @override
  String get onboardingPage4Description =>
      'This is the fourth page of the onboarding flow';

  @override
  String onboardingPageIndicator(Object currentPage, Object totalPages) {
    return 'Page $currentPage of $totalPages';
  }
}
