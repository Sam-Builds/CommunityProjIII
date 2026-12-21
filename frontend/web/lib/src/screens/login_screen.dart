import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../state/web_portal_controller.dart';

class WebLoginScreen extends StatefulWidget {
  const WebLoginScreen({
    super.key,
    required this.controller,
    this.localeController,
  });

  final WebPortalController controller;
  final LocaleController? localeController;

  @override
  State<WebLoginScreen> createState() => _WebLoginScreenState();
}

class _WebLoginScreenState extends State<WebLoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _keepSignedIn = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (username.isEmpty || password.isEmpty) {
      setState(() => _error = context.l10n.authEnterCredentialsError);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await widget.controller.login(username, password);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = ApiErrorLocalizer.localize(context.l10n, e));
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final l10n = context.l10n;

    return Scaffold(
      body: Stack(
        children: [
          Row(
            children: [
              if (MediaQuery.sizeOf(context).width >= 900)
                Expanded(
                  flex: 5,
                  child: Container(
                    color: extra.sidebar,
                    padding: const EdgeInsets.all(48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.appTitle,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: extra.onSidebar,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.authPortalSubtitle,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: extra.onSidebar.withValues(alpha: 0.8),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          l10n.authPortalFooter,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: extra.onSidebar.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                flex: 6,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.commonSignIn, style: theme.textTheme.titleLarge),
                              const SizedBox(height: 20),
                              Text(l10n.authUsername, style: theme.textTheme.bodyMedium),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _usernameController,
                                decoration: InputDecoration(
                                  hintText: l10n.authEnterUsername,
                                ),
                                textInputAction: TextInputAction.next,
                              ),
                              const SizedBox(height: 16),
                              Text(l10n.authPassword, style: theme.textTheme.bodyMedium),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _passwordController,
                                obscureText: true,
                                decoration: InputDecoration(
                                  hintText: l10n.authEnterPassword,
                                ),
                                onSubmitted: (_) => _submit(),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Checkbox(
                                    value: _keepSignedIn,
                                    onChanged: (v) => setState(
                                      () => _keepSignedIn = v ?? true,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      l10n.authKeepSignedIn,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _error!,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.error,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: _submitting ? null : _submit,
                                  child: Text(
                                    _submitting
                                        ? l10n.commonSigningIn
                                        : l10n.commonSignIn,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: TextButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.authForgotPasswordHint),
                                      ),
                                    );
                                  },
                                  child: Text(l10n.authForgotPassword),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (widget.localeController != null)
            Positioned(
              top: 20,
              right: 24,
              child: LanguageSwitchButton(
                controller: widget.localeController!,
              ),
            ),
        ],
      ),
    );
  }
}
