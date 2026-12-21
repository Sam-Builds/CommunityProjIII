import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';

class KioskLoginScreen extends StatefulWidget {
  const KioskLoginScreen({
    super.key,
    required this.controller,
    this.localeController,
  });

  final KioskController controller;
  final LocaleController? localeController;

  @override
  State<KioskLoginScreen> createState() => _KioskLoginScreenState();
}

class _KioskLoginScreenState extends State<KioskLoginScreen> {
  final _usernameController = TextEditingController();
  final _secretController = TextEditingController();
  bool _usePassword = false;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _usernameController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final username = _usernameController.text.trim();
    final secret = _secretController.text.trim();
    if (username.isEmpty || secret.isEmpty) {
      setState(
        () => _error = _usePassword
            ? l10n.authEnterCredentialsError
            : l10n.authEnterPinCredentialsError,
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (_usePassword) {
        await widget.controller.loginWithPassword(username, secret);
      } else {
        await widget.controller.loginWithPin(username, secret);
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = ApiErrorLocalizer.localize(context.l10n, e));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final l10n = context.l10n;
    final connected = widget.controller.isConnected;
    final platformLabel = widget.controller.capabilities.platform.name;

    return Scaffold(
      backgroundColor: extra.sidebar,
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.appTitle, style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 4),
                        Text(
                          l10n.authCounterSignIn,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: connected
                                ? extra.successContainer
                                : scheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            connected
                                ? l10n.authConnectedToServer
                                : l10n.commonOffline,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: connected ? extra.success : scheme.error,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l10n.authUsername,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _usernameController,
                          decoration: InputDecoration(
                            hintText: l10n.authEnterUsername,
                          ),
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _usePassword ? l10n.authPassword : l10n.authPin,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _secretController,
                          obscureText: true,
                          keyboardType: _usePassword
                              ? TextInputType.text
                              : TextInputType.number,
                          maxLength: _usePassword ? null : 4,
                          decoration: InputDecoration(
                            hintText: _usePassword ? l10n.authEnterPassword : '••••',
                            counterText: '',
                          ),
                          onSubmitted: (_) => _submit(),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: ShopPosButtonStyles.kiosk(scheme),
                            onPressed: _isLoading ? null : _submit,
                            child: Text(
                              _isLoading ? l10n.commonSigningIn : l10n.commonSignIn,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _usePassword = !_usePassword;
                              _secretController.clear();
                              _error = null;
                            });
                          },
                          child: Text(
                            _usePassword
                                ? l10n.authSignInWithPin
                                : l10n.authUseDifferentAccount,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.kioskCounterPlatform(
                            widget.controller.counterLabel,
                            platformLabel,
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.localeController != null)
            Positioned(
              top: 20,
              right: 24,
              child: LanguageSwitchButton(
                controller: widget.localeController!,
                foregroundColor: extra.onSidebar,
                borderColor: extra.onSidebar.withValues(alpha: 0.35),
                backgroundColor: extra.sidebarActive,
              ),
            ),
        ],
      ),
    );
  }
}
