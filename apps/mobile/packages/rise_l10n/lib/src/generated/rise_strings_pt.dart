// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'rise_strings.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class RiseStringsPt extends RiseStrings {
  RiseStringsPt([String locale = 'pt']) : super(locale);

  @override
  String get actionTryAgain => 'Tentar de novo';

  @override
  String get actionSignOut => 'Terminar sessão';

  @override
  String get actionContinue => 'Continuar';

  @override
  String get actionBack => 'Voltar';

  @override
  String get actionUpdate => 'Atualizar a app';

  @override
  String get errorNetwork =>
      'Sem ligação ao servidor. Verifique a internet e tente de novo. O que escreveu fica guardado.';

  @override
  String get errorGeneric =>
      'Não foi possível concluir agora. Tente de novo dentro de momentos.';

  @override
  String get stateLoading => 'A carregar…';

  @override
  String get stateErrorTitle => 'Não foi possível carregar';

  @override
  String get stateErrorBody =>
      'Verifique a ligação à internet e tente de novo.';

  @override
  String get stateOffline =>
      'Sem internet. Mostramos os últimos dados guardados.';

  @override
  String get stateEmptyTitle => 'Ainda não há nada aqui';

  @override
  String get stateNoPermissionTitle => 'Sem acesso a este ecrã';

  @override
  String get stateNoPermissionBody =>
      'A sua conta não tem a função necessária. Peça acesso a quem gere a sua conta na Rise.';

  @override
  String get updateTitle => 'Esta versão da app já não funciona';

  @override
  String updateBody(String version) {
    return 'Instale a versão $version ou mais recente para continuar. Os seus dados ficam guardados.';
  }

  @override
  String get updateBodyNoVersion =>
      'Instale a versão mais recente para continuar. Os seus dados ficam guardados.';

  @override
  String get signInTitle => 'Entrar ou criar conta';

  @override
  String get signInTitleShort => 'Entrar';

  @override
  String get phoneLabel => 'Número de telefone';

  @override
  String get phoneHint => '9 dígitos, por exemplo 84 123 4567';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'Por exemplo nome@empresa.co.mz';

  @override
  String get channelNoteWhatsapp =>
      'Vamos enviar um código por WhatsApp. Se não chegar, enviamos por SMS.';

  @override
  String get channelNoteEmail => 'Vamos enviar um código para este email.';

  @override
  String get useEmail => 'Usar email';

  @override
  String get usePhone => 'Usar número de telefone';

  @override
  String get requestCode => 'Receber código';

  @override
  String get requesting => 'A enviar…';

  @override
  String get tabPhone => 'Telefone';

  @override
  String get tabEmail => 'Email';

  @override
  String get codeTitle => 'Introduza o código';

  @override
  String codeSentWhatsapp(int length, String target) {
    return 'Enviámos um código de $length dígitos por WhatsApp para $target.';
  }

  @override
  String codeSentSms(int length, String target) {
    return 'Enviámos um código de $length dígitos por SMS para $target.';
  }

  @override
  String codeSentEmail(int length, String target) {
    return 'Enviámos um código de $length dígitos para $target.';
  }

  @override
  String get changePhone => 'Alterar número';

  @override
  String get changeEmail => 'Alterar email';

  @override
  String codeFieldLabel(int length) {
    return 'Código de $length dígitos';
  }

  @override
  String get confirm => 'Confirmar';

  @override
  String get confirming => 'A confirmar…';

  @override
  String resendIn(String time) {
    return 'Pode pedir outro código em $time';
  }

  @override
  String get resend => 'Reenviar código';

  @override
  String get useSms => 'Receber por SMS';

  @override
  String get codeResent => 'Enviámos um código novo.';

  @override
  String codeWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Código errado. Tem mais $count tentativas.',
      one: 'Código errado. Tem mais 1 tentativa.',
    );
    return '$_temp0';
  }

  @override
  String codeLocked(String time) {
    return 'Demasiadas tentativas erradas. Pode tentar de novo em $time.';
  }

  @override
  String get codeLockedOver => 'Já pode tentar de novo. Peça um código novo.';

  @override
  String get codeExpired => 'O código expirou. Peça um código novo.';

  @override
  String tooManyRequests(String time) {
    return 'Já pediu vários códigos. Pode pedir outro em $time.';
  }

  @override
  String get invalidPhone =>
      'Este número não é válido. Use um celular de Moçambique: 9 dígitos a começar por 84, 85, 86 ou 87.';

  @override
  String get invalidEmail =>
      'Este email não é válido. Verifique se está bem escrito.';

  @override
  String get userBlocked =>
      'Esta conta está bloqueada. Contacte o apoio da Rise para saber porquê.';

  @override
  String get sessionEnded => 'A sessão terminou. Entre de novo para continuar.';

  @override
  String get nameTitle => 'Como se chama?';

  @override
  String get nameBody => 'A loja e o estafeta só veem o seu primeiro nome.';

  @override
  String get nameLabel => 'Primeiro nome';

  @override
  String get nameRequired => 'Escreva o seu primeiro nome.';

  @override
  String get saving => 'A guardar…';

  @override
  String customerHomeGreeting(String name) {
    return 'Olá, $name';
  }

  @override
  String get customerHomeBody =>
      'A sua conta está pronta. As lojas e os pedidos chegam a esta app nas próximas versões.';

  @override
  String signedInWith(String target) {
    return 'Sessão iniciada com $target.';
  }

  @override
  String get courierHoldTitle => 'O registo de estafeta abre na próxima versão';

  @override
  String get courierHoldBody =>
      'A sua conta está criada. Quando a app atualizar, faça aqui o registo para começar a fazer entregas.';

  @override
  String get courierApprovedTitle => 'Está aprovado como estafeta';

  @override
  String get courierApprovedBody =>
      'As entregas aparecem nesta app a partir da próxima versão.';

  @override
  String get merchantTagline => 'Para a equipa da loja';

  @override
  String get merchantRemember =>
      'Este aparelho fica com a sessão iniciada durante 30 dias.';

  @override
  String get noAccessTitle => 'Sem acesso a nenhuma loja';

  @override
  String noAccessBody(String target) {
    return '$target não está ligado a nenhuma loja na Rise. Peça ao dono da loja para o convidar e depois entre de novo.';
  }

  @override
  String get noAccessAction => 'Entrar com outro número ou email';

  @override
  String merchantHomeGreeting(String name) {
    return 'Olá, $name';
  }

  @override
  String get merchantHomeBody =>
      'Os pedidos da loja aparecem aqui a partir da próxima versão da app.';

  @override
  String merchantSignedInUntil(String date) {
    return 'Sessão iniciada neste aparelho até $date.';
  }
}
