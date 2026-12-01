import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'rise_strings_en.dart';
import 'rise_strings_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of RiseStrings
/// returned by `RiseStrings.of(context)`.
///
/// Applications need to include `RiseStrings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/rise_strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: RiseStrings.localizationsDelegates,
///   supportedLocales: RiseStrings.supportedLocales,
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
/// be consistent with the languages listed in the RiseStrings.supportedLocales
/// property.
abstract class RiseStrings {
  RiseStrings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static RiseStrings of(BuildContext context) {
    return Localizations.of<RiseStrings>(context, RiseStrings)!;
  }

  static const LocalizationsDelegate<RiseStrings> delegate =
      _RiseStringsDelegate();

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
    Locale('pt'),
  ];

  /// No description provided for @actionTryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get actionTryAgain;

  /// No description provided for @actionSignOut.
  ///
  /// In pt, this message translates to:
  /// **'Terminar sessão'**
  String get actionSignOut;

  /// No description provided for @actionContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get actionContinue;

  /// No description provided for @actionBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get actionBack;

  /// No description provided for @actionUpdate.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar a app'**
  String get actionUpdate;

  /// No description provided for @errorNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Sem ligação ao servidor. Verifique a internet e tente de novo. O que escreveu fica guardado.'**
  String get errorNetwork;

  /// No description provided for @errorGeneric.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível concluir agora. Tente de novo dentro de momentos.'**
  String get errorGeneric;

  /// No description provided for @stateLoading.
  ///
  /// In pt, this message translates to:
  /// **'A carregar…'**
  String get stateLoading;

  /// No description provided for @stateErrorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar'**
  String get stateErrorTitle;

  /// No description provided for @stateErrorBody.
  ///
  /// In pt, this message translates to:
  /// **'Verifique a ligação à internet e tente de novo.'**
  String get stateErrorBody;

  /// No description provided for @stateOffline.
  ///
  /// In pt, this message translates to:
  /// **'Sem internet. Mostramos os últimos dados guardados.'**
  String get stateOffline;

  /// No description provided for @stateEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há nada aqui'**
  String get stateEmptyTitle;

  /// No description provided for @stateNoPermissionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem acesso a este ecrã'**
  String get stateNoPermissionTitle;

  /// No description provided for @stateNoPermissionBody.
  ///
  /// In pt, this message translates to:
  /// **'A sua conta não tem a função necessária. Peça acesso a quem gere a sua conta na Rise.'**
  String get stateNoPermissionBody;

  /// No description provided for @updateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Esta versão da app já não funciona'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In pt, this message translates to:
  /// **'Instale a versão {version} ou mais recente para continuar. Os seus dados ficam guardados.'**
  String updateBody(String version);

  /// No description provided for @updateBodyNoVersion.
  ///
  /// In pt, this message translates to:
  /// **'Instale a versão mais recente para continuar. Os seus dados ficam guardados.'**
  String get updateBodyNoVersion;

  /// No description provided for @signInTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entrar ou criar conta'**
  String get signInTitle;

  /// No description provided for @signInTitleShort.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get signInTitleShort;

  /// No description provided for @phoneLabel.
  ///
  /// In pt, this message translates to:
  /// **'Número de telefone'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In pt, this message translates to:
  /// **'9 dígitos, por exemplo 84 123 4567'**
  String get phoneHint;

  /// No description provided for @emailLabel.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In pt, this message translates to:
  /// **'Por exemplo nome@empresa.co.mz'**
  String get emailHint;

  /// No description provided for @channelNoteWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'Vamos enviar um código por WhatsApp. Se não chegar, enviamos por SMS.'**
  String get channelNoteWhatsapp;

  /// No description provided for @channelNoteEmail.
  ///
  /// In pt, this message translates to:
  /// **'Vamos enviar um código para este email.'**
  String get channelNoteEmail;

  /// No description provided for @useEmail.
  ///
  /// In pt, this message translates to:
  /// **'Usar email'**
  String get useEmail;

  /// No description provided for @usePhone.
  ///
  /// In pt, this message translates to:
  /// **'Usar número de telefone'**
  String get usePhone;

  /// No description provided for @requestCode.
  ///
  /// In pt, this message translates to:
  /// **'Receber código'**
  String get requestCode;

  /// No description provided for @requesting.
  ///
  /// In pt, this message translates to:
  /// **'A enviar…'**
  String get requesting;

  /// No description provided for @tabPhone.
  ///
  /// In pt, this message translates to:
  /// **'Telefone'**
  String get tabPhone;

  /// No description provided for @tabEmail.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get tabEmail;

  /// No description provided for @codeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Introduza o código'**
  String get codeTitle;

  /// No description provided for @codeSentWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'Enviámos um código de {length} dígitos por WhatsApp para {target}.'**
  String codeSentWhatsapp(int length, String target);

  /// No description provided for @codeSentSms.
  ///
  /// In pt, this message translates to:
  /// **'Enviámos um código de {length} dígitos por SMS para {target}.'**
  String codeSentSms(int length, String target);

  /// No description provided for @codeSentEmail.
  ///
  /// In pt, this message translates to:
  /// **'Enviámos um código de {length} dígitos para {target}.'**
  String codeSentEmail(int length, String target);

  /// No description provided for @changePhone.
  ///
  /// In pt, this message translates to:
  /// **'Alterar número'**
  String get changePhone;

  /// No description provided for @changeEmail.
  ///
  /// In pt, this message translates to:
  /// **'Alterar email'**
  String get changeEmail;

  /// No description provided for @codeFieldLabel.
  ///
  /// In pt, this message translates to:
  /// **'Código de {length} dígitos'**
  String codeFieldLabel(int length);

  /// No description provided for @confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @confirming.
  ///
  /// In pt, this message translates to:
  /// **'A confirmar…'**
  String get confirming;

  /// No description provided for @resendIn.
  ///
  /// In pt, this message translates to:
  /// **'Pode pedir outro código em {time}'**
  String resendIn(String time);

  /// No description provided for @resend.
  ///
  /// In pt, this message translates to:
  /// **'Reenviar código'**
  String get resend;

  /// No description provided for @useSms.
  ///
  /// In pt, this message translates to:
  /// **'Receber por SMS'**
  String get useSms;

  /// No description provided for @codeResent.
  ///
  /// In pt, this message translates to:
  /// **'Enviámos um código novo.'**
  String get codeResent;

  /// No description provided for @codeWrong.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Código errado. Tem mais 1 tentativa.} other{Código errado. Tem mais {count} tentativas.}}'**
  String codeWrong(int count);

  /// No description provided for @codeLocked.
  ///
  /// In pt, this message translates to:
  /// **'Demasiadas tentativas erradas. Pode tentar de novo em {time}.'**
  String codeLocked(String time);

  /// No description provided for @codeLockedOver.
  ///
  /// In pt, this message translates to:
  /// **'Já pode tentar de novo. Peça um código novo.'**
  String get codeLockedOver;

  /// No description provided for @codeExpired.
  ///
  /// In pt, this message translates to:
  /// **'O código expirou. Peça um código novo.'**
  String get codeExpired;

  /// No description provided for @tooManyRequests.
  ///
  /// In pt, this message translates to:
  /// **'Já pediu vários códigos. Pode pedir outro em {time}.'**
  String tooManyRequests(String time);

  /// No description provided for @invalidPhone.
  ///
  /// In pt, this message translates to:
  /// **'Este número não é válido. Use um celular de Moçambique: 9 dígitos a começar por 84, 85, 86 ou 87.'**
  String get invalidPhone;

  /// No description provided for @invalidEmail.
  ///
  /// In pt, this message translates to:
  /// **'Este email não é válido. Verifique se está bem escrito.'**
  String get invalidEmail;

  /// No description provided for @userBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Esta conta está bloqueada. Contacte o apoio da Rise para saber porquê.'**
  String get userBlocked;

  /// No description provided for @sessionEnded.
  ///
  /// In pt, this message translates to:
  /// **'A sessão terminou. Entre de novo para continuar.'**
  String get sessionEnded;

  /// No description provided for @nameTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como se chama?'**
  String get nameTitle;

  /// No description provided for @nameBody.
  ///
  /// In pt, this message translates to:
  /// **'A loja e o estafeta só veem o seu primeiro nome.'**
  String get nameBody;

  /// No description provided for @nameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Primeiro nome'**
  String get nameLabel;

  /// No description provided for @nameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o seu primeiro nome.'**
  String get nameRequired;

  /// No description provided for @saving.
  ///
  /// In pt, this message translates to:
  /// **'A guardar…'**
  String get saving;

  /// No description provided for @customerHomeGreeting.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {name}'**
  String customerHomeGreeting(String name);

  /// No description provided for @customerHomeBody.
  ///
  /// In pt, this message translates to:
  /// **'A sua conta está pronta. As lojas e os pedidos chegam a esta app nas próximas versões.'**
  String get customerHomeBody;

  /// No description provided for @signedInWith.
  ///
  /// In pt, this message translates to:
  /// **'Sessão iniciada com {target}.'**
  String signedInWith(String target);

  /// No description provided for @courierHoldTitle.
  ///
  /// In pt, this message translates to:
  /// **'O registo de estafeta abre na próxima versão'**
  String get courierHoldTitle;

  /// No description provided for @courierHoldBody.
  ///
  /// In pt, this message translates to:
  /// **'A sua conta está criada. Quando a app atualizar, faça aqui o registo para começar a fazer entregas.'**
  String get courierHoldBody;

  /// No description provided for @courierApprovedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Está aprovado como estafeta'**
  String get courierApprovedTitle;

  /// No description provided for @courierApprovedBody.
  ///
  /// In pt, this message translates to:
  /// **'As entregas aparecem nesta app a partir da próxima versão.'**
  String get courierApprovedBody;

  /// No description provided for @merchantTagline.
  ///
  /// In pt, this message translates to:
  /// **'Para a equipa da loja'**
  String get merchantTagline;

  /// No description provided for @merchantRemember.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho fica com a sessão iniciada durante 30 dias.'**
  String get merchantRemember;

  /// No description provided for @noAccessTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem acesso a nenhuma loja'**
  String get noAccessTitle;

  /// No description provided for @noAccessBody.
  ///
  /// In pt, this message translates to:
  /// **'{target} não está ligado a nenhuma loja na Rise. Peça ao dono da loja para o convidar e depois entre de novo.'**
  String noAccessBody(String target);

  /// No description provided for @noAccessAction.
  ///
  /// In pt, this message translates to:
  /// **'Entrar com outro número ou email'**
  String get noAccessAction;

  /// No description provided for @merchantHomeGreeting.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {name}'**
  String merchantHomeGreeting(String name);

  /// No description provided for @merchantHomeBody.
  ///
  /// In pt, this message translates to:
  /// **'Os pedidos da loja aparecem aqui a partir da próxima versão da app.'**
  String get merchantHomeBody;

  /// No description provided for @merchantSignedInUntil.
  ///
  /// In pt, this message translates to:
  /// **'Sessão iniciada neste aparelho até {date}.'**
  String merchantSignedInUntil(String date);
}

class _RiseStringsDelegate extends LocalizationsDelegate<RiseStrings> {
  const _RiseStringsDelegate();

  @override
  Future<RiseStrings> load(Locale locale) {
    return SynchronousFuture<RiseStrings>(lookupRiseStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_RiseStringsDelegate old) => false;
}

RiseStrings lookupRiseStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return RiseStringsEn();
    case 'pt':
      return RiseStringsPt();
  }

  throw FlutterError(
    'RiseStrings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
