import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

@immutable
abstract class AppStrings {
  const AppStrings._(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('pt'), Locale('en'), Locale('es')];

  static const LocalizationsDelegate<AppStrings> delegate = _AppStringsDelegate();

  static AppStrings of(BuildContext context) {
    final value = Localizations.of<AppStrings>(context, AppStrings);
    assert(value != null,
        'AppStrings not found. Did you add AppStrings.delegate to localizationsDelegates?');
    return value!;
  }

  static AppStrings lookup(Locale locale) {
    final languageCode = locale.languageCode.toLowerCase();
    switch (languageCode) {
      case 'en':
        return const _AppStringsEn(Locale('en'));
      case 'es':
        return const _AppStringsEs(Locale('es'));
      case 'pt':
      default:
        return const _AppStringsPt(Locale('pt'));
    }
  }

  String get appTitle;
  String get tabHome;
  String get tabSleep;
  String get tabMind;
  String get tabPrograms;
  String get tabProfile;
  String get continueCta;
  String get back;
  String get getStarted;
  String get welcomeHeadline;
  String get welcomeSubhead;

  String get signupHeadline;
  String get signupSubhead;
  String get email;
  String get password;
  String get acceptLegalPrefix;
  String get termsOfUse;
  String get and;
  String get privacyPolicy;
  String get acceptLegalHelper;
  String get loginAndContinue;
  String get signupAndContinue;
  String get continueWithGoogle;
  String get noAccountCreate;
  String get haveAccountLogin;
  String get enterValidEmail;
  String get passwordMin;
  String get finishOnboardingChoices;
  String get mustAcceptLegal;
  String get signupFailed;
  String get authRateLimitExceeded;
  String get userAlreadyRegistered;
  String get signupProfilesRlsHint;
  String get googleSigninFailed;
  String get openLinkFailed;
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppStrings.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture<AppStrings>(AppStrings.lookup(locale));

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}

class _AppStringsPt extends AppStrings {
  const _AppStringsPt(super.locale) : super._();

  @override
  String get appTitle => 'Upflow';
  @override
  String get tabHome => 'Início';
  @override
  String get tabSleep => 'Sono';
  @override
  String get tabMind => 'Mente';
  @override
  String get tabPrograms => 'Programas';
  @override
  String get tabProfile => 'Perfil';
  @override
  String get continueCta => 'Continuar';
  @override
  String get back => 'Voltar';
  @override
  String get getStarted => 'Começar';
  @override
  String get welcomeHeadline => 'Seu dia mais calmo começa aqui';
  @override
  String get welcomeSubhead => 'Meditação, sono e micro-práticas — pensados para a vida real.';

  @override
  String get signupHeadline => 'Quase lá! Crie sua conta';
  @override
  String get signupSubhead => 'Assim você salva seu plano e mantém seu progresso.';
  @override
  String get email => 'Email';
  @override
  String get password => 'Senha';
  @override
  String get acceptLegalPrefix => 'Eu aceito os';
  @override
  String get termsOfUse => 'Termos de Uso';
  @override
  String get and => 'e';
  @override
  String get privacyPolicy => 'Política de Privacidade';
  @override
  String get acceptLegalHelper => 'Ao continuar, você confirma que leu e concorda.';
  @override
  String get loginAndContinue => 'Entrar e continuar';
  @override
  String get signupAndContinue => 'Criar conta e continuar';
  @override
  String get continueWithGoogle => 'Continuar com Google';
  @override
  String get noAccountCreate => 'Não tenho conta — criar agora';
  @override
  String get haveAccountLogin => 'Já tenho conta — entrar';
  @override
  String get enterValidEmail => 'Digite um email válido.';
  @override
  String get passwordMin => 'A senha precisa ter pelo menos 6 caracteres.';
  @override
  String get finishOnboardingChoices => 'Volte um pouco e finalize suas escolhas do onboarding.';
  @override
  String get mustAcceptLegal => 'Para continuar, aceite os Termos e a Política de Privacidade.';
  @override
  String get signupFailed => 'Falha ao criar conta. Tente novamente.';
  @override
  String get authRateLimitExceeded =>
      'Muitas tentativas em pouco tempo. Aguarde um pouco e tente novamente.';
  @override
  String get userAlreadyRegistered =>
      'Esse email já está cadastrado. Troque para “Entrar e continuar”.';
  String get signupProfilesRlsHint =>
      'Sua conta foi criada, mas o app não conseguiu salvar seu perfil (RLS do Supabase em "profiles"). Verifique se existe uma policy de INSERT/UPDATE permitindo auth.uid() = id, ou habilite a criação automática do profile via trigger.';
  @override
  String get googleSigninFailed => 'Falha ao entrar com Google.';
  @override
  String get openLinkFailed => 'Não foi possível abrir o link.';
}

class _AppStringsEn extends AppStrings {
  const _AppStringsEn(super.locale) : super._();

  @override
  String get appTitle => 'Upflow';
  @override
  String get tabHome => 'Home';
  @override
  String get tabSleep => 'Sleep';
  @override
  String get tabMind => 'Mind';
  @override
  String get tabPrograms => 'Programs';
  @override
  String get tabProfile => 'Profile';
  @override
  String get continueCta => 'Continue';
  @override
  String get back => 'Back';
  @override
  String get getStarted => 'Get started';
  @override
  String get welcomeHeadline => 'Your calmer day starts here';
  @override
  String get welcomeSubhead =>
      'Meditation, sleep, and micro-practices — designed to fit real life.';

  @override
  String get signupHeadline => 'Almost there! Create your account';
  @override
  String get signupSubhead => 'So you can save your plan and keep your progress.';
  @override
  String get email => 'Email';
  @override
  String get password => 'Password';
  @override
  String get acceptLegalPrefix => 'I accept the';
  @override
  String get termsOfUse => 'Terms of Use';
  @override
  String get and => 'and';
  @override
  String get privacyPolicy => 'Privacy Policy';
  @override
  String get acceptLegalHelper => 'By continuing, you confirm that you have read and agree.';
  @override
  String get loginAndContinue => 'Log in and continue';
  @override
  String get signupAndContinue => 'Create account and continue';
  @override
  String get continueWithGoogle => 'Continue with Google';
  @override
  String get noAccountCreate => 'No account — create one';
  @override
  String get haveAccountLogin => 'I already have an account — log in';
  @override
  String get enterValidEmail => 'Enter a valid email.';
  @override
  String get passwordMin => 'Password must be at least 6 characters.';
  @override
  String get finishOnboardingChoices => 'Go back and complete your onboarding choices.';
  @override
  String get mustAcceptLegal => 'To continue, accept the Terms and the Privacy Policy.';
  @override
  String get signupFailed => 'Could not create account. Please try again.';
  @override
  String get authRateLimitExceeded =>
      'Too many attempts in a short time. Please wait a moment and try again.';
  String get userAlreadyRegistered =>
      'This email is already registered. Switch to “Log in and continue”.';
  String get signupProfilesRlsHint =>
      'Your account was created, but the app could not save your profile (Supabase RLS on "profiles"). Ensure an INSERT/UPDATE policy allows auth.uid() = id, or create the profile automatically via a database trigger.';
  @override
  String get googleSigninFailed => 'Google sign-in failed.';
  @override
  String get openLinkFailed => 'Could not open the link.';
}

class _AppStringsEs extends AppStrings {
  const _AppStringsEs(super.locale) : super._();

  @override
  String get appTitle => 'Upflow';
  @override
  String get tabHome => 'Inicio';
  @override
  String get tabSleep => 'Sueño';
  @override
  String get tabMind => 'Mente';
  @override
  String get tabPrograms => 'Programas';
  @override
  String get tabProfile => 'Perfil';
  @override
  String get continueCta => 'Continuar';
  @override
  String get back => 'Atrás';
  @override
  String get getStarted => 'Empezar';
  @override
  String get welcomeHeadline => 'Tu día más calmo empieza aquí';
  @override
  String get welcomeSubhead => 'Meditación, sueño y micro-prácticas — pensadas para la vida real.';

  @override
  String get signupHeadline => '¡Casi listo! Crea tu cuenta';
  @override
  String get signupSubhead => 'Así guardas tu plan y mantienes tu progreso.';
  @override
  String get email => 'Email';
  @override
  String get password => 'Contraseña';
  @override
  String get acceptLegalPrefix => 'Acepto los';
  @override
  String get termsOfUse => 'Términos de uso';
  @override
  String get and => 'y';
  @override
  String get privacyPolicy => 'Política de privacidad';
  @override
  String get acceptLegalHelper => 'Al continuar, confirmas que has leído y aceptas.';
  @override
  String get loginAndContinue => 'Entrar y continuar';
  @override
  String get signupAndContinue => 'Crear cuenta y continuar';
  @override
  String get continueWithGoogle => 'Continuar con Google';
  @override
  String get noAccountCreate => 'No tengo cuenta — crear ahora';
  @override
  String get haveAccountLogin => 'Ya tengo cuenta — entrar';
  @override
  String get enterValidEmail => 'Introduce un email válido.';
  @override
  String get passwordMin => 'La contraseña debe tener al menos 6 caracteres.';
  @override
  String get finishOnboardingChoices => 'Vuelve atrás y completa tus opciones del onboarding.';
  @override
  String get mustAcceptLegal => 'Para continuar, acepta los Términos y la Política de privacidad.';
  @override
  String get signupFailed => 'No se pudo crear la cuenta. Inténtalo de nuevo.';
  @override
  String get authRateLimitExceeded =>
      'Demasiados intentos en poco tiempo. Espera un momento y vuelve a intentarlo.';
  @override
  String get userAlreadyRegistered =>
      'Este email ya está registrado. Cambia a “Iniciar sesión y continuar”.';
  String get signupProfilesRlsHint =>
      'Tu cuenta fue creada, pero la app no pudo guardar tu perfil (RLS de Supabase en "profiles"). Asegúrate de tener una policy de INSERT/UPDATE que permita auth.uid() = id, o crea el perfil automáticamente con un trigger.';
  @override
  String get googleSigninFailed => 'Falló el inicio de sesión con Google.';
  @override
  String get openLinkFailed => 'No se pudo abrir el enlace.';
}
