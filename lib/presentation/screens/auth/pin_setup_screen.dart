import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/registration_provider.dart';
import '../../../data/services/auth_service.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirming = false;
  bool _isLoading = false;
  late int _pinLength;
  
  @override
  void initState() {
    super.initState();
    final profile = ref.read(currentProfileProvider);
    _pinLength = profile?['pin_length'] ?? 6; // Default to 6 if null
  }

  void _onKeyPress(String key) {
    if (_isLoading) return;

    setState(() {
      final currentTarget = _isConfirming ? _confirmPin : _pin;
      
      if (key == 'backspace') {
        if (currentTarget.isNotEmpty) {
          if (_isConfirming) {
            _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
          } else {
            _pin = _pin.substring(0, _pin.length - 1);
          }
        }
      } else if (currentTarget.length < _pinLength) {
        if (_isConfirming) {
          _confirmPin += key;
          if (_confirmPin.length == _pinLength) _submitPin();
        } else {
          _pin += key;
          if (_pin.length == _pinLength) {
             Future.delayed(const Duration(milliseconds: 200), () {
                setState(() => _isConfirming = true);
             });
          }
        }
      }
    });
  }

  Future<void> _submitPin() async {
    if (_pin != _confirmPin) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PINs do not match. Try again.')));
      setState(() {
        _pin = '';
        _confirmPin = '';
        _isConfirming = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userProfile = ref.read(currentProfileProvider);
      if (userProfile == null || userProfile['id'] == null) {
         throw Exception('User profile not found. Please log in again.');
      }
      
      final userId = userProfile['id'];
      await ref.read(authServiceProvider).setupPin(userId, _pin);

      // Successfully saved! Go Home
      if (mounted) context.go('/home'); // Or dashboard route
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      setState(() {
        _pin = '';
        _confirmPin = '';
        _isConfirming = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayPin = _isConfirming ? _confirmPin : _pin;
    
    return Scaffold(
      backgroundColor: const Color(0xFF1E0A3C),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),
            Text(
              _isConfirming ? 'Confirm Vault PIN' : 'Create Vault PIN',
              style: const TextStyle(
                fontFamily: 'CormorantGaramond',
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Enter $_pinLength digits to secure your account',
              style: const TextStyle(
                fontFamily: 'DMSans',
                fontSize: 14,
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: 60),

            // PIN Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pinLength, (index) {
                final isFilled = index < displayPin.length;
                return Container(
                  width: 16, height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isFilled ? const Color(0xFFD4A017) : const Color(0xFF3D1A7A),
                    shape: BoxShape.circle,
                    boxShadow: isFilled ? [
                      BoxShadow(color: const Color(0xFFF5C842).withValues(alpha: 0.5), blurRadius: 10)
                    ] : null,
                  ),
                );
              }),
            ),
            
            const SizedBox(height: 24),
            if (_isLoading) const CircularProgressIndicator(color: Color(0xFFD4A017)),

            const Spacer(),

            // Custom Numpad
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
                      const _NumPadButton(label: '', isActive: false),
                      _NumPadButton(label: '0', onTap: () => _onKeyPress('0')),
                      _NumPadButton(
                        label: 'back', 
                        isIcon: true, 
                        icon: Icons.backspace_outlined, 
                        onTap: () => _onKeyPress('backspace')
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _numRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((k) => _NumPadButton(label: k, onTap: () => _onKeyPress(k))).toList(),
    );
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
          width: 70, height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _isPressed ? Colors.white.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
          ),
          child: Center(
            child: widget.isIcon
              ? Icon(widget.icon, color: Colors.white, size: 28)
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
