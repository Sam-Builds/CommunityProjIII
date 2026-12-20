import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';

class KioskLoginScreen extends StatefulWidget {
  const KioskLoginScreen({
    super.key,
    required this.controller,
  });

  final KioskController controller;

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
    final username = _usernameController.text.trim();
    final secret = _secretController.text.trim();
    if (username.isEmpty || secret.isEmpty) {
      setState(() => _error = 'Enter username and ${_usePassword ? 'password' : 'PIN'}.');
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
        setState(() => _error = e.message);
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
    final connected = widget.controller.isConnected;
    final platformLabel = widget.controller.capabilities.platform.name;

    return Scaffold(
      backgroundColor: extra.sidebar,
      body: Center(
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
                    Text('Shop POS', style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Counter sign-in',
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
                        connected ? 'Connected to server' : 'Offline',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: connected ? extra.success : scheme.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Username', style: theme.textTheme.bodyMedium),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _usernameController,
                      decoration: const InputDecoration(
                        hintText: 'Enter username',
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _usePassword ? 'Password' : 'PIN',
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
                        hintText: _usePassword ? 'Enter password' : '••••',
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
                        child: Text(_isLoading ? 'Signing in...' : 'Sign in'),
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
                            ? 'Sign in with 4-digit PIN'
                            : 'Use a different account',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.controller.counterLabel} · $platformLabel kiosk',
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
    );
  }
}
