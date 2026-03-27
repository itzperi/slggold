import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/registration_provider.dart';
import '../../../data/services/auth_service.dart';
import '../../widgets/step_indicator.dart';

class RegStep4Screen extends ConsumerStatefulWidget {
  const RegStep4Screen({super.key});

  @override
  ConsumerState<RegStep4Screen> createState() => _RegStep4ScreenState();
}

class _RegStep4ScreenState extends ConsumerState<RegStep4Screen> {
  final _addressCtrl = TextEditingController();
  final _aadhaarCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final reg = ref.read(registrationProvider);
    _addressCtrl.text = reg.address;
    if (reg.aadhaarNumber.isNotEmpty)
      _aadhaarCtrl.text = _formatAadhaar(reg.aadhaarNumber);
    if (reg.mobileNumber.isNotEmpty) _mobileCtrl.text = reg.mobileNumber;
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _aadhaarCtrl.dispose();
    _mobileCtrl.dispose();
    super.dispose();
  }

  String _formatAadhaar(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final limited = digits.substring(0, min(12, digits.length));
    final buffer = StringBuffer();
    for (int i = 0; i < limited.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(limited[i]);
    }
    return buffer.toString();
  }

  void _onAadhaarChanged(String value) {
    final formatted = _formatAadhaar(value);
    if (_aadhaarCtrl.text != formatted) {
      _aadhaarCtrl.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    ref.read(registrationProvider.notifier).setAadhaar(formatted);
  }

  String _cleanMobile(String raw) => raw.replaceAll(RegExp(r'\D'), '').trim();

  Future<void> _onCompleteRegistration() async {
    final address = _addressCtrl.text.trim();
    final mobile = _cleanMobile(_mobileCtrl.text);
    final aadhaar = _aadhaarCtrl.text.replaceAll(' ', '');

    ref.read(registrationProvider.notifier).setAddress(address);
    ref.read(registrationProvider.notifier).setMobile(mobile);

    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your residential address')),
      );
      return;
    }
    if (aadhaar.length != 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aadhaar must be exactly 12 digits')),
      );
      return;
    }
    if (mobile.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mobile number must be exactly 10 digits'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final reg = ref.read(registrationProvider);
      final profileData = await ref
          .read(authServiceProvider)
          .registerDirect(
            fullName: reg.fullName,
            dob: reg.dob!,
            age: reg.age!,
            placeOfBirth: reg.placeOfBirth,
            fatherName: reg.fatherName,
            gender: reg.gender,
            username: reg.username,
            password: reg.password,
            pin: reg.pin,
            pinLength: reg.pinLength,
            pinTypeLabel: reg.pinTypeLabel,
            address: address,
            aadhaarNumber: aadhaar,
            mobileNumber: mobile,
            nomineeName: reg.nomineeName,
            nomineeRelationship: reg.nomineeRelationship,
          );

      ref.read(currentProfileProvider.notifier).setProfile(profileData);
      ref.read(registrationProvider.notifier).reset();

      if (mounted) context.go('/register/success');
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      String errMsg = e.toString().replaceAll('Exception:', '').trim();
      if (mounted &&
          (errMsg.contains('username is already taken') ||
              errMsg.contains('Username already taken'))) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'This username is already taken. Please choose a different one.',
            ),
            backgroundColor: Colors.red,
          ),
        );
        context.go('/register/step-3');
        return;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errMsg), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    'Identity & Address',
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
                  const StepIndicator(totalSteps: 4, currentStep: 4),
                  const Spacer(),
                  const Text(
                    'STEP 4 OF 4',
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
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      padding: const EdgeInsets.only(
                        left: 24,
                        right: 24,
                        top: 40,
                        bottom: 120,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('PERMANENT RESIDENTIAL ADDRESS'),
                          const SizedBox(height: 6),
                          _textBox(
                            controller: _addressCtrl,
                            hint:
                                'House No., Street Name, Locality, Landmark...',
                            maxLines: 3,
                            onChanged: (v) => ref
                                .read(registrationProvider.notifier)
                                .setAddress(v),
                          ),
                          const SizedBox(height: 24),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _label('AADHAAR NUMBER'),
                              Row(
                                children: const [
                                  Icon(
                                    Icons.verified_user,
                                    color: Colors.green,
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'ENCRYPTED',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _textBox(
                            controller: _aadhaarCtrl,
                            hint: 'XXXX XXXX XXXX',
                            keyboardType: TextInputType.number,
                            maxLength: 14,
                            onChanged: _onAadhaarChanged,
                          ),
                          const SizedBox(height: 24),

                          _label('MOBILE NUMBER'),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                width: 72,
                                height: 56,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE5E7EB),
                                  ),
                                ),
                                child: const Text(
                                  '+91',
                                  style: TextStyle(
                                    fontFamily: 'DMMono',
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  child: TextField(
                                    controller: _mobileCtrl,
                                    keyboardType: TextInputType.phone,
                                    maxLength: 10,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    onChanged: (v) => ref
                                        .read(registrationProvider.notifier)
                                        .setMobile(_cleanMobile(v)),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      counterText: '',
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      hintText: 'Phone Number',
                                      hintStyle: TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFFD1D5DB),
                                        fontFamily: 'DMMono',
                                      ),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontFamily: 'DMMono',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          RichText(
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
                                  text:
                                      'By completing registration, you agree to our ',
                                ),
                                TextSpan(
                                  text: 'Financial Terms of Service',
                                  style: TextStyle(
                                    color: const Color(0xFF795900),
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
                          const SizedBox(height: 50),
                        ],
                      ),
                    ),

                    if (_isLoading)
                      Container(
                        color: Colors.black38,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFD4A017),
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
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF5C842), Color(0xFFC8860A)],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD4A017).withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _onCompleteRegistration,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'COMPLETE REGISTRATION',
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, color: Colors.white),
                        ],
                      ),
              ),
            ),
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

  Widget _textBox({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    int? maxLength,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
    Widget? prefixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        maxLength: maxLength,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
          counterText: '',
          hintText: hint,
          prefixIcon: prefixIcon,
          hintStyle: const TextStyle(
            fontSize: 14,
            color: Color(0xFF9CA3AF),
            fontFamily: 'DMSans',
          ),
        ),
        style: const TextStyle(fontSize: 14, fontFamily: 'DMSans'),
      ),
    );
  }
}
