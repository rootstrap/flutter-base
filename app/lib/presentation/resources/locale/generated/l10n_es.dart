// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class SEs extends S {
  SEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'RS Base';

  @override
  String get cookiesTitle => 'Este sitio web utiliza cookies';

  @override
  String get cookiesAcceptCTA => 'Aceptar';

  @override
  String get cookiesBody =>
      'Usamos cookies para personalizar el contenido y los anuncios, proporcionar funciones de redes sociales y analizar nuestro tráfico. También compartimos información sobre el uso que haces de nuestro sitio con nuestros socios de redes sociales, publicidad y análisis, quienes pueden combinarla con otra información que les hayas proporcionado o que hayan recopilado a partir del uso que haces de sus servicios.';

  @override
  String get noConnection => 'Sin conexión';

  @override
  String get retry => 'Reintentar';

  @override
  String get pleaseTryAgainLaterWeArenworkingToFixTheIssue =>
      'Por favor intenta nuevamente más tarde,\nestamos trabajando para solucionar el problema.';

  @override
  String get sorryWeDidntFindAnyProduct =>
      'Lo sentimos, no encontramos ningún producto';

  @override
  String get ctaLogin => 'Iniciar sesión';

  @override
  String get ctaSignUp => 'Registrarse';

  @override
  String get labelEmail => 'Correo electrónico';

  @override
  String get labelPassword => 'Contraseña';

  @override
  String get labelConfirmPassword => 'Confirmar contraseña';

  @override
  String get errorPasswordsDoNotMatch => 'Las contraseñas no coinciden.';

  @override
  String get passwordInstructions =>
      'Mínimo 8 caracteres: 1 mayúscula, 1 minúscula, 1 número y 1 carácter especial.';

  @override
  String get labelAgreeToTerms => 'Acepto los Términos y Condiciones';

  @override
  String get errorEmailRequired => 'El correo electrónico es obligatorio.';

  @override
  String get errorPasswordRequired => 'La contraseña es obligatoria.';

  @override
  String get titleLogin => 'Iniciar sesión';

  @override
  String get titleSignUp => 'Registrarse';

  @override
  String get titleLoginSubtitle =>
      'Usa tu correo electrónico y contraseña para iniciar sesión en tu cuenta.';

  @override
  String get titleSignUpSubtitle =>
      'Crea una cuenta usando tu correo electrónico y contraseña.';

  @override
  String get errorEmailInvalid =>
      'Por favor ingresa un correo electrónico válido.';

  @override
  String get errorPasswordWeak => 'La contraseña es demasiado débil.';

  @override
  String get loginErrorInvalidCredentials =>
      'Correo electrónico o contraseña incorrectos.';

  @override
  String get hintTermsAndConditions =>
      'Esto debería abrir la URL de términos y condiciones.';

  @override
  String get debugModeLabel => 'DEV';

  @override
  String get debugModeResetApp => 'RESET';

  @override
  String get debugModeResetAppTitle => 'Resetear App';

  @override
  String get debugModeResetAppMessage =>
      '¿Estás seguro de que deseas resetear la aplicación?';

  @override
  String get debugModeCancel => 'Cancelar';

  @override
  String get debugModeConfirm => 'Confirmar';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingStart => 'Comenzar';

  @override
  String get onboardingPage1Title => 'Bienvenido';

  @override
  String get onboardingPage1Description =>
      'Esta es la primera página del flujo de incorporación';

  @override
  String get onboardingPage2Title => 'Descubrir';

  @override
  String get onboardingPage2Description =>
      'Esta es la segunda página del flujo de incorporación';

  @override
  String get onboardingPage3Title => 'Conectar';

  @override
  String get onboardingPage3Description =>
      'Esta es la tercera página del flujo de incorporación';

  @override
  String get onboardingPage4Title => 'Comenzar';

  @override
  String get onboardingPage4Description =>
      'Esta es la cuarta página del flujo de incorporación';

  @override
  String onboardingPageIndicator(Object currentPage, Object totalPages) {
    return 'Página $currentPage de $totalPages';
  }
}
