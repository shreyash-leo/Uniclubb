import 'package:flutter/material.dart';

import '../../core/auth/jwt_auth_service.dart';
import '../../core/config/app_config.dart';
import '../../core/utils/validators.dart';

enum _JwtAuthMode { credentials, token }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final accessToken = TextEditingController();
  final refreshToken = TextEditingController();

  _JwtAuthMode mode = AppConfig.isAuthApiConfigured
      ? _JwtAuthMode.credentials
      : _JwtAuthMode.token;
  bool signup = false;
  bool loading = false;
  bool obscurePassword = true;

  JwtAuthService get authService => JwtAuthService.instance;

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() => loading = true);
    try {
      if (mode == _JwtAuthMode.token) {
        await authService.signInWithToken(
          token: accessToken.text,
          refreshToken: refreshToken.text,
        );
        return;
      }

      if (signup) {
        final result = await authService.signUp(
          fullName: name.text,
          email: email.text,
          password: password.text,
        );
        if (result.session == null && mounted) {
          _message(
            result.message ?? 'Account created. Sign in with your credentials.',
          );
          setState(() => signup = false);
        }
      } else {
        await authService.signInWithPassword(
          email: email.text,
          password: password.text,
        );
      }
    } on JwtAuthException catch (error) {
      if (mounted) _message(error.message);
    } catch (_) {
      if (mounted) _message('Authentication failed. Check your connection.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String? _validateJwtToken(String? value) {
    final requiredError = Validators.requiredField(value, label: 'JWT token');
    if (requiredError != null) return requiredError;
    try {
      JwtSession.parse(value!);
      return null;
    } on JwtAuthException catch (error) {
      return error.message;
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTokenMode = mode == _JwtAuthMode.token;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.hub_outlined, size: 36),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      isTokenMode
                          ? 'Sign in with JWT'
                          : signup
                              ? 'Join UniClub'
                              : 'Welcome back',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isTokenMode
                          ? 'Authenticate using a signed JSON Web Token.'
                          : signup
                              ? 'Build your campus identity and find your community.'
                              : 'Events, clubs, people and opportunities in one place.',
                    ),
                    const SizedBox(height: 20),
                    SegmentedButton<_JwtAuthMode>(
                      segments: const [
                        ButtonSegment(
                          value: _JwtAuthMode.credentials,
                          label: Text('Email & Password'),
                          icon: Icon(Icons.password_outlined),
                        ),
                        ButtonSegment(
                          value: _JwtAuthMode.token,
                          label: Text('JWT Token'),
                          icon: Icon(Icons.key_outlined),
                        ),
                      ],
                      selected: {mode},
                      onSelectionChanged: loading
                          ? null
                          : (selection) =>
                              setState(() => mode = selection.first),
                    ),
                    const SizedBox(height: 20),
                    if (!isTokenMode && !AppConfig.isAuthApiConfigured) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'AUTH_BASE_URL is not configured. Pass --dart-define=AUTH_BASE_URL=https://... or switch to JWT Token for direct token sign-in.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (isTokenMode) ...[
                      TextFormField(
                        controller: accessToken,
                        validator: _validateJwtToken,
                        minLines: 3,
                        maxLines: 6,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: const InputDecoration(
                          labelText: 'Access JWT',
                          hintText: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.vpn_key_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: refreshToken,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: const InputDecoration(
                          labelText: 'Refresh token (optional)',
                          prefixIcon: Icon(Icons.refresh_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: loading ? null : submit,
                        child: loading
                            ? const SizedBox.square(
                                dimension: 22,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2.5))
                            : const Text('Continue with JWT'),
                      ),
                    ] else ...[
                      if (signup) ...[
                        TextFormField(
                          controller: name,
                          validator: (value) =>
                              Validators.requiredField(value, label: 'Name'),
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: email,
                        validator: Validators.email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: password,
                        validator: signup
                            ? Validators.strongPassword
                            : Validators.password,
                        obscureText: obscurePassword,
                        autofillHints: [
                          signup
                              ? AutofillHints.newPassword
                              : AutofillHints.password
                        ],
                        onFieldSubmitted: (_) => loading ? null : submit(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                                () => obscurePassword = !obscurePassword),
                            icon: Icon(obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: loading ? null : submit,
                        child: loading
                            ? const SizedBox.square(
                                dimension: 22,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2.5))
                            : Text(signup ? 'Create account' : 'Sign in'),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: loading
                            ? null
                            : () => setState(() => signup = !signup),
                        child: Text(signup
                            ? 'Already have an account? Sign in'
                            : 'New here? Create an account'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    accessToken.dispose();
    refreshToken.dispose();
    super.dispose();
  }
}
