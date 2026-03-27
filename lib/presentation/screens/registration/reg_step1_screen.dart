import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/slg_text_field.dart';
import '../../widgets/step_indicator.dart';

class RegStep1Screen extends ConsumerStatefulWidget {
  const RegStep1Screen({super.key});

  @override
  ConsumerState<RegStep1Screen> createState() => _RegStep1ScreenState();
}

class _RegStep1ScreenState extends ConsumerState<RegStep1Screen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();
  final _fatherCtrl = TextEditingController();
  DateTime? _selectedDob;
  int? _calculatedAge;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _placeCtrl.dispose();
    _fatherCtrl.dispose();
    super.dispose();
  }

  // Auto-calculate age from selected DOB
  void _onDobSelected(DateTime dob) {
    final now = DateTime.now();
    final age = now.year - dob.year -
      ((now.month < dob.month || (now.month == dob.month && now.day < dob.day)) ? 1 : 0);
    setState(() {
      _selectedDob = dob;
      _calculatedAge = age;
    });
    ref.read(registrationProvider.notifier).setDob(dob);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      // Min age: 18 years
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFD4A017), // gold
            surface: Color(0xFF2D1260), // purple
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) _onDobSelected(picked);
  }

  void _onContinue() {
    final notifier = ref.read(registrationProvider.notifier);
    notifier.setFullName(_nameCtrl.text);
    notifier.setPlaceOfBirth(_placeCtrl.text);
    notifier.setFatherName(_fatherCtrl.text);
    
    final error = notifier.validateStep1();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    context.push('/register/step-2');
  }

  @override
  Widget build(BuildContext context) {
    final reg = ref.watch(registrationProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF1E0A3C),
      body: SafeArea(
        child: Column(
          children: [
            // â”€â”€ PURPLE HEADER â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Icon(Icons.arrow_back, color: Color(0xFFF5C842)),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Create Your Account',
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

            // Step indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  const StepIndicator(totalSteps: 4, currentStep: 1),
                  const Spacer(),
                  const Text(
                    'STEP 1 OF 4',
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

            // â”€â”€ WHITE FORM CARD â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, -5))
                  ]
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 24, right: 24, top: 40, bottom: 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Full Name
                        _label('FULL NAME'),
                        const SizedBox(height: 6),
                        SLGTextField(
                          controller: _nameCtrl,
                          hint: 'Enter your full name',
                          onChanged: ref.read(registrationProvider.notifier).setFullName,
                        ),
                        const SizedBox(height: 24),

                        // DOB + Age (side by side)
                        Row(
                          children: [
                            Expanded(
                              flex: 7,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('DATE OF BIRTH'),
                                  const SizedBox(height: 6),
                                  GestureDetector(
                                    onTap: _pickDate,
                                    child: Container(
                                      height: 56,
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: const Color(0xFFE5E7EB)),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _selectedDob != null
                                              ? '${_selectedDob!.day.toString().padLeft(2,'0')} / ${_selectedDob!.month.toString().padLeft(2,'0')} / ${_selectedDob!.year}'
                                              : 'DD / MM / YYYY',
                                            style: TextStyle(
                                              fontFamily: 'DMSans',
                                              color: _selectedDob != null
                                                ? const Color(0xFF1A1A2E)
                                                : const Color(0xFF9CA3AF),
                                            ),
                                          ),
                                          const Icon(Icons.calendar_today, size: 20, color: Color(0xFF795900)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('AGE'),
                                  const SizedBox(height: 6),
                                  Container(
                                    height: 56,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F4F6),
                                      border: Border.all(color: const Color(0xFFE5E7EB)),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _calculatedAge != null ? '$_calculatedAge' : '--',
                                      style: const TextStyle(
                                        fontFamily: 'DMMono',
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF817662),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Place of Birth
                        _label('PLACE OF BIRTH'),
                        const SizedBox(height: 6),
                        SLGTextField(
                          controller: _placeCtrl,
                          hint: 'City or Region',
                          onChanged: ref.read(registrationProvider.notifier).setPlaceOfBirth,
                        ),
                        const SizedBox(height: 24),

                        // Father's Name
                        _label('FATHER\'S NAME'),
                        const SizedBox(height: 6),
                        SLGTextField(
                          controller: _fatherCtrl,
                          hint: 'Full name of father',
                          onChanged: ref.read(registrationProvider.notifier).setFatherName,
                        ),
                        const SizedBox(height: 24),

                        // Gender â€” pill selector (Male / Female / Other)
                        _label('GENDER'),
                        const SizedBox(height: 6),
                        Row(
                          children: ['male', 'female', 'other'].map((g) {
                            final isSelected = reg.gender == g;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: g != 'other' ? 8 : 0,
                                ),
                                child: GestureDetector(
                                  onTap: () => ref.read(registrationProvider.notifier).setGender(g),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected ? const Color(0xFFFFDFA0) : Colors.white,
                                      border: Border.all(
                                        color: isSelected ? const Color(0xFFD4A017) : const Color(0xFFE5E7EB),
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      g[0].toUpperCase() + g.substring(1),
                                      style: TextStyle(
                                        fontFamily: 'DMSans',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: isSelected ? const Color(0xFF5C4300) : const Color(0xFF4F4634),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 32),

                        // CONTINUE Button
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
                                color: const Color(0xFFD4A017).withValues(alpha: 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ]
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
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                              height: 1.5,
                            ),
                            children: [
                              TextSpan(text: 'By continuing, you agree to our '),
                              TextSpan(
                                text: 'Terms of Service',
                                style: TextStyle(color: Color(0xFF795900), fontWeight: FontWeight.w500),
                              ),
                              TextSpan(text: ' and '),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: TextStyle(color: Color(0xFF795900), fontWeight: FontWeight.w500),
                              ),
                              TextSpan(text: '.'),
                            ]
                          )
                        ),
                        
                        const SizedBox(height: 50), // padding for floating detail if needed
                      ],
                    ),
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

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'DMSans',
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: Color(0xFF4F4634),
      letterSpacing: 1.0,
    ),
  );
}
