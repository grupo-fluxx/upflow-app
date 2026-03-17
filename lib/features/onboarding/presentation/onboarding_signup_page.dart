import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:upflow_1/core/l10n/app_strings.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:upflow_1/core/analytics/analytics_events.dart';
import 'package:upflow_1/core/analytics/analytics_providers.dart';
import 'package:upflow_1/core/l10n/l10n.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/auth/application/auth_controller.dart';
import 'package:upflow_1/features/onboarding/application/onboarding_controller.dart';
import 'package:upflow_1/features/onboarding/data/onboarding_providers.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_scaffold.dart';

class OnboardingSignUpPage extends ConsumerStatefulWidget {
  const OnboardingSignUpPage({super.key, this.isLogin = false});

  final bool isLogin;

  @override
  ConsumerState<OnboardingSignUpPage> createState() => _OnboardingSignUpPageState();
}

class _OnboardingSignUpPageState extends ConsumerState<OnboardingSignUpPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _isLogin;

  @override
  void initState() {
    super.initState();
    _isLogin = widget.isLogin;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;

    final email = _email.text.trim();
    final password = _password.text;

    if (email.isEmpty || !email.contains('@')) {
      _showError(l10n.enterValidEmail);
      return;
    }
    if (password.length < 6) {
      _showError(l10n.passwordMin);
      return;
    }

    final onboarding = ref.read(onboardingControllerProvider);
    // Only validate onboarding if signing up (not logging in)
    if (!_isLogin) {
      if (onboarding.primaryGoal == null ||
          onboarding.meditationExperience == null ||
          onboarding.preferredTime == null) {
        _showError(l10n.finishOnboardingChoices);
        return;
      }
      if (!onboarding.hasAcceptedTerms) {
        _showError(l10n.mustAcceptLegal);
        return;
      }
    }

    try {
      final auth = ref.read(authControllerProvider.notifier);
      final User user = _isLogin
          ? await auth.signInWithEmail(email: email, password: password)
          : await auth.signUpWithEmail(email: email, password: password);

      await ref.read(analyticsServiceProvider).capture(
        _isLogin ? AnalyticsEvents.authLogin : AnalyticsEvents.authSignup,
        properties: {'method': 'email'},
      );

      final flow = ref.read(onboardingFlowServiceProvider);
      await flow.upsertProfileAfterSignUp(user: user, email: email, onboarding: onboarding);

      if (!mounted) return;
      context.go(AppRoutePaths.onboardingPlan);
    } on PostgrestException catch (e) {
      debugPrint('Signup failed PostgrestException: ${e.message} (code=${e.code})');
      if (e.code == '42501') {
        _showError(l10n.signupProfilesRlsHint);
      } else {
        _showError(l10n.signupFailed);
      }
    } on AuthException catch (e) {
      debugPrint('Signup failed AuthException: ${e.message}');
      _showError(_mapAuthErrorToUserMessage(e, l10n));
    } catch (e) {
      debugPrint('Signup failed: $e');
      _showError(l10n.signupFailed);
    } finally {
      // No local submit guard; rely on controller loading state / backend protections.
    }
  }

  String _mapAuthErrorToUserMessage(AuthException e, AppStrings l10n) {
    final msg = (e.message).toLowerCase();
    if (msg.contains('email rate limit') || msg.contains('rate limit exceeded')) {
      return l10n.authRateLimitExceeded;
    }
    if (msg.contains('user already registered') || msg.contains('already registered')) {
      return l10n.userAlreadyRegistered;
    }
    return e.message;
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _openUri(Uri uri, {required String fallbackMessage}) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) _showError(fallbackMessage);
    } catch (e) {
      debugPrint('Failed to open url $uri: $e');
      _showError(fallbackMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final authUi = ref.watch(authControllerProvider);
    final onboarding = ref.watch(onboardingControllerProvider);

    final l10n = context.l10n;

    return OnboardingScaffold(
      title: l10n.signupHeadline,
      subtitle: l10n.signupSubhead,
      body: Column(
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(labelText: l10n.email),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(labelText: l10n.password),
          ),
          const SizedBox(height: 12),
          if (!_isLogin)
            SwitchListTile.adaptive(
              value: onboarding.hasAcceptedTerms,
              onChanged: authUi.isLoading
                  ? null
                  : (v) => ref.read(onboardingControllerProvider.notifier).setHasAcceptedTerms(v),
              contentPadding: EdgeInsets.zero,
              title: LegalAcceptanceText(
                onOpenUrl: (uri) => _openUri(uri, fallbackMessage: l10n.openLinkFailed),
                style: TextStyle(color: cs.onSurface),
                secondaryStyle: TextStyle(color: cs.primary, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(l10n.acceptLegalHelper, style: TextStyle(color: cs.onSurfaceVariant)),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: authUi.isLoading ? null : _submit,
              icon: Icon(_isLogin ? Icons.login_rounded : Icons.lock_open_rounded,
                  color: cs.onPrimary),
              label: Text(_isLogin ? l10n.loginAndContinue : l10n.signupAndContinue,
                  style: TextStyle(color: cs.onPrimary)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: authUi.isLoading
                  ? null
                  : () async {
                      try {
                        await ref
                            .read(analyticsServiceProvider)
                            .capture(AnalyticsEvents.authGoogleStart);
                        await ref.read(authControllerProvider.notifier).signInWithGoogle();
                      } catch (e) {
                        debugPrint('Google sign-in failed: $e');
                        _showError(l10n.googleSigninFailed);
                      }
                    },
              icon: Icon(Icons.g_mobiledata_rounded, color: cs.primary),
              label: Text(l10n.continueWithGoogle, style: TextStyle(color: cs.primary)),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: authUi.isLoading
                ? null
                : () {
                    if (_isLogin) {
                      // If in login mode and user wants to create account,
                      // redirect to onboarding start (they must complete it)
                      context.go(AppRoutePaths.onboardingGoal);
                    } else {
                      // If in signup mode and user wants to login, toggle mode
                      setState(() => _isLogin = true);
                    }
                  },
            child: Text(_isLogin ? l10n.noAccountCreate : l10n.haveAccountLogin,
                style: TextStyle(color: cs.primary)),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed:
                  authUi.isLoading ? null : () => context.go(AppRoutePaths.onboardingDuration),
              icon: Icon(Icons.arrow_back_rounded, color: cs.primary),
              label: Text(l10n.back, style: TextStyle(color: cs.primary)),
            ),
          ),
          if (authUi.isLoading) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(
                color: cs.primary, backgroundColor: cs.primary.withValues(alpha: 0.12)),
          ],
        ],
      ),
    );
  }
}

class LegalAcceptanceText extends StatelessWidget {
  const LegalAcceptanceText(
      {super.key, required this.onOpenUrl, required this.style, required this.secondaryStyle});

  final ValueChanged<Uri> onOpenUrl;
  final TextStyle style;
  final TextStyle secondaryStyle;

  static const _termsUrl = String.fromEnvironment('TERMS_OF_USE_URL', defaultValue: '');
  static const _privacyUrl = String.fromEnvironment('PRIVACY_POLICY_URL', defaultValue: '');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 0,
      children: [
        Text('${l10n.acceptLegalPrefix} ', style: style),
        _LinkText(
            label: l10n.termsOfUse,
            style: secondaryStyle,
            onTap: () {
              final uri = Uri.tryParse(_termsUrl);
              if (uri != null) onOpenUrl(uri);
            }),
        Text(' ${l10n.and} ', style: style),
        _LinkText(
            label: l10n.privacyPolicy,
            style: secondaryStyle,
            onTap: () {
              final uri = Uri.tryParse(_privacyUrl);
              if (uri != null) onOpenUrl(uri);
            }),
      ],
    );
  }
}

class _LinkText extends StatelessWidget {
  const _LinkText({required this.label, required this.style, required this.onTap});

  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      overlayColor: WidgetStatePropertyAll(Colors.transparent),
      child: Text(label,
          style: style.copyWith(decoration: TextDecoration.underline, decorationThickness: 1.2)),
    );
  }
}
