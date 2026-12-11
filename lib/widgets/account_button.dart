import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AccountButton extends StatefulWidget {
  const AccountButton({super.key});

  @override
  State<AccountButton> createState() => _AccountButtonState();
}

class _AccountButtonState extends State<AccountButton> {
  static const green = Color(0xFF306646);
  static Future<void>? _googleInitialization;
  bool busy = false;

  Future<void> initializeGoogle() async {
    await (_googleInitialization ??= GoogleSignIn.instance.initialize());
  }

  Future<void> perform(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);

    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Account error: $error')));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> signIn() async {
    if (kIsWeb) {
      await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
    } else {
      await initializeGoogle();

      final account = await GoogleSignIn.instance.authenticate();

      final authentication = account.authentication;

      await FirebaseAuth.instance.signInWithCredential(
        GoogleAuthProvider.credential(idToken: authentication.idToken),
      );
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();

    if (!kIsWeb) {
      await initializeGoogle();
      await GoogleSignIn.instance.signOut();
    }
  }

  Future<void> showAccount(User? user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(user == null ? 'Your account' : 'Google account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_circle_outlined, size: 56, color: green),
            const SizedBox(height: 16),
            if (user == null)
              const Text(
                'Connect your Google account. '
                'PersonalTimer remains available offline.',
              )
            else ...[
              Text(user.displayName ?? 'PersonalTimer user'),
              const SizedBox(height: 6),
              Text(user.email ?? ''),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Close'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: green),
            onPressed: () => Navigator.pop(context, true),
            child: Text(user == null ? 'Continue with Google' : 'Sign out'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await perform(user == null ? signIn : signOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty) {
      return IconButton(
        tooltip: 'Account unavailable',
        icon: const Icon(Icons.account_circle_outlined),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cloud account unavailable.')),
          );
        },
      );
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;

        return IconButton(
          tooltip: user == null ? 'Sign in' : 'Your account',
          onPressed: busy ? null : () => showAccount(user),
          icon: busy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  user == null
                      ? Icons.account_circle_outlined
                      : Icons.account_circle,
                  color: user == null ? Colors.grey : green,
                  size: 28,
                ),
        );
      },
    );
  }
}
