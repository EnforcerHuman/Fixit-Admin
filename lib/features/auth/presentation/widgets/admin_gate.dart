import 'package:firebase_auth/firebase_auth.dart';
import 'package:fixit_admin/features/auth/data/admin_auth.dart';
import 'package:fixit_admin/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:fixit_admin/theme/admin_theme.dart';
import 'package:flutter/material.dart';

/// Puts the whole admin app behind sign-in and the admin claim.
///
/// Nothing below this widget can read ServiceProviders, fetch a Storage URL or
/// write isVerified without an account, which is what the security rules need.
class AdminGate extends StatefulWidget {
  final AdminAuth auth;
  final Widget child;

  const AdminGate({super.key, required this.auth, required this.child});

  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  String? _checkedUid;
  Future<bool>? _isAdmin;

  Future<bool> _claimFor(User user) {
    if (_checkedUid != user.uid) {
      _checkedUid = user.uid;
      _isAdmin = widget.auth.isAdmin(forceRefresh: true);
    }
    return _isAdmin!;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: widget.auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _GateScaffold(child: CircularProgressIndicator());
        }
        final User? user = snapshot.data;
        if (user == null) {
          _checkedUid = null;
          _isAdmin = null;
          return SignInScreen(
            onSubmit: (email, password) =>
                widget.auth.signIn(email: email, password: password),
          );
        }
        return FutureBuilder<bool>(
          future: _claimFor(user),
          builder: (context, claim) {
            if (claim.connectionState != ConnectionState.done) {
              return const _GateScaffold(child: CircularProgressIndicator());
            }
            if (claim.data != true) {
              return NotAnAdminScreen(
                email: user.email ?? 'this account',
                onSignOut: widget.auth.signOut,
              );
            }
            return widget.child;
          },
        );
      },
    );
  }
}

class _GateScaffold extends StatelessWidget {
  final Widget child;

  const _GateScaffold({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: child));
  }
}

/// Shown to an account that signed in without the admin claim.
class NotAnAdminScreen extends StatelessWidget {
  final String email;
  final Future<void> Function() onSignOut;

  const NotAnAdminScreen({
    super.key,
    required this.email,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AdminColors.heroGradient),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AdminSpace.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(AdminSpace.lg),
                decoration: BoxDecoration(
                  color: AdminColors.surface,
                  borderRadius: BorderRadius.circular(AdminRadius.xl),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3303213B),
                      blurRadius: 32,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 48,
                      width: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDECEA),
                        borderRadius: BorderRadius.circular(AdminRadius.md),
                      ),
                      child: const Icon(
                        Icons.lock_outline,
                        color: AdminColors.danger,
                      ),
                    ),
                    const SizedBox(height: AdminSpace.md),
                    Text(
                      'This account is not an admin',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AdminSpace.sm),
                    Text(
                      'Signed in as $email. The project owner has to set the '
                      'admin claim on this account, then sign in again.',
                      style: const TextStyle(color: AdminColors.textSecondary),
                    ),
                    const SizedBox(height: AdminSpace.lg),
                    OutlinedButton(
                      key: const Key('sign-out'),
                      onPressed: () => onSignOut(),
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
