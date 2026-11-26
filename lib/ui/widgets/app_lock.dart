import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:wallet/ui/theme.dart';

/// Covers the whole app until the user unlocks with fingerprint, face or the
/// device PIN/pattern/password. Locks again when the app comes back after
/// being in the background longer than [relockAfter].
class AppLock extends StatefulWidget {
  const AppLock({super.key, required this.child, this.relockAfter = const Duration(seconds: 30)});

  final Widget child;
  final Duration relockAfter;

  @override
  State<AppLock> createState() => _AppLockState();
}

class _AppLockState extends State<AppLock> with WidgetsBindingObserver {
  final _auth = LocalAuthentication();
  bool _locked = true;
  bool _authInProgress = false;
  DateTime? _backgroundedAt;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The system auth prompt itself pauses/resumes the app; ignore that.
    if (_authInProgress) return;

    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _backgroundedAt ??= DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final since = _backgroundedAt;
      _backgroundedAt = null;
      if (!_locked && since != null && DateTime.now().difference(since) >= widget.relockAfter) {
        setState(() => _locked = true);
        _unlock();
      }
    }
  }

  Future<void> _unlock() async {
    if (_authInProgress || !_locked) return;
    _authInProgress = true;
    setState(() => _error = null);
    try {
      final ok = await _auth.authenticate(
        localizedReason: 'Unlock Cardfold to view your cards',
        options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
      );
      if (ok) _setUnlocked();
    } on PlatformException catch (e) {
      // No screen lock / biometrics on this device: nothing to authenticate
      // against, so don't lock the user out of their own cards.
      if (e.code == auth_error.notAvailable ||
          e.code == auth_error.passcodeNotSet ||
          e.code == auth_error.notEnrolled) {
        _setUnlocked();
      } else if (mounted) {
        setState(() => _error = e.message ?? 'Authentication failed. Try again.');
      }
    } finally {
      _authInProgress = false;
    }
  }

  void _setUnlocked() {
    if (mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_locked) Positioned.fill(child: _LockScreen(onUnlock: _unlock, error: _error)),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.onUnlock, this.error});

  final VoidCallback onUnlock;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.teal,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.lock_rounded, color: AppColors.amber, size: 44),
              ),
              const SizedBox(height: 24),
              const Text(
                'Cardfold is locked',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
              const SizedBox(height: 8),
              const Text(
                'Use your fingerprint, face or screen lock to see your cards.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: AppColors.muted),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.danger)),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onUnlock,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Unlock'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
