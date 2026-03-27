import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/slg_text_field.dart';
import '../../../data/services/auth_service.dart';
import '../../providers/registration_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter username and password')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = ref.read(authServiceProvider);
      // Calls signInWithPassword then fetches the profile table row
      final profile = await authService.loginExistingCustomer(username, password);
      
      // Store complete profile globally to be accessed everywhere
      ref.read(currentProfileProvider.notifier).setProfile(profile);
      
      if (mounted) context.go('/pin-entry');
      
    } catch (e) {
      if (mounted) {
        String errMsg = e.toString().replaceAll('Exception:', '').trim();
        if (errMsg.contains('YOUR_SUPABASE_URL') || errMsg.contains('No host specified') || errMsg.contains('Failed host lookup')) {
           errMsg = 'Invalid username or password'; 
        } else if (errMsg.contains('Invalid login credentials')) {
           errMsg = 'Invalid username or password';
        }
        if (errMsg.contains('Please use the admin login portal.')) {
          context.go('/admin/login');
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errMsg, style: const TextStyle(color: Colors.white)), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E0A3C),
      body: Stack(
        children: [
          // Background ambient loop
          Center(
            child: Container(
              width: 500, height: 500,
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                // Top Navigation
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Color(0xFFF5C842)),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                
                const Spacer(),

                // Central Card
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFFF5C842).withValues(alpha: 0.1), blurRadius: 40, offset: const Offset(0, 20))
                    ]
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          'Welcome Back',
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E0A3C),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Center(
                        child: Text(
                          'Sign in to your SLG Golds account',
                          style: TextStyle(fontFamily: 'DMSans', fontSize: 14, color: Color(0xFF6B7280)),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Username
                      const Text('USERNAME', style: TextStyle(fontFamily: 'DMSans', fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4F4634), letterSpacing: 1.0)),
                      const SizedBox(height: 6),
                      SLGTextField(
                        controller: _usernameCtrl,
                        hint: 'Enter your username',
                        prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF9CA3AF), size: 20),
                      ),
                      const SizedBox(height: 24),

                      // Password
                      const Text('PASSWORD', style: TextStyle(fontFamily: 'DMSans', fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4F4634), letterSpacing: 1.0)),
                      const SizedBox(height: 6),
                      SLGTextField(
                        controller: _passwordCtrl,
                        hint: 'â€¢â€¢â€¢â€¢â€¢â€¢â€¢â€¢',
                        obscure: _obscurePass,
                        prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF9CA3AF), size: 20),
                        suffix: GestureDetector(
                          onTap: () => setState(() => _obscurePass = !_obscurePass),
                          child: Icon(
                            _obscurePass ? Icons.visibility_off : Icons.visibility,
                            color: const Color(0xFF9CA3AF),
                            size: 20,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {}, // forgot password flow
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(fontFamily: 'DMSans', fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFC8860A)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // CTA
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _onLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFF5C842), Color(0xFFC8860A)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [BoxShadow(color: Color(0x33D4A017), blurRadius: 10, offset: Offset(0, 4))]
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              child: _isLoading 
                                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text(
                                    'SIGN IN',
                                    style: TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5),
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 2),
                
                // Footer
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account?",
                        style: TextStyle(fontFamily: 'DMSans', fontSize: 14, color: Colors.white60),
                      ),
                      TextButton(
                        onPressed: () => context.push('/register/step-1'),
                        child: const Text('Register Now', style: TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFF5C842))),
                      )
                    ],
                  ),
                )
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          )
        ],
      )
    );
  }
}
