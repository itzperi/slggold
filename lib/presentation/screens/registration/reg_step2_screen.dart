import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/step_indicator.dart';

class RegStep2Screen extends ConsumerStatefulWidget {
  const RegStep2Screen({super.key});

  @override
  ConsumerState<RegStep2Screen> createState() => _RegStep2ScreenState();
}

class _RegStep2ScreenState extends ConsumerState<RegStep2Screen> {
  final _nomineeNameCtrl = TextEditingController();
  String _selectedRelationship = '';

  final List<String> _relationships = [
    'Spouse',
    'Child',
    'Parent',
    'Sibling',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final reg = ref.read(registrationProvider);
    _nomineeNameCtrl.text = reg.nomineeName;
    _selectedRelationship = reg.nomineeRelationship;
  }

  @override
  void dispose() {
    _nomineeNameCtrl.dispose();
    super.dispose();
  }

  void _onContinue() {
    final nomineeName = _nomineeNameCtrl.text.trim();
    final relationship = _selectedRelationship.trim();

    if (nomineeName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter nominee name')),
      );
      return;
    }
    if (relationship.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select nominee relationship')),
      );
      return;
    }

    ref.read(registrationProvider.notifier).setNomineeName(nomineeName);
    ref.read(registrationProvider.notifier).setNomineeRelationship(relationship);
    context.push('/register/step-3');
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
                    child: const Icon(Icons.arrow_back, color: Color(0xFFF5C842)),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Nominee Details',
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
                  const StepIndicator(totalSteps: 4, currentStep: 2),
                  const Spacer(),
                  const Text(
                    'STEP 2 OF 4',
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
                    BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, -5))
                  ]
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 24, right: 24, top: 40, bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8E1),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFD4A017), width: 2),
                              ),
                              child: const Icon(Icons.person_add_outlined,
                                  color: Color(0xFFD4A017), size: 30),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Add a Nominee',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E0A3C),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Your nominee will be notified in case\nof any unforeseen circumstances.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'DMSans',
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),

                      _label('NOMINEE FULL NAME'),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: TextField(
                          controller: _nomineeNameCtrl,
                          textCapitalization: TextCapitalization.words,
                          onChanged: (v) => ref.read(registrationProvider.notifier).setNomineeName(v),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(16),
                            hintText: 'Enter nominee full name',
                            hintStyle: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF), fontFamily: 'DMSans'),
                            prefixIcon: Icon(Icons.person_outline, color: Color(0xFF9CA3AF), size: 20),
                          ),
                          style: const TextStyle(fontSize: 14, fontFamily: 'DMSans'),
                        ),
                      ),
                      const SizedBox(height: 24),

                      _label('RELATIONSHIP'),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _relationships.map((rel) {
                          final isSelected = _selectedRelationship == rel;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedRelationship = rel);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFFFDFA0) : Colors.white,
                                border: Border.all(
                                  color: isSelected ? const Color(0xFFD4A017) : const Color(0xFFE5E7EB),
                                  width: isSelected ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                rel,
                                style: TextStyle(
                                  fontFamily: 'DMSans',
                                  fontSize: 14,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? const Color(0xFF5C4300) : const Color(0xFF4F4634),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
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
}
