import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/api.dart';
import '../data/session.dart';
import '../core/i18n.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _error = session.notice;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = tr('ईमेल और पासवर्ड दोनों डालें।', 'Enter both email and password.'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await session.login(api, _email.text, _password.text);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.maroon,
      body: Stack(children: [
        Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: const Border(top: BorderSide(color: AppColors.brand, width: 5)),
              ),
              child: AutofillGroup(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(child: Image.asset('assets/brand/logo_full.png', height: 120, filterQuality: FilterQuality.medium)),
                  const SizedBox(height: 6),
                  Center(
                      child: Text(tr('एडमिन पैनल', 'Admin panel'),
                          style: AppText.label(color: AppColors.muted).copyWith(letterSpacing: 2))),
                  const SizedBox(height: 28),
                  Text(tr('ईमेल', 'Email'), style: AppText.label()),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.mail_outline), hintText: 'desk@yoursite.com'),
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 16),
                  Text(tr('पासवर्ड', 'Password'), style: AppText.label()),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _password,
                    obscureText: _hide,
                    autofillHints: const [AutofillHints.password],
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _hide ? tr('पासवर्ड दिखाएं', 'Show password') : tr('पासवर्ड छिपाएं', 'Hide password'),
                        icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(_error!, style: AppText.body(14, color: AppColors.brandDark)),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : Text(tr('लॉगिन करें', 'Log in'), style: AppText.label(color: Colors.white).copyWith(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(child: Text(tr('© 2026 मध्य केसरी · सुरक्षित एक्सेस', '© 2026 Madhya Kesari · Secure access'), style: AppText.meta())),
                ]),
              ),
            ),
          ),
        ),
      ),
      ]),
    );
  }
}
