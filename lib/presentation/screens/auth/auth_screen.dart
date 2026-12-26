import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/entities.dart';
import '../../../l10n/strings.dart';
import '../../providers/providers.dart';
import '../../widgets/components.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.mode = 'login'});
  final String mode;
  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController();
  bool busy = false, obscure = true;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  Future<void> submit({bool? demo}) async {
    if (demo == null && !form.currentState!.validate()) return;
    setState(() => busy = true);
    final repo = ref.read(repositoryProvider);
    if (widget.mode == 'reset' && demo == null) {
      try {
        await repo.resetPassword(email.text);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Si le compte existe, un lien de réinitialisation sera envoyé.',
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(errorMessage(e))));
        }
      }
    } else {
      final user = await perform<UserProfile>(
        context,
        () => demo != null
            ? repo.demoSignIn(agent: demo)
            : widget.mode == 'register'
            ? repo.register(name.text, email.text, password.text)
            : repo.signIn(email.text, password.text),
      );
      if (user != null) ref.read(sessionProvider.notifier).set(user);
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final register = widget.mode == 'register', reset = widget.mode == 'reset';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: PageBody(
              children: [
                const SizedBox(height: 12),
                const Icon(
                  Icons.account_balance_rounded,
                  size: 46,
                  color: Palette.green,
                ),
                const Text(
                  'Idara RDV',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
                ),
                Label(
                  register
                      ? 'Créer un compte'
                      : reset
                      ? 'Mot de passe oublié'
                      : 'Connexion',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const Label(
                  'Prototype universitaire indépendant',
                  textAlign: TextAlign.center,
                ),
                Form(
                  key: form,
                  child: Column(
                    children: [
                      if (register) ...[
                        TextFormField(
                          controller: name,
                          decoration: InputDecoration(
                            labelText: translate(context, 'Nom fictif'),
                          ),
                          validator: (v) => v == null || v.trim().length < 2
                              ? 'Saisissez un nom fictif (2 caractères minimum).'
                              : null,
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(
                          labelText: translate(context, 'Adresse e-mail'),
                          prefixIcon: const Icon(Icons.alternate_email),
                        ),
                        validator: (v) =>
                            v == null ||
                                !RegExp(
                                  r'^[^ @]+@[^ @]+\.[^ @]+$',
                                ).hasMatch(v.trim())
                            ? 'Adresse e-mail invalide.'
                            : null,
                      ),
                      if (!reset) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: password,
                          obscureText: obscure,
                          autofillHints: const [AutofillHints.password],
                          decoration: InputDecoration(
                            labelText: translate(context, 'Mot de passe'),
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => obscure = !obscure),
                              icon: Icon(
                                obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: (v) => v == null || v.length < 8
                              ? 'Utilisez au moins 8 caractères.'
                              : null,
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: busy ? null : () => submit(),
                          child: busy
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Label(
                                  register
                                      ? 'Créer un compte'
                                      : reset
                                      ? 'Réinitialiser'
                                      : 'Se connecter',
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!reset)
                  TextButton(
                    onPressed: () => context.go('/reset'),
                    child: const Label('Mot de passe oublié'),
                  ),
                TextButton(
                  onPressed: () =>
                      context.go(register || reset ? '/login' : '/register'),
                  child: Label(
                    register || reset ? 'Connexion' : 'Créer un compte',
                  ),
                ),
                if (AppConfig.isDemo && !register && !reset) ...[
                  const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: busy ? null : () => submit(demo: false),
                          child: const Label('Démo citoyen'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: busy ? null : () => submit(demo: true),
                          child: const Label('Démo agent'),
                        ),
                      ),
                    ],
                  ),
                ],
                const DemoNotice(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: PageBody(
        children: [
          const SizedBox(height: 40),
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Palette.navy,
              borderRadius: BorderRadius.circular(32),
            ),
            child: const Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.account_balance_rounded,
                  size: 100,
                  color: Colors.white,
                ),
                Positioned(
                  right: 24,
                  bottom: 20,
                  child: Icon(Icons.verified, size: 44, color: Palette.gold),
                ),
              ],
            ),
          ),
          const Label(
            'Vos démarches, en toute sérénité.',
            style: TextStyle(
              fontSize: 38,
              height: 1.15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Label('Réservez votre rendez-vous en quelques instants.'),
          for (final entry in [
            (Icons.search, 'Choisissez votre administration'),
            (Icons.calendar_month, 'Choisir un créneau'),
            (Icons.qr_code, 'Confirmation'),
          ])
            Surface(
              child: Row(
                children: [
                  Icon(entry.$1, color: Palette.green),
                  const SizedBox(width: 16),
                  Expanded(child: Label(entry.$2)),
                ],
              ),
            ),
          FilledButton(
            onPressed: () async {
              await ref.read(preferencesProvider).setBool('onboarded', true);
              if (context.mounted) context.go('/login');
            },
            child: const Label('Commencer'),
          ),
          const DemoNotice(),
        ],
      ),
    ),
  );
}
