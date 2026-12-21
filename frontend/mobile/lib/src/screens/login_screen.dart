import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/mobile_controller.dart';

class MobileLoginScreen extends StatefulWidget {
  const MobileLoginScreen({
    super.key,
    required this.controller,
    this.localeController,
  });

  final MobileController controller;
  final LocaleController? localeController;

  @override
  State<MobileLoginScreen> createState() => _MobileLoginScreenState();
}

class _MobileLoginScreenState extends State<MobileLoginScreen> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text;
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

  Future<void> _changeServer() async {
    final l10n = context.l10n;
    final urlCtrl = TextEditingController(text: widget.controller.serverUrl);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.mobileServerAddress),
        content: TextField(
          controller: urlCtrl,
          decoration: const InputDecoration(
            hintText: 'http://10.0.2.2:5000',
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () async {
              await widget.controller.setServerUrl(urlCtrl.text);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (widget.localeController != null)
                    LanguageSwitchButton(
                      controller: widget.localeController!,
                      compact: true,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Symbols.deployed_code,
                  size: 28,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 20),
              Text(l10n.authWelcomeBack, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                l10n.authMobileSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Text(l10n.authUsername, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 6),
              TextField(
                controller: _usernameCtrl,
                decoration: InputDecoration(hintText: l10n.authEnterUsername),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              Text(l10n.authPassword, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: InputDecoration(hintText: l10n.authEnterPassword),
                onSubmitted: (_) => _submit(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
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
                    _submitting ? l10n.commonSigningIn : l10n.commonSignIn,
                  ),
                ),
              ),
              const Spacer(),
              Center(
                child: Column(
                  children: [
                    Text(
                      l10n.mobileServerDisplay(widget.controller.serverUrl),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    TextButton(
                      onPressed: _changeServer,
                      child: Text(l10n.mobileChangeServer),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
