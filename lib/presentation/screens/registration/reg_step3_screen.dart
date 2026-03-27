import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/registration_provider.dart';
import '../../../data/services/auth_service.dart';
import '../../widgets/slg_text_field.dart';
import '../../widgets/step_indicator.dart';

class RegStep3Screen extends ConsumerStatefulWidget {
  const RegStep3Screen({super.key});

  @override
  ConsumerState<RegStep3Screen> createState() => _RegStep3ScreenState();
}

class _RegStep3ScreenState extends ConsumerState<RegStep3Screen> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();

  Timer? _debounceTimer;
  bool _checkingUsername = false;
  bool? _usernameAvailable;
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _obscurePin = true;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    final reg = ref.read(registrationProvider);
    if (reg.username.isNotEmpty) {
      _usernameCtrl.text = reg.username;
      _checkUsername(reg.username);
    }
    _passwordCtrl.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  void _onPasswordChanged() {
    setState(() {
      _passwordError = _validatePassword(_passwordCtrl.text);
    });
  }

  String? _validatePassword(String pwd) {
    if (pwd.isEmpty) return null;
    if (pwd.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(pwd))
      return 'Password must contain at least one uppercase letter';
    if (!RegExp(r'[0-9]').hasMatch(pwd))
      return 'Password must contain at least one number';
    if (!RegExp(r'[!@#\$&*~]').hasMatch(pwd))
      return r'Password must contain at least one special character (!@#$&*~)';
    return null;
  }

  int _passwordStrength(String pwd) {
    int s = 0;
    if (pwd.length >= 8) s++;
    if (RegExp(r'[A-Z]').hasMatch(pwd) && RegExp(r'[0-9]').hasMatch(pwd)) s++;
    if (RegExp(r'[!@#$&*~]').hasMatch(pwd)) s++;
    return s;
  }

  Future<void> _checkUsername(String username) async {
    final formattedName = username.trim().toLowerCase();

    if (formattedName.length < 4) {
      if (mounted)
        setState(() {
          _usernameAvailable = null;
          _checkingUsername = false;
        });
      ref.read(registrationProvider.notifier).setUsername('');
      return;
    }

    if (!RegExp(r'^[a-z0-9_\.]+$').hasMatch(formattedName)) {
      if (mounted)
        setState(() {
          _usernameAvailable = false;
          _checkingUsername = false;
        });
      return;
    }

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 700), () async {
      setState(() => _checkingUsername = true);

      try {
        final authService = ref.read(authServiceProvider);
        final available = await authService.isUsernameAvailable(formattedName);

        if (mounted) {
          setState(() {
            _usernameAvailable = available;
            _checkingUsername = false;
          });
          if (available) {
            ref.read(registrationProvider.notifier).setUsername(formattedName);
          }
        }
      } catch (e) {
        if (mounted)
          setState(() {
            _checkingUsername = false;
            _usernameAvailable = null;
          });
      }
    });
  }

  void _onContinue() {
    final notifier = ref.read(registrationProvider.notifier);

    notifier.setUsername(_usernameCtrl.text);
    notifier.setPassword(_passwordCtrl.text);
    notifier.setPin(_pinCtrl.text);

    if (_usernameAvailable == false || _usernameAvailable == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a valid username')),
      );
      return;
    }

    if (_passwordCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a password')));
      return;
    }

    if (_passwordError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_passwordError!)));
      return;
    }

    if (_passwordCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }

    if (_pinCtrl.text.length != ref.read(registrationProvider).pinLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'PIN must be exactly ${ref.read(registrationProvider).pinLength} digits',
          ),
        ),
      );
      return;
    }

    if (!RegExp(r'^\d+$').hasMatch(_pinCtrl.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN must contain only digits')),
      );
      return;
    }

    context.push('/register/step-4');
  }

  @override
  Widget build(BuildContext context) {
    final reg = ref.watch(registrationProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF1E0A3C),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFFF5C842),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Account & Security',
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  const StepIndicator(totalSteps: 4, currentStep: 3),
                  const Spacer(),
                  const Text(
                    'STEP 3 OF 4',
                    style: TextStyle(
                      fontFamily: 'DMMono',
                      fontSize: 10,
                      color: Colors.white60,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 20,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 40,
                    bottom: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('USERNAME'),
                      const SizedBox(height: 6),
                      SLGTextField(
                        controller: _usernameCtrl,
                        hint: 'Choose a unique username',
                        onChanged: _checkUsername,
                        prefixIcon: const Icon(
                          Icons.alternate_email,
                          color: Color(0xFF9CA3AF),
                          size: 20,
                        ),
                        suffix: _checkingUsername
                            ? const Padding(
                                padding: EdgeInsets.all(14.0),
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : _usernameAvailable == true
                            ? const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 20,
                              )
                            : _usernameAvailable == false
                            ? const Icon(
                                Icons.cancel,
                                color: Colors.red,
                                size: 20,
                              )
                            : null,
                      ),
                      if (_usernameCtrl.text.isNotEmpty &&
                          _usernameAvailable != null &&
                          !_checkingUsername)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            _usernameAvailable!
                                ? 'Username is available'
                                : 'Username is taken or invalid',
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              fontSize: 12,
                              color: _usernameAvailable!
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),

                      _label('PASSWORD'),
                      const SizedBox(height: 6),
                      SLGTextField(
                        controller: _passwordCtrl,
                        hint: '••••••••',
                        obscure: _obscurePass,
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Color(0xFF9CA3AF),
                          size: 20,
                        ),
                        suffix: GestureDetector(
                          onTap: () =>
                              setState(() => _obscurePass = !_obscurePass),
                          child: Icon(
                            _obscurePass
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: const Color(0xFF9CA3AF),
                            size: 20,
                          ),
                        ),
                      ),
                      if (_passwordCtrl.text.isNotEmpty)
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _strengthBar(1, _passwordCtrl.text),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: _strengthBar(2, _passwordCtrl.text),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: _strengthBar(3, _passwordCtrl.text),
                                  ),
                                ],
                              ),
                            ),
                            if (_passwordError != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 6, left: 4),
                                child: Text(
                                  _passwordError!,
                                  style: const TextStyle(
                                    fontFamily: 'DMSans',
                                    fontSize: 12,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      const SizedBox(height: 24),

                      _label('CONFIRM PASSWORD'),
                      const SizedBox(height: 6),
                      SLGTextField(
                        controller: _confirmCtrl,
                        hint: '••••••••',
                        obscure: _obscureConfirm,
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Color(0xFF9CA3AF),
                          size: 20,
                        ),
                        suffix: GestureDetector(
                          onTap: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                          child: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: const Color(0xFF9CA3AF),
                            size: 20,
                          ),
                        ),
                      ),
                      if (_confirmCtrl.text.isNotEmpty &&
                          _confirmCtrl.text != _passwordCtrl.text)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: const Text(
                            'Passwords do not match',
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              fontSize: 12,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      const SizedBox(height: 32),

                      _label('VAULT PIN TYPE'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildPinTypeCard(
                              4,
                              '4-Digit',
                              'Standard access',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildPinTypeCard(
                              6,
                              '6-Digit',
                              'Advanced vault seq',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      _label('SET VAULT PIN'),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: TextField(
                          controller: _pinCtrl,
                          obscureText: _obscurePin,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          maxLength: reg.pinLength,
                          onChanged: (v) =>
                              ref.read(registrationProvider.notifier).setPin(v),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.all(16),
                            counterText: '',
                            hintText: 'Enter your ${reg.pinLength}-digit PIN',
                            prefixIcon: const Icon(
                              Icons.pin,
                              color: Color(0xFF9CA3AF),
                              size: 20,
                            ),
                            suffixIcon: GestureDetector(
                              onTap: () =>
                                  setState(() => _obscurePin = !_obscurePin),
                              child: Icon(
                                _obscurePin
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: const Color(0xFF9CA3AF),
                                size: 20,
                              ),
                            ),
                            hintStyle: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF9CA3AF),
                              fontFamily: 'DMSans',
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: 'DMMono',
                            letterSpacing: 4.0,
                          ),
                        ),
                      ),

                      const SizedBox(height: 48),

                      Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF5C842), Color(0xFFC8860A)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFFD4A017,
                              ).withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _onContinue,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'CONTINUE',
                                style: TextStyle(
                                  fontFamily: 'DMSans',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.chevron_right, color: Colors.white),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                      Center(
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              fontSize: 10,
                              color: Color(0xFF4F4634),
                              height: 1.5,
                            ),
                            children: [
                              TextSpan(
                                text: 'By continuing, you agree to our ',
                              ),
                              TextSpan(
                                text: 'Financial Terms of Service',
                                style: TextStyle(
                                  color: Color(0xFF795900),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              TextSpan(
                                text:
                                    '\nand acknowledge our data privacy standards.',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 4,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5C842), Color(0xFFC8860A), Color(0xFFF5C842)],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: Text(
      text,
      style: const TextStyle(
        fontFamily: 'DMSans',
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: Color(0xFF4F4634),
        letterSpacing: 1.0,
      ),
    ),
  );

  Widget _strengthBar(int level, String password) {
    Color bColor = const Color(0xFFE5E7EB);
    final strength = _passwordStrength(password);

    if (strength >= level) {
      if (strength == 1) bColor = Colors.red;
      if (strength == 2) bColor = Colors.orange;
      if (strength == 3) bColor = Colors.green;
    }

    return Container(
      height: 4,
      decoration: BoxDecoration(
        color: bColor,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildPinTypeCard(int length, String label, String sublabel) {
    final reg = ref.watch(registrationProvider);
    final isSelected = reg.pinLength == length;

    return GestureDetector(
      onTap: () {
        ref.read(registrationProvider.notifier).setPinType(length);
        _pinCtrl.clear();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF2D1260),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFD4A017)
                : const Color(0xFF3D1A7A),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(
                length,
                (_) => Container(
                  margin: const EdgeInsets.only(right: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFD4A017)
                        : Colors.white38,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'DMSans',
              ),
            ),
            Text(
              sublabel,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 11,
                fontFamily: 'DMSans',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
