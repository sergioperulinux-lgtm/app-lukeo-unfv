import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_providers.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/lukeo_gradient_button.dart';

class SuccessScreen extends ConsumerStatefulWidget {
  const SuccessScreen({super.key});

  @override
  ConsumerState<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends ConsumerState<SuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _checkScale;
  late final Animation<double> _checkOpacity;
  late final Animation<double> _confettiScale;
  late final Animation<double> _confettiOpacity;
  late final Animation<double> _contentSlide;
  late final Animation<double> _contentOpacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _checkScale = Tween<double>(
      begin: 0.25,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.0,
          0.55,
          curve: Curves.elasticOut,
        ),
      ),
    );

    _checkOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.0,
          0.35,
          curve: Curves.easeOut,
        ),
      ),
    );

    _confettiScale = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.25,
          0.85,
          curve: Curves.elasticOut,
        ),
      ),
    );

    _confettiOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.25,
          0.65,
          curve: Curves.easeOut,
        ),
      ),
    );

    _contentSlide = Tween<double>(
      begin: 18.0,
      end: 0.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.45,
          1.0,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _contentOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.45,
          1.0,
          curve: Curves.easeOut,
        ),
      ),
    );

    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Column(
                children: [
                  const Spacer(),

                  SizedBox(
                    height: 230,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(
                          opacity: _confettiOpacity.value,
                          child: Transform.scale(
                            scale: _confettiScale.value,
                            child: const _ConfettiLayer(),
                          ),
                        ),

                        Opacity(
                          opacity: _checkOpacity.value,
                          child: Transform.scale(
                            scale: _checkScale.value,
                            child: Image.asset(
                              AppAssets.successCheck,
                              height: 190,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  Opacity(
                    opacity: _contentOpacity.value,
                    child: Transform.translate(
                      offset: Offset(0, _contentSlide.value),
                      child: const Text(
                        '¡Listo!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Opacity(
                    opacity: _contentOpacity.value,
                    child: Transform.translate(
                      offset: Offset(0, _contentSlide.value),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'Ya puedes empezar a usar Lukeo y preparar tu reserva.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.subtitle,
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),

                  Opacity(
                    opacity: _contentOpacity.value,
                    child: Transform.translate(
                      offset: Offset(0, _contentSlide.value),
                      child: LukeoGradientButton(
                        text: 'Entrar a la app',
                        icon: Icons.home_rounded,
                        onPressed: () {
                          ref
                              .read(onboardingControllerProvider.notifier)
                              .markReady();

                          context.go(AppRoutes.home);
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ConfettiLayer extends StatelessWidget {
  const _ConfettiLayer();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 220,
      child: Stack(
        children: const [
          _ConfettiPiece(
            left: 24,
            top: 30,
            color: Color(0xFFFFB020),
            angle: -0.5,
          ),
          _ConfettiPiece(
            left: 54,
            top: 8,
            color: Color(0xFF2EAD5F),
            angle: 0.7,
          ),
          _ConfettiPiece(
            right: 34,
            top: 24,
            color: Color(0xFFFF6A00),
            angle: 0.4,
          ),
          _ConfettiPiece(
            right: 12,
            top: 74,
            color: Color(0xFF3B82F6),
            angle: -0.7,
          ),
          _ConfettiPiece(
            left: 18,
            bottom: 48,
            color: Color(0xFF3B82F6),
            angle: 0.8,
          ),
          _ConfettiPiece(
            left: 66,
            bottom: 16,
            color: Color(0xFFFF6A00),
            angle: -0.4,
          ),
          _ConfettiPiece(
            right: 62,
            bottom: 20,
            color: Color(0xFF2EAD5F),
            angle: 0.5,
          ),
          _ConfettiPiece(
            right: 18,
            bottom: 62,
            color: Color(0xFFFFB020),
            angle: -0.8,
          ),
        ],
      ),
    );
  }
}

class _ConfettiPiece extends StatelessWidget {
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;
  final Color color;
  final double angle;

  const _ConfettiPiece({
    this.left,
    this.right,
    this.top,
    this.bottom,
    required this.color,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 10,
          height: 22,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}