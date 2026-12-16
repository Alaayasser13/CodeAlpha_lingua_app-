import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'widgets.dart';

/// Log in / Sign up screen (Firebase email + password).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _login = true, _loading = false, _hide = true;
  String? _error, _info;

  @override
  void dispose() {
    for (final c in [_name, _email, _pass, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });
    final auth = FirebaseAuth.instance;
    try {
      if (_login) {
        await auth.signInWithEmailAndPassword(email: _email.text.trim(), password: _pass.text);
      } else {
        final cred = await auth.createUserWithEmailAndPassword(email: _email.text.trim(), password: _pass.text);
        await cred.user?.updateDisplayName(_name.text.trim());
      }
      // On success AuthGate swaps this screen for the app automatically.
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _message(e.code));
    } catch (_) {
      if (mounted) setState(() => _error = 'Something went wrong. Please try again.');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (!_emailRe.hasMatch(email)) {
      setState(() {
        _info = null;
        _error = 'Enter your email above first, then tap "Forgot password?".';
      });
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) setState(() { _error = null; _info = 'Password reset email sent. Check your inbox.'; });
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() { _info = null; _error = _message(e.code); });
    }
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists. Try logging in.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase yet.';
      default:
        return 'Authentication failed ($code).';
    }
  }

  InputDecoration _dec(String label, IconData icon, {Widget? suffix}) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: kPurple),
        suffixIcon: suffix,
        filled: true,
        fillColor: kBg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: PageBody(
        child: ListView(padding: EdgeInsets.zero, children: [
          // ---------- Hero image ----------
          ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
            child: Stack(children: [
              Image.asset('assets/images/login_hero.png', width: double.infinity, fit: BoxFit.cover),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, kPurple.withValues(alpha: .35)],
                    ),
                  ),
                ),
              ),
            ]),
          ),
          // ---------- Form card (overlaps the image) ----------
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, child) => Opacity(
              opacity: v,
              child: Transform.translate(offset: Offset(0, -40 + (1 - v) * 40), child: child),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                child: Form(
                  key: _form,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(_login ? 'Welcome back 👋' : 'Create account ✨',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      _login ? 'Log in to continue your learning journey.' : 'Join Lingua and start learning today.',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 18),
                    SegmentedButton<bool>(
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: kPurple,
                        selectedForegroundColor: Colors.white,
                        side: BorderSide.none,
                        backgroundColor: kBg,
                      ),
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: true, label: Text('Log in')),
                        ButtonSegment(value: false, label: Text('Sign up')),
                      ],
                      selected: {_login},
                      onSelectionChanged: (s) => setState(() {
                        _login = s.first;
                        _error = null;
                        _info = null;
                      }),
                    ),
                    const SizedBox(height: 18),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: _login
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: TextFormField(
                                controller: _name,
                                textCapitalization: TextCapitalization.words,
                                decoration: _dec('Full name', Icons.person_rounded),
                                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
                              ),
                            ),
                    ),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: _dec('Email', Icons.email_rounded),
                      validator: (v) => _emailRe.hasMatch((v ?? '').trim()) ? null : 'Enter a valid email address',
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _pass,
                      obscureText: _hide,
                      decoration: _dec('Password', Icons.lock_rounded,
                          suffix: IconButton(
                            icon: Icon(_hide ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                            onPressed: () => setState(() => _hide = !_hide),
                          )),
                      validator: (v) => (v ?? '').length >= 6 ? null : 'Password must be at least 6 characters',
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: _login
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: TextFormField(
                                controller: _confirm,
                                obscureText: _hide,
                                decoration: _dec('Confirm password', Icons.lock_outline_rounded),
                                validator: (v) => v == _pass.text ? null : 'Passwords do not match',
                              ),
                            ),
                    ),
                    if (_login)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(onPressed: _resetPassword, child: const Text('Forgot password?')),
                      ),
                    if (_error != null) _notice(_error!, Colors.red),
                    if (_info != null) _notice(_info!, Colors.green),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      _loading ? 'Please wait...' : (_login ? 'Log in' : 'Create account'),
                      _login ? Icons.login_rounded : Icons.person_add_alt_1_rounded,
                      _loading ? null : _submit,
                    ),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(_login ? "Don't have an account?" : 'Already have an account?',
                          style: TextStyle(color: Colors.grey.shade600)),
                      TextButton(
                        onPressed: () => setState(() {
                          _login = !_login;
                          _error = null;
                          _info = null;
                        }),
                        child: Text(_login ? 'Sign up' : 'Log in'),
                      ),
                    ]),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _notice(String text, MaterialColor color) => Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.shade50, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Icon(color == Colors.red ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              color: color.shade700, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: color.shade800))),
        ]),
      );
}
