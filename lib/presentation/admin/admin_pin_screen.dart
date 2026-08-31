import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_export.dart';
import 'admin_screen.dart';

/// Opens the hidden Admin area: create a PIN the first time, then unlock.
Future<void> openAdmin(BuildContext context) async {
  final gate = await AdminGateService.create();
  if (!context.mounted) return;
  final ok = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => AdminPinScreen(gate: gate)),
  );
  if (ok == true && context.mounted) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AdminScreen(gate: gate)),
    );
  }
}

class AdminPinScreen extends StatefulWidget {
  const AdminPinScreen({super.key, required this.gate});
  final AdminGateService gate;

  @override
  State<AdminPinScreen> createState() => _AdminPinScreenState();
}

class _AdminPinScreenState extends State<AdminPinScreen> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _busy = false;

  bool get _setup => !widget.gate.hasPin;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pin = _pin.text.trim();
    setState(() => _error = null);
    if (pin.length < 4 || pin.length > 6) {
      setState(() => _error = 'PIN must be 4–6 digits');
      return;
    }
    setState(() => _busy = true);
    try {
      if (_setup) {
        if (pin != _confirm.text.trim()) {
          setState(() => _error = 'PINs do not match');
          return;
        }
        await widget.gate.setPin(pin);
        if (mounted) Navigator.pop(context, true);
      } else {
        final lock = widget.gate.lockRemaining;
        if (lock != null) {
          setState(() => _error = 'Locked. Try again in ${lock.inSeconds}s');
          return;
        }
        final ok = await widget.gate.verifyPin(pin);
        if (ok) {
          if (mounted) Navigator.pop(context, true);
        } else {
          HapticFeedback.heavyImpact();
          setState(() => _error = 'Incorrect PIN');
          _pin.clear();
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgot() async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset admin PIN'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
              labelText: 'Reset code (from the app builder)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('Reset')),
        ],
      ),
    );
    if (code == null) return;
    if (widget.gate.resetWithCode(code)) {
      await widget.gate.reset();
      if (mounted) setState(() => _error = 'PIN cleared. Set a new one.');
    } else {
      if (mounted) setState(() => _error = 'Invalid reset code');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_setup ? 'Set admin PIN' : 'Admin')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Icon(Icons.lock_rounded,
                size: 44, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              _setup
                  ? 'Create a PIN to protect the admin area on this device.'
                  : 'Enter the admin PIN to continue.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _pin,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              autofocus: true,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration:
                  const InputDecoration(labelText: 'PIN', counterText: ''),
              onSubmitted: (_) => _submit(),
            ),
            if (_setup) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _confirm,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Confirm PIN', counterText: ''),
                onSubmitted: (_) => _submit(),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: Text(_setup ? 'Save PIN' : 'Unlock'),
            ),
            if (!_setup)
              TextButton(onPressed: _forgot, child: const Text('Forgot PIN?')),
          ],
        ),
      ),
    );
  }
}
