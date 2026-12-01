// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'rise_strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class RiseStringsEn extends RiseStrings {
  RiseStringsEn([String locale = 'en']) : super(locale);

  @override
  String get actionTryAgain => 'Try again';

  @override
  String get actionSignOut => 'Sign out';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionBack => 'Back';

  @override
  String get actionUpdate => 'Update the app';

  @override
  String get errorNetwork =>
      'Can\'t reach the server. Check your internet and try again. What you typed is kept.';

  @override
  String get errorGeneric =>
      'That didn\'t work just now. Try again in a moment.';

  @override
  String get stateLoading => 'Loading…';

  @override
  String get stateErrorTitle => 'Couldn\'t load this';

  @override
  String get stateErrorBody => 'Check your internet connection and try again.';

  @override
  String get stateOffline => 'No internet. Showing the last saved data.';

  @override
  String get stateEmptyTitle => 'Nothing here yet';

  @override
  String get stateNoPermissionTitle => 'You can\'t open this screen';

  @override
  String get stateNoPermissionBody =>
      'Your account doesn\'t have the role this needs. Ask whoever manages your Rise account for access.';

  @override
  String get updateTitle => 'This version of the app no longer works';

  @override
  String updateBody(String version) {
    return 'Install version $version or newer to continue. Your data is kept.';
  }

  @override
  String get updateBodyNoVersion =>
      'Install the latest version to continue. Your data is kept.';

  @override
  String get signInTitle => 'Sign in or create an account';

  @override
  String get signInTitleShort => 'Sign in';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHint => '9 digits, for example 84 123 4567';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'For example name@company.co.mz';

  @override
  String get channelNoteWhatsapp =>
      'We\'ll send a code by WhatsApp. If it doesn\'t arrive, we send it by SMS.';

  @override
  String get channelNoteEmail => 'We\'ll send a code to this email.';

  @override
  String get useEmail => 'Use email';

  @override
  String get usePhone => 'Use phone number';

  @override
  String get requestCode => 'Get code';

  @override
  String get requesting => 'Sending…';

  @override
  String get tabPhone => 'Phone';

  @override
  String get tabEmail => 'Email';

  @override
  String get codeTitle => 'Enter the code';

  @override
  String codeSentWhatsapp(int length, String target) {
    return 'We sent a $length-digit code by WhatsApp to $target.';
  }

  @override
  String codeSentSms(int length, String target) {
    return 'We sent a $length-digit code by SMS to $target.';
  }

  @override
  String codeSentEmail(int length, String target) {
    return 'We sent a $length-digit code to $target.';
  }

  @override
  String get changePhone => 'Change number';

  @override
  String get changeEmail => 'Change email';

  @override
  String codeFieldLabel(int length) {
    return '$length-digit code';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get confirming => 'Checking…';

  @override
  String resendIn(String time) {
    return 'You can ask for another code in $time';
  }

  @override
  String get resend => 'Resend code';

  @override
  String get useSms => 'Get it by SMS';

  @override
  String get codeResent => 'We sent a new code.';

  @override
  String codeWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wrong code. $count attempts left.',
      one: 'Wrong code. 1 attempt left.',
    );
    return '$_temp0';
  }

  @override
  String codeLocked(String time) {
    return 'Too many wrong attempts. You can try again in $time.';
  }

  @override
  String get codeLockedOver => 'You can try again now. Ask for a new code.';

  @override
  String get codeExpired => 'The code has expired. Ask for a new one.';

  @override
  String tooManyRequests(String time) {
    return 'You\'ve asked for several codes. You can ask for another in $time.';
  }

  @override
  String get invalidPhone =>
      'This number isn\'t valid. Use a Mozambican mobile: 9 digits starting with 84, 85, 86 or 87.';

  @override
  String get invalidEmail =>
      'This email isn\'t valid. Check how it\'s written.';

  @override
  String get userBlocked =>
      'This account is blocked. Contact Rise support to find out why.';

  @override
  String get sessionEnded => 'Your session ended. Sign in again to continue.';

  @override
  String get nameTitle => 'What\'s your first name?';

  @override
  String get nameBody => 'The store and the courier only see your first name.';

  @override
  String get nameLabel => 'First name';

  @override
  String get nameRequired => 'Write your first name.';

  @override
  String get saving => 'Saving…';

  @override
  String customerHomeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get customerHomeBody =>
      'Your account is ready. Stores and orders arrive in this app in the next versions.';

  @override
  String signedInWith(String target) {
    return 'Signed in with $target.';
  }

  @override
  String get courierHoldTitle => 'Courier sign-up opens in the next version';

  @override
  String get courierHoldBody =>
      'Your account is ready. When the app updates, apply here to start delivering.';

  @override
  String get courierApprovedTitle => 'You\'re an approved courier';

  @override
  String get courierApprovedBody =>
      'Deliveries appear in this app from the next version.';

  @override
  String get merchantTagline => 'For the store team';

  @override
  String get merchantRemember => 'This device stays signed in for 30 days.';

  @override
  String get noAccessTitle => 'No access to any store';

  @override
  String noAccessBody(String target) {
    return '$target isn\'t linked to any store on Rise. Ask the store owner to invite you, then sign in again.';
  }

  @override
  String get noAccessAction => 'Sign in with another number or email';

  @override
  String merchantHomeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get merchantHomeBody =>
      'The store\'s orders appear here from the next version of the app.';

  @override
  String merchantSignedInUntil(String date) {
    return 'Signed in on this device until $date.';
  }
}
