import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/lukeo_gradient_button.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motionController;
  late final Animation<double> _mainScale;
  late final Animation<double> _mainFloat;

  late final PageController _pageController;
  Timer? _slideTimer;

  int _currentSlide = 0;

  final List<String> mealSlides = const [
    AppAssets.mealSlide1,
    AppAssets.mealSlide2,
    AppAssets.mealSlide3,
    AppAssets.mealSlide4,
    AppAssets.mealSlide5,
  ];

  @override
  void initState() {
    super.initState();

    _pageController = PageController(viewportFraction: 0.86);

    _motionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _mainScale = Tween<double>(
      begin: 0.97,
      end: 1.03,
    ).animate(
      CurvedAnimation(
        parent: _motionController,
        curve: Curves.easeInOut,
      ),
    );

    _mainFloat = Tween<double>(
      begin: -6,
      end: 6,
    ).animate(
      CurvedAnimation(
        parent: _motionController,
        curve: Curves.easeInOut,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoSlide();
    });
  }

  void _startAutoSlide() {
    _slideTimer?.cancel();

    _slideTimer = Timer.periodic(
      const Duration(milliseconds: 1800),
          (_) {
        if (!mounted || !_pageController.hasClients) return;

        final nextPage = (_currentSlide + 1) % mealSlides.length;

        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
        );
      },
    );
  }

  @override
  void dispose() {
    _slideTimer?.cancel();
    _pageController.dispose();
    _motionController.dispose();
    super.dispose();
  }

  void _goToRegister() {
    context.go(AppRoutes.studentData);
  }

  void _goToLogin() {
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 16),
          child: Column(
            children: [
              const _LukeoBrandHeader(),

              const SizedBox(height: 18),

              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Tu ',
                      style: TextStyle(color: Color(0xFF111827)),
                    ),
                    TextSpan(
                      text: 'almuerzo',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    TextSpan(
                      text: ' asegurado,\n',
                      style: TextStyle(color: Color(0xFF111827)),
                    ),
                    TextSpan(
                      text: 'sin complicaciones',
                      style: TextStyle(color: Color(0xFF111827)),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  height: 1.08,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.5,
                ),
              ),

              const SizedBox(height: 10),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text:
                        'Consulta el menú, prepara tu reserva\ny recibe alertas ',
                      ),
                      TextSpan(
                        text: 'al instante.',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 245,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.primary.withValues(alpha: .16),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),

                          PageView.builder(
                            controller: _pageController,
                            itemCount: mealSlides.length,
                            physics: const BouncingScrollPhysics(),
                            onPageChanged: (index) {
                              if (!mounted) return;
                              setState(() => _currentSlide = index);
                            },
                            itemBuilder: (context, index) {
                              return AnimatedBuilder(
                                animation: _motionController,
                                builder: (context, _) {
                                  final selected = index == _currentSlide;

                                  return AnimatedScale(
                                    scale: selected ? 1.0 : 0.82,
                                    duration: const Duration(milliseconds: 420),
                                    curve: Curves.easeOutCubic,
                                    child: AnimatedOpacity(
                                      opacity: selected ? 1.0 : 0.34,
                                      duration:
                                      const Duration(milliseconds: 420),
                                      child: Transform.translate(
                                        offset: Offset(
                                          0,
                                          selected ? _mainFloat.value : 18,
                                        ),
                                        child: Transform.scale(
                                          scale:
                                          selected ? _mainScale.value : 1,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                              BorderRadius.circular(30),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: AppColors.primary
                                                      .withValues(alpha: .13),
                                                  blurRadius: 26,
                                                  offset: const Offset(0, 14),
                                                ),
                                              ],
                                            ),
                                            padding: const EdgeInsets.all(6),
                                            child: Image.asset(
                                              mealSlides[index],
                                              fit: BoxFit.contain,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                return Image.asset(
                                                  AppAssets.welcomeFood,
                                                  fit: BoxFit.contain,
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),

                          Positioned(
                            top: 8,
                            right: 30,
                            child: AnimatedBuilder(
                              animation: _motionController,
                              builder: (context, _) {
                                return Transform.rotate(
                                  angle: math.sin(
                                    _motionController.value * math.pi,
                                  ) *
                                      .25,
                                  child: const _MiniSpark(
                                    color: Color(0xFFFFB020),
                                  ),
                                );
                              },
                            ),
                          ),

                          Positioned(
                            bottom: 12,
                            left: 26,
                            child: AnimatedBuilder(
                              animation: _motionController,
                              builder: (context, _) {
                                return Transform.rotate(
                                  angle: math.sin(
                                    _motionController.value * math.pi,
                                  ) *
                                      -.25,
                                  child: const _MiniSpark(
                                    color: AppColors.primary,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        mealSlides.length,
                            (index) {
                          final active = index == _currentSlide;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 20 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primary
                                  : AppColors.primary.withValues(alpha: .22),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    const _BenefitsCard(),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              LukeoGradientButton(
                text: 'Empezar',
                icon: Icons.arrow_forward_rounded,
                onPressed: _goToRegister,
              ),

              const SizedBox(height: 12),

              GestureDetector(
                onTap: _goToLogin,
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    text: '¿Ya tienes cuenta? ',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                    children: [
                      TextSpan(
                        text: 'Inicia sesión',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _LukeoBrandHeader extends StatelessWidget {
  const _LukeoBrandHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 122,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7B1F18).withValues(alpha: .24),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Image.asset(
          AppAssets.unfvEmblemBrown,
          width: double.infinity,
          height: 122,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              padding: const EdgeInsets.fromLTRB(16, 13, 18, 13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF7B1F18),
                    Color(0xFF9E2A20),
                    Color(0xFF6E1915),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Image.asset(
                    AppAssets.unfvLogo,
                    width: 62,
                    height: 96,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 15),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'UNFV',
                          style: TextStyle(
                            fontSize: 21,
                            height: 1,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                            letterSpacing: .5,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'LUKEO',
                          style: TextStyle(
                            fontSize: 42,
                            height: .92,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: .8,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'Tu comedor. Tu tiempo. Tu lugar.',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFFE7D6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BenefitsCard extends StatelessWidget {
  const _BenefitsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .95),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFFFE7D6),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: .10),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Row(
        children: [
          Expanded(
            child: _BenefitItem(
              icon: Icons.menu_book_rounded,
              label: 'Consulta\nel menú',
            ),
          ),
          _BenefitDivider(),
          Expanded(
            child: _BenefitItem(
              icon: Icons.calendar_month_rounded,
              label: 'Prepara tu\nreserva',
            ),
          ),
          _BenefitDivider(),
          Expanded(
            child: _BenefitItem(
              icon: Icons.notifications_active_rounded,
              label: 'Recibe alertas\nal instante',
            ),
          ),
          _BenefitDivider(),
          Expanded(
            child: _BenefitItem(
              icon: Icons.favorite_border_rounded,
              label: 'Tu comida,\nsiempre a tiempo',
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BenefitItem({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: .22),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 18,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: const TextStyle(
            fontSize: 9.5,
            height: 1.08,
            fontWeight: FontWeight.w800,
            color: Color(0xFF374151),
          ),
        ),
      ],
    );
  }
}

class _BenefitDivider extends StatelessWidget {
  const _BenefitDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 45,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: const Color(0xFFFFE0C7),
    );
  }
}

class _MiniSpark extends StatelessWidget {
  final Color color;

  const _MiniSpark({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 28,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}