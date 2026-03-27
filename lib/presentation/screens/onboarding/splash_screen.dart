import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

// â”€â”€â”€ Colours â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const Color _kDeepCenter = Color(0xFF3D1A7A);
const Color _kDeepEdge   = Color(0xFF1E0A3C);
const Color _kGoldBright = Color(0xFFF5C842);
const Color _kGoldDark   = Color(0xFFC8860A);
const Color _kParticle   = Color(0xFFFFD700);

// â”€â”€â”€ Entry point â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Background fade
  late final AnimationController _bgCtrl;
  late final Animation<double>   _bgFade;

  // Logo: SLG (slide + fade)
  late final AnimationController _slgCtrl;
  late final Animation<double>   _slgFade;
  late final Animation<Offset>   _slgSlide;

  // Logo: GOLDS (slide + fade, 150 ms after SLG)
  late final AnimationController _goldsCtrl;
  late final Animation<double>   _goldsFade;
  late final Animation<Offset>   _goldsSlide;

  // Shimmer sweep (repeating)
  late final AnimationController _shimmerCtrl;
  late final Animation<double>   _shimmerAnim;

  // Tagline fade
  late final AnimationController _tagCtrl;
  late final Animation<double>   _tagFade;

  // Button spring-in
  late final AnimationController _btnCtrl;
  late final Animation<double>   _btnFade;
  late final Animation<Offset>   _btnSlide;

  // Sign-in link fade
  late final AnimationController _linkCtrl;
  late final Animation<double>   _linkFade;

  // Ripple ring (looping)
  late final AnimationController _rippleCtrl;
  late final Animation<double>   _rippleScale;
  late final Animation<double>   _rippleFade;

  // Button press scale
  late final AnimationController _pressCtrl;
  late final Animation<double>   _pressScale;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

    // â”€â”€ Background 0â€“400 ms â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _bgFade = CurvedAnimation(parent: _bgCtrl, curve: Curves.easeIn);

    // â”€â”€ SLG 500â€“700 ms â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    _slgCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _slgFade  = CurvedAnimation(parent: _slgCtrl, curve: Curves.easeOut);
    _slgSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slgCtrl, curve: Curves.easeOutCubic));

    // â”€â”€ GOLDS 650â€“850 ms â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    _goldsCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _goldsFade  = CurvedAnimation(parent: _goldsCtrl, curve: Curves.easeOut);
    _goldsSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _goldsCtrl, curve: Curves.easeOutCubic));

    // â”€â”€ Gold shimmer repeats every 4 s â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    _shimmerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          Future.delayed(const Duration(seconds: 4), () {
            if (mounted) _shimmerCtrl.forward(from: 0);
          });
        }
      });
    _shimmerAnim = Tween<double>(begin: -1.5, end: 1.5)
        .animate(CurvedAnimation(parent: _shimmerCtrl, curve: Curves.linear));

    // â”€â”€ Tagline 900â€“1100 ms â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    _tagCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _tagFade  = CurvedAnimation(parent: _tagCtrl, curve: Curves.easeIn);

    // â”€â”€ Button 1000â€“1200 ms (spring) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    _btnCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _btnFade  = CurvedAnimation(parent: _btnCtrl, curve: Curves.easeOut);
    _btnSlide = Tween<Offset>(begin: const Offset(0, 1.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _btnCtrl, curve: Curves.elasticOut));

    // â”€â”€ Sign-in link fade at 1200 ms â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    _linkCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _linkFade  = CurvedAnimation(parent: _linkCtrl, curve: Curves.easeIn);

    // â”€â”€ Ripple ring (looping) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    _rippleCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 6))
      ..repeat();
    _rippleScale = Tween<double>(begin: 0.8, end: 2.5)
        .animate(CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut));
    _rippleFade = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.05), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.05, end: 0.0), weight: 70),
    ]).animate(_rippleCtrl);

    // â”€â”€ Button press â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    _pressCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _pressScale = Tween<double>(begin: 1.0, end: 0.96)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut));

    _runSequence();
  }

  Future<void> _runSequence() async {
    _bgCtrl.forward();                                        // 0 ms

    await Future.delayed(const Duration(milliseconds: 500));
    _slgCtrl.forward();                                       // 500 ms

    await Future.delayed(const Duration(milliseconds: 150));
    _goldsCtrl.forward();                                     // 650 ms

    await Future.delayed(const Duration(milliseconds: 250));
    _shimmerCtrl.forward();                                   // 900 ms â†’ shimmer
    _tagCtrl.forward();                                       // 900 ms â†’ tagline

    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) _btnCtrl.forward();                          // 1000 ms â†’ button

    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted) _linkCtrl.forward();                         // 1200 ms â†’ link
  }

  @override
  void dispose() {
    for (final c in [_bgCtrl, _slgCtrl, _goldsCtrl, _shimmerCtrl,
                     _tagCtrl, _btnCtrl, _linkCtrl, _rippleCtrl, _pressCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  // â”€â”€ Build â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kDeepEdge,
      body: FadeTransition(
        opacity: _bgFade,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // â”€â”€ 1. Radial gradient background â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            const _RadialBg(),

            // â”€â”€ 2. Ambient glow blobs â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Positioned(
              top: -80, right: -80,
              child: Container(
                width: 320, height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0x0AFFFFFF),
                ),
              ),
            ),
            Positioned(
              bottom: -120, left: -120,
              child: Container(
                width: 500, height: 500,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _kGoldBright.withValues(alpha: 0.04),
                ),
              ),
            ),

            // â”€â”€ 3. Ripple ring â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Center(
              child: AnimatedBuilder(
                animation: _rippleCtrl,
                builder: (context, child) => Opacity(
                  opacity: _rippleFade.value,
                  child: Transform.scale(
                    scale: _rippleScale.value,
                    child: Container(
                      width: 280, height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _kParticle, width: 1),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // â”€â”€ 4. Particles â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            const _ParticleField(),

            // â”€â”€ 5. Centre content â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Column(
              children: [
                const Spacer(),
                // SLG
                SlideTransition(
                  position: _slgSlide,
                  child: FadeTransition(
                    opacity: _slgFade,
                    child: AnimatedBuilder(
                      animation: _shimmerAnim,
                      builder: (context, child) => _ShimmerText(
                        text: 'SLG',
                        sweep: _shimmerAnim.value,
                        fontSize: 72,
                        letterSpacing: 4,
                      ),
                    ),
                  ),
                ),
                // GOLDS
                SlideTransition(
                  position: _goldsSlide,
                  child: FadeTransition(
                    opacity: _goldsFade,
                    child: AnimatedBuilder(
                      animation: _shimmerAnim,
                      builder: (context, child) => _ShimmerText(
                        text: 'GOLDS',
                        sweep: _shimmerAnim.value,
                        fontSize: 44,
                        letterSpacing: 8,
                        baseOpacity: 0.85,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                // Tagline
                FadeTransition(
                  opacity: _tagFade,
                  child: const Text(
                    'YOUR GOLD. YOUR FUTURE.',
                    style: TextStyle(
                      color: Color(0xA6FFFFFF),
                      fontSize: 13,
                      letterSpacing: 3,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),

            // â”€â”€ 6. Bottom action area â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Positioned(
              left: 24, right: 24, bottom: 56,
              child: SlideTransition(
                position: _btnSlide,
                child: FadeTransition(
                  opacity: _btnFade,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Dot indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 32, height: 4,
                            decoration: BoxDecoration(
                              color: _kGoldBright,
                              borderRadius: BorderRadius.circular(2),
                              boxShadow: [
                                BoxShadow(color: _kGoldBright.withValues(alpha: 0.6), blurRadius: 6),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 8, height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0x33FFFFFF),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 8, height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0x33FFFFFF),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // GET STARTED button
                      AnimatedBuilder(
                        animation: _pressScale,
                        builder: (_, child) => Transform.scale(
                          scale: _pressScale.value,
                          child: child,
                        ),
                        child: GestureDetector(
                          onTapDown: (_) => _pressCtrl.forward(),
                          onTapUp: (_) {
                            _pressCtrl.reverse();
                            context.go('/onboarding/customer-type');
                          },
                          onTapCancel: () => _pressCtrl.reverse(),
                          child: Container(
                            width: double.infinity,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [_kGoldDark, _kGoldBright, _kGoldDark],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: _kGoldBright.withValues(alpha: 0.35),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'GET STARTED',
                                  style: TextStyle(
                                    color: Color(0xFF1A1A2E),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward_rounded,
                                    color: Color(0xFF1A1A2E), size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Sign-in link
                      FadeTransition(
                        opacity: _linkFade,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Already a member? ',
                              style: TextStyle(
                                color: Color(0x80FFFFFF),
                                fontSize: 13,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context.go('/auth/login'),
                              child: const Text(
                                'Sign In',
                                style: TextStyle(
                                  color: Color(0xBFFFFFFF),
                                  fontSize: 13,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Color(0x66FFFFFF),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€â”€ Radial gradient background â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _RadialBg extends StatelessWidget {
  const _RadialBg();
  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: [_kDeepCenter, _kDeepEdge],
          stops: [0.0, 1.0],
        ),
      ),
    );
  }
}

// â”€â”€â”€ Gold shimmer text â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ShimmerText extends StatelessWidget {
  final String text;
  final double sweep;
  final double fontSize;
  final double letterSpacing;
  final double baseOpacity;

  const _ShimmerText({
    required this.text,
    required this.sweep,
    required this.fontSize,
    this.letterSpacing = 2,
    this.baseOpacity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) {
        final center = (sweep + 1.5) / 3.0; // normalise â€“1.5â€¦1.5 â†’ 0â€¦1
        return LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: const [
            _kGoldDark,
            _kGoldBright,
            Color(0xFFFFE599),
            _kGoldBright,
            _kGoldDark,
          ],
          stops: [
            (center - 0.4).clamp(0.0, 1.0),
            (center - 0.1).clamp(0.0, 1.0),
            center.clamp(0.0, 1.0),
            (center + 0.1).clamp(0.0, 1.0),
            (center + 0.4).clamp(0.0, 1.0),
          ],
        ).createShader(bounds);
      },
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Cormorant Garamond',
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: letterSpacing,
          color: Color.fromRGBO(255, 255, 255, baseOpacity),
          height: 1.0,
        ),
      ),
    );
  }
}

// â”€â”€â”€ Particle data model â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _Particle {
  final double x;
  final double startY;
  final double size;
  final double opacity;
  final double duration;
  final double delay;

  const _Particle({
    required this.x,
    required this.startY,
    required this.size,
    required this.opacity,
    required this.duration,
    required this.delay,
  });
}

// â”€â”€â”€ Particle field â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ParticleField extends StatefulWidget {
  const _ParticleField();
  @override
  State<_ParticleField> createState() => _ParticleFieldState();
}

class _ParticleFieldState extends State<_ParticleField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = Random(42);
    _particles = List.generate(30, (i) => _Particle(
      x:        rng.nextDouble(),
      startY:   0.5 + rng.nextDouble() * 0.5,
      size:     1.5 + rng.nextDouble() * 2.5,
      opacity:  0.15 + rng.nextDouble() * 0.15,
      duration: 10 + rng.nextDouble() * 10,
      delay:    rng.nextDouble() * 8,
    ));

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(hours: 1),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final elapsed = _ctrl.lastElapsedDuration?.inMilliseconds ?? 0;
          final t = elapsed / 1000.0;
          return CustomPaint(
            painter: _ParticlePainter(_particles, t),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;

  _ParticlePainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (final p in particles) {
      final elapsed = (t - p.delay).clamp(0.0, double.infinity);
      final phase   = (elapsed % p.duration) / p.duration;

      final y = (p.startY - phase) % 1.0;
      final x = p.x + sin(phase * pi * 2) * 0.015;

      double opacity;
      if (phase < 0.2) {
        opacity = p.opacity * (phase / 0.2);
      } else if (phase < 0.7) {
        opacity = p.opacity;
      } else {
        opacity = p.opacity * (1 - (phase - 0.7) / 0.3);
      }

      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        p.size / 2,
        paint..color = _kParticle.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}
