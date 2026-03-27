import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/registration_provider.dart';
import '../../../data/services/auth_service.dart';

class PinEntryScreen extends ConsumerStatefulWidget {
  const PinEntryScreen({super.key});

  @override
  ConsumerState<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends ConsumerState<PinEntryScreen>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  bool _isLoading = false;
  late int _pinLength;
  int _wrongAttempts = 0;
  DateTime? _lockedUntil;
  bool _showErrorVisual = false;
  String? _pinErrorText;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(currentProfileProvider);
    _pinLength = profile?['pin_length'] ?? 6;
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: -8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: 0), weight: 1),
    ]).animate(_shakeController);
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onKeyPress(String key) {
    if (_isLoading) return;
    if (_isLockedOut) return;

    setState(() {
      if (key == 'backspace') {
        if (_pin.isNotEmpty) {
          _pin = _pin.substring(0, _pin.length - 1);
        }
      } else if (_pin.length < _pinLength) {
        _pin += key;
        if (_pin.length == _pinLength) {
          _verifyPin();
        }
      }
    });
  }

  Future<void> _verifyPin() async {
    setState(() => _isLoading = true);

    try {
      final userProfile = ref.read(currentProfileProvider);
      if (userProfile == null || userProfile['id'] == null) {
        throw Exception('Session expired. Please log in again.');
      }

      final storedPinHash = userProfile['pin_hash'] as String?;
      if (storedPinHash == null) {
        throw Exception('PIN not set up. Please register again.');
      }

      final authService = ref.read(authServiceProvider);
      final isValid = authService.verifyPin(_pin, storedPinHash);

      if (isValid) {
        if (mounted) context.go('/home');
      } else {
        HapticFeedback.heavyImpact();
        _wrongAttempts += 1;
        setState(() {
          _isLoading = false;
          _pin = '';
          _showErrorVisual = true;
          _pinErrorText = 'Incorrect PIN';
        });
        _shakeController.forward(from: 0);
        Future.delayed(const Duration(milliseconds: 400), () {
          if (!mounted) return;
          setState(() => _showErrorVisual = false);
        });
        if (_wrongAttempts >= 5) {
          setState(() {
            _lockedUntil = DateTime.now().add(const Duration(minutes: 30));
            _pinErrorText = null;
          });
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _pin = '';
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.read(currentProfileProvider);
    final fullName = (profile?['full_name'] ?? 'User').toString().trim();
    final firstName = fullName.isEmpty ? 'User' : fullName.split(' ').first;
    final firstLetter = firstName.isEmpty ? 'U' : firstName[0].toUpperCase();
    final biometricEnabled = profile?['biometric_enabled'] == true;

    return Scaffold(
      backgroundColor: const Color(0xFF1E0A3C),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
            const SizedBox(height: 60),

            // Avatar
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
                border: Border.all(color: const Color(0xFFF5C842), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF5C842).withValues(alpha: 0.2),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Text(
                firstLetter,
                style: const TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF5C842),
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Welcome back, $firstName',
              style: const TextStyle(
                fontFamily: 'CormorantGaramond',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter Vault PIN to continue',
              style: TextStyle(
                fontFamily: 'DMSans',
                fontSize: 14,
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: 48),

            // PIN Dots with shake animation on wrong PIN
            AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) => Transform.translate(
                offset: Offset(_shakeAnimation.value, 0),
                child: child,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pinLength, (index) {
                  final isFilled = index < _pin.length;
                  return Container(
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isFilled
                          ? (_showErrorVisual
                                ? Colors.red
                                : const Color(0xFFD4A017))
                          : const Color(0xFF3D1A7A),
                      shape: BoxShape.circle,
                      boxShadow: isFilled
                          ? [
                              BoxShadow(
                                color: const Color(
                                  0xFFF5C842,
                                ).withValues(alpha: 0.5),
                                blurRadius: 10,
                              ),
                            ]
                          : null,
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 24),
            if (_pinErrorText != null)
              Text(
                _pinErrorText!,
                style: const TextStyle(
                  fontFamily: 'DMSans',
                  fontSize: 13,
                  color: Colors.redAccent,
                ),
              ),
            if (_isLockedOut)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Too many attempts. Try again in ${_lockoutMinutesRemaining} min.',
                  style: const TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 13,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            if (_isLoading)
              const CircularProgressIndicator(color: Color(0xFFD4A017)),

            const Spacer(),

            // Numpad
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
              decoration: const BoxDecoration(
                color: Color(0xFF2D1260),
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Column(
                children: [
                  _numRow(['1', '2', '3']),
                  const SizedBox(height: 24),
                  _numRow(['4', '5', '6']),
                  const SizedBox(height: 24),
                  _numRow(['7', '8', '9']),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const _NumPadButton(
                        label: 'face',
                        isIcon: true,
                        icon: Icons.fingerprint,
                        isActive: false,
                      ),
                      _NumPadButton(label: '0', onTap: () => _onKeyPress('0')),
                      _NumPadButton(
                        label: 'back',
                        isIcon: true,
                        icon: Icons.backspace_outlined,
                        onTap: () => _onKeyPress('backspace'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (biometricEnabled)
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Biometric unlock coming soon')),
                        );
                      },
                      child: const Text(
                        'Use Biometric',
                        style: TextStyle(
                          color: Color(0xFFF5C842),
                          fontFamily: 'DMSans',
                        ),
                      ),
                    ),
                  // Logout / switch account
                  TextButton(
                    onPressed: () {
                      ref.read(authServiceProvider).signOut();
                      ref
                          .read(currentProfileProvider.notifier)
                          .setProfile(null);
                      context.go('/splash');
                    },
                    child: const Text(
                      'Sign out',
                      style: TextStyle(
                        color: Colors.white54,
                        fontFamily: 'DMSans',
                      ),
                    ),
                  ),
                ],
              ),
            ),
              ],
            ),
            if (_isLockedOut)
              Positioned.fill(
                child: Container(
                  color: const Color(0xFF1E0A3C).withValues(alpha: 0.96),
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_clock,
                        size: 72,
                        color: Color(0xFFF5C842),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Account Temporarily Locked',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Too many incorrect PIN attempts.\nTry again in ${_lockoutMinutesRemaining} minutes.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed: () {
                          ref.read(authServiceProvider).signOut();
                          ref
                              .read(currentProfileProvider.notifier)
                              .setProfile(null);
                          context.go('/login');
                        },
                        child: const Text(
                          'Sign out',
                          style: TextStyle(
                            color: Color(0xFFF5C842),
                            fontFamily: 'DMSans',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _numRow(List<String> keys) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: keys
        .map((k) => _NumPadButton(label: k, onTap: () => _onKeyPress(k)))
        .toList(),
  );

  bool get _isLockedOut {
    if (_lockedUntil == null) return false;
    if (DateTime.now().isAfter(_lockedUntil!)) {
      _wrongAttempts = 0;
      _lockedUntil = null;
      _pinErrorText = null;
      return false;
    }
    return true;
  }

  int get _lockoutMinutesRemaining {
    if (_lockedUntil == null) return 0;
    final diff = _lockedUntil!.difference(DateTime.now());
    if (diff.inSeconds <= 0) return 0;
    return (diff.inSeconds / 60).ceil();
  }
}

class _NumPadButton extends StatefulWidget {
  final String label;
  final bool isIcon;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isActive;

  const _NumPadButton({
    required this.label,
    this.isIcon = false,
    this.icon,
    this.onTap,
    this.isActive = true,
  });

  @override
  State<_NumPadButton> createState() => _NumPadButtonState();
}

class _NumPadButtonState extends State<_NumPadButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) return const SizedBox(width: 70, height: 70);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        if (widget.onTap != null) widget.onTap!();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _isPressed
                ? Colors.white.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.05),
          ),
          child: Center(
            child: widget.isIcon
                ? Icon(
                    widget.icon,
                    color: Colors.white,
                    size: widget.label == 'face' ? 36 : 28,
                  )
                : Text(
                    widget.label,
                    style: const TextStyle(
                      fontFamily: 'DMMono',
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
