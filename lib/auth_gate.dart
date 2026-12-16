import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'store.dart';
import 'widgets.dart';

/// Shows the login screen until the user is signed in, then shows [child].
/// Loads the user's cloud progress after login and clears local data on logout.
class AuthGate extends StatefulWidget {
  final Widget child;
  const AuthGate({super.key, required this.child});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _syncedUid;
  Future<void>? _sync;

  Widget _loading() => const Scaffold(body: Center(child: CircularProgressIndicator(color: kPurple)));

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return _loading();
        final user = snap.data;
        // Old anonymous sessions are treated as "not logged in".
        if (user == null || user.isAnonymous) {
          _syncedUid = null;
          return const AuthScreen();
        }
        final store = AppScope.of(context);
        if (_syncedUid != user.uid) {
          _syncedUid = user.uid;
          _sync = store.syncWithCloud(); // pull this account's progress
        }
        return FutureBuilder<void>(
          future: _sync,
          builder: (context, s) {
            if (s.connectionState != ConnectionState.done) return _loading();
            return Scaffold(
              body: widget.child,
              bottomNavigationBar: _AccountBar(user: user, onLogout: () => _logout(context, store)),
            );
          },
        );
      },
    );
  }

  Future<void> _logout(BuildContext context, AppStore store) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Your progress is saved to your account.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Log out')),
        ],
      ),
    );
    if (ok != true) return;
    await FirebaseAuth.instance.signOut();
    // Clear this device's copy so the next account doesn't inherit it.
    // (Cloud save fails silently now that nobody is signed in, so no cloud data is touched.)
    store
      ..learned = {}
      ..lessonsDone = {}
      ..quizzes = []
      ..todayCount = 0
      ..onboarded = false
      ..target = 'es'
      ..native = 'en'
      ..setGoal(5);
  }
}

class _AccountBar extends StatelessWidget {
  final User user;
  final VoidCallback onLogout;
  const _AccountBar({required this.user, required this.onLogout});
  @override
  Widget build(BuildContext context) {
    final name = (user.displayName?.trim().isNotEmpty ?? false) ? user.displayName! : (user.email ?? 'Account');
    return Material(
      color: Colors.white,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: kPurple,
              child: Text(name.characters.first.toUpperCase(), style: const TextStyle(color: Colors.white)),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
            TextButton.icon(onPressed: onLogout, icon: const Icon(Icons.logout_rounded, size: 18), label: const Text('Log out')),
          ]),
        ),
      ),
    );
  }
}
