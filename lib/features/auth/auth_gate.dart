import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/supabase/uniclub_repository.dart';
import '../main/main_shell.dart';
import 'auth_screen.dart';
import 'account_security_screen.dart';
import 'profile_onboarding_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  int profileRevision = 0;
  String? profileSessionToken;
  Future<Map<String, dynamic>?>? profileFuture;

  Future<Map<String, dynamic>?> profileFor(Session session) {
    if (profileFuture == null || profileSessionToken != session.accessToken) {
      profileSessionToken = session.accessToken;
      profileFuture = _loadProfileWithSessionRecovery();
    }
    return profileFuture!;
  }

  Future<Map<String, dynamic>?> _loadProfileWithSessionRecovery() async {
    final repo = UniClubRepository();
    try {
      return await repo.profile();
    } catch (error) {
      if (!_isJwtIssuedInFuture(error)) rethrow;

      // Auth and PostgREST can briefly disagree on time after a session is
      // restored. Let the original token become valid before replacing it.
      await Future<void>.delayed(const Duration(seconds: 2));
      try {
        return await repo.profile();
      } catch (retryError) {
        if (!_isJwtIssuedInFuture(retryError)) rethrow;
      }

      await Supabase.instance.client.auth.refreshSession();
      await Future<void>.delayed(const Duration(seconds: 2));
      return repo.profile();
    }
  }

  void retryProfile() {
    setState(() {
      profileSessionToken = null;
      profileFuture = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      initialData:
          AuthState(AuthChangeEvent.initialSession, auth.currentSession),
      builder: (context, authSnapshot) {
        final session = authSnapshot.data?.session;
        if (session == null) return const AuthScreen();
        if (authSnapshot.data?.event == AuthChangeEvent.passwordRecovery) {
          return const ChangePasswordScreen(recovery: true);
        }
        return FutureBuilder<Map<String, dynamic>?>(
          future: profileFor(session),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }
            if (profileSnapshot.hasError) {
              return _ProfileLoadError(
                error: profileSnapshot.error!,
                onRetry: retryProfile,
              );
            }
            final profile = profileSnapshot.data;
            final state = profile?['account_state'] as String? ?? 'active';
            final suspendedUntil =
                DateTime.tryParse('${profile?['suspended_until'] ?? ''}');
            final currentlySuspended = state == 'suspended' &&
                (suspendedUntil == null ||
                    suspendedUntil.isAfter(DateTime.now()));
            if (currentlySuspended) {
              return SuspendedAccountScreen(
                reason: profile?['suspension_reason'] as String?,
                until: suspendedUntil,
              );
            }
            if (profile?['onboarding_complete'] != true) {
              return ProfileOnboardingScreen(
                key: ValueKey(profileRevision),
                profile: profile ?? const <String, dynamic>{},
                onComplete: () {
                  if (mounted) setState(() => profileRevision++);
                },
              );
            }
            return const _AppVersionGate();
          },
        );
      },
    );
  }
}

class _AppVersionGate extends StatelessWidget {
  const _AppVersionGate();

  Future<Map<String, dynamic>?> check() async {
    final package = await PackageInfo.fromPlatform();
    final platform = defaultTargetPlatform.name;
    final row = await Supabase.instance.client
        .from('app_versions')
        .select()
        .eq('platform', platform)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) return null;
    return _compare(package.version, '${row['minimum_version']}') < 0
        ? row
        : null;
  }

  static int _compare(String left, String right) {
    final a = left.split('.').map((value) => int.tryParse(value) ?? 0).toList();
    final b =
        right.split('.').map((value) => int.tryParse(value) ?? 0).toList();
    for (var i = 0; i < 3; i++) {
      final difference = (i < a.length ? a[i] : 0) - (i < b.length ? b[i] : 0);
      if (difference != 0) return difference;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: check(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return _ProfileLoadError(error: snapshot.error!);
        }
        final update = snapshot.data;
        if (update == null) return const MainShell();
        return Scaffold(
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.system_update, size: 64),
                    const SizedBox(height: 16),
                    Text('Update UniClub',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                        '${update['release_notes'] ?? 'A required security and reliability update is available.'}',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: update['store_url'] == null
                          ? null
                          : () => launchUrl(Uri.parse('${update['store_url']}'),
                              mode: LaunchMode.externalApplication),
                      child: const Text('Update now'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileLoadError extends StatelessWidget {
  const _ProfileLoadError({required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isJwtIssuedInFuture(error)
                    ? Icons.schedule_outlined
                    : Icons.sync_problem_outlined,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                'Unable to load your account',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _isJwtIssuedInFuture(error)
                    ? 'Your secure session is temporarily out of sync. Make sure Date & Time is set automatically, then try again.'
                    : 'Check your connection and try again. You can sign out if the problem continues.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (onRetry != null)
                    FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  OutlinedButton(
                    onPressed: () => Supabase.instance.client.auth.signOut(),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _isJwtIssuedInFuture(Object error) {
  if (error is PostgrestException) {
    return error.code == 'PGRST303' &&
        error.message.toLowerCase().contains('jwt issued at future');
  }
  final value = error.toString().toLowerCase();
  return value.contains('pgrst303') && value.contains('jwt issued at future');
}

class SuspendedAccountScreen extends StatelessWidget {
  const SuspendedAccountScreen({super.key, this.reason, this.until});
  final String? reason;
  final DateTime? until;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.gpp_bad_outlined,
                    size: 64, color: Theme.of(context).colorScheme.error),
                const SizedBox(height: 16),
                Text('Account suspended',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(reason?.isNotEmpty == true
                    ? reason!
                    : 'Your account is temporarily unavailable. Contact support if you believe this is an error.'),
                if (until != null) ...[
                  const SizedBox(height: 8),
                  Text('Access may resume after ${until!.toLocal()}'),
                ],
                const SizedBox(height: 20),
                OutlinedButton(
                  onPressed: () => Supabase.instance.client.auth.signOut(),
                  child: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
