import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/registration_provider.dart';

class RegSuccessScreen extends ConsumerStatefulWidget {
  const RegSuccessScreen({super.key});

  @override
  ConsumerState<RegSuccessScreen> createState() => _RegSuccessScreenState();
}

class _RegSuccessScreenState extends ConsumerState<RegSuccessScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn));
    
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentProfileProvider);
    final username = profile?['username'] ?? 'User';
    final accountNo = profile?['id']?.toString().substring(0, 8).toUpperCase() ?? 'PENDING';

    return Scaffold(
      backgroundColor: const Color(0xFF1E0A3C),
      body: Stack(
        children: [
          // Background ambient
          Center(
            child: Container(
              width: 600, height: 600,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF5C842).withValues(alpha: 0.05),
                boxShadow: [
                  BoxShadow(color: const Color(0xFFF5C842).withValues(alpha: 0.05), blurRadius: 100, spreadRadius: 40)
                ]
              ),
            ),
          ),
          
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  
                  // Central Card
                  ScaleTransition(
                    scale: _scaleAnim,
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF5C842).withValues(alpha: 0.15),
                              blurRadius: 40, offset: const Offset(0, 20)
                            )
                          ]
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 80, height: 80,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [Color(0xFFF5C842), Color(0xFFC8860A)],
                                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                                ),
                              ),
                              child: const Icon(Icons.check, size: 40, color: Colors.white),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Welcome to SLG Golds!',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E0A3C),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Your portal to heritage wealth is now active.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'DMSans',
                                fontSize: 15,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 32),
                            
                            // User ID Box
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9F9F9),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFE5E7EB)),
                              ),
                              child: Column(
                                children: [
                                  _infoRow('ACCOUNT HOLDER', '@$username'),
                                  const Divider(height: 24),
                                  _infoRow('VAULT PIN', profile?['pin_type_label'] ?? '6-Digit'),
                                  const Divider(height: 24),
                                  _infoRow('MEMBER SINCE', _getMemberSince(profile?['member_since'])),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),

                  // CTA
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Container(
                      width: double.infinity,
                      height: 56,
                      margin: const EdgeInsets.only(bottom: 32),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF5C842), Color(0xFFC8860A)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(color: const Color(0xFFD4A017).withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4))
                        ]
                      ),
                      child: ElevatedButton(
                        onPressed: () => context.go('/home'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text(
                          'Go to My Gold Dashboard →',
                          style: TextStyle(
                            fontFamily: 'DMSans',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      )
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'DMMono', fontSize: 10, color: Color(0xFF9CA3AF), letterSpacing: 1.0)),
        Text(value, style: const TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E0A3C))),
      ],
    );
  }

  String _getMemberSince(dynamic dateStr) {
    try {
      if (dateStr == null) return 'Mar 2026';
      final date = DateTime.parse(dateStr.toString());
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return 'Mar 2026';
    }
  }
}
