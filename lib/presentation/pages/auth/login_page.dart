import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import 'signup_page.dart';
import '../home_shell.dart';
import 'auth_scaffold.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ww_card.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _pwd = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _busy = false, _obscure = true;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await ref.read(authProvider.notifier).signIn(
      _email.text.trim(), _pwd.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      final userId = ref.read(authProvider).user!.id;
      await ref.read(appProvider.notifier).loadForUser(userId);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeShell()),
      );
    } else {
      final error = ref.read(authProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Erreur de connexion')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Bienvenue',
      subtitle: 'Connectez-vous pour gérer votre consommation d\'eau.',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'Adresse email',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: (v) =>
                  v != null && v.contains('@') ? null : 'Email invalide',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pwd,
              obscureText: _obscure,
              decoration: InputDecoration(
                hintText: 'Mot de passe',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: const Color(0xFF4A6580),
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (v) =>
                  v != null && v.length >= 6 ? null : '6 caractères minimum',
            ),
            const SizedBox(height: 24),
            WwGradientButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      'Se connecter',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                    ),
            ),
            const SizedBox(height: 28),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SignupPage()),
                ),
                child: RichText(
                  text: const TextSpan(
                    text: 'Pas encore de compte ? ',
                    style: TextStyle(color: Color(0xFF4A6580), fontSize: 14),
                    children: [
                      TextSpan(
                        text: 'Créer un compte',
                        style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
