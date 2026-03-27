import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomerTypeScreen extends StatefulWidget {
  const CustomerTypeScreen({super.key});

  @override
  State<CustomerTypeScreen> createState() => _CustomerTypeScreenState();
}

class _CustomerTypeScreenState extends State<CustomerTypeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _entranceCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
       CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic),
    );

    // 200ms delay after screen mount per specs
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _entranceCtrl.forward();
    });
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E0A3C),
      body: Stack(
        children: [
          // Ambient Background Decoration
          Center(
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF5C842).withValues(alpha: 0.03),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF5C842).withValues(alpha: 0.03),
                    blurRadius: 120,
                    spreadRadius: 60,
                  ),
                ]
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Top Navigation
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                      onPressed: () => context.pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      // active:scale-95 is handled automatically by IconButton down state briefly, or we can use custom
                    ),
                  ),
                ),
                
                const Spacer(),

                // Branding & Intro Header
                const Text(
                  'WELCOME TO',
                  style: TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 14,
                    color: Colors.white60,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFF5C842), Color(0xFFC8860A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(bounds),
                  child: const Text(
                    'SLG Golds',
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontSize: 42,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'How would you like to continue?',
                  style: TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 15,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 48),

                // Selection Cards Cluster
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SlideTransition(
                    position: _slideAnim,
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Column(
                        children: [
                          _ChoiceCard(
                            title: 'NEW CUSTOMER',
                            subtitle: 'Start your gold savings journey today',
                            icon: Icons.auto_awesome,
                            onTap: () => context.push('/register/step-1'),
                          ),
                          const SizedBox(height: 20),
                          _ChoiceCard(
                            title: 'EXISTING CUSTOMER',
                            subtitle: 'Sign in to your account',
                            icon: Icons.lock,
                            onTap: () => context.push('/login'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const Spacer(flex: 2),

                // Footer Identity
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 32, height: 1, color: Colors.white10),
                      const SizedBox(width: 8),
                      const Text(
                        'SLG GOLDS â€” TRUSTED GOLD SAVINGS',
                        style: TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 11,
                          color: Colors.white30,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(width: 32, height: 1, color: Colors.white10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_ChoiceCard> createState() => _ChoiceCardState();
}

class _ChoiceCardState extends State<_ChoiceCard> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _sweepCtrl;
  late Animation<double> _sweepAnim;

  @override
  void initState() {
    super.initState();
    _sweepCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _sweepAnim = Tween<double>(begin: -1.0, end: 2.0).animate(_sweepCtrl);
  }

  @override
  void dispose() {
    _sweepCtrl.dispose();
    super.dispose();
  }

  void _onHover(bool isHovered) {
    if (isHovered) {
      _sweepCtrl.reset();
      _sweepCtrl.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _onHover(true),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFFF5C842).withValues(alpha: _isPressed ? 0.6 : 0.35),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF5C842).withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 0,
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                            ),
                            child: Icon(widget.icon, color: const Color(0xFFF5C842), size: 24),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 40,
                            height: 40,
                            transform: Matrix4.translationValues(_isPressed ? 4.0 : 0.0, 0, 0),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFFF5C842), Color(0xFFC8860A)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                )
                              ]
                            ),
                            child: const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                          )
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontFamily: 'DMSans',
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.subtitle,
                        style: const TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 14,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _sweepAnim,
                      builder: (context, child) {
                        return FractionalTranslation(
                          translation: Offset(_sweepAnim.value, 0),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withValues(alpha: 0.05),
                                  Colors.transparent,
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
