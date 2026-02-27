import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';
import '../viewmodels/ramadan_cubits.dart';
import '../state/ramadan_states.dart';

class TasbeehView extends StatefulWidget {
  const TasbeehView({super.key});

  @override
  State<TasbeehView> createState() => _TasbeehViewState();
}

class _TasbeehViewState extends State<TasbeehView>
    with TickerProviderStateMixin {
  late AnimationController _tapController;
  late AnimationController _rotationController;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _tapController.dispose();
    _rotationController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasbeehCubit, TasbeehState>(
      builder: (context, state) {
        final cubit = context.read<TasbeehCubit>();
        if (state is! TasbeehUpdated) return const SizedBox.shrink();

        final count = state.count;
        final target = state.targetCount;
        final progress = (count / target).clamp(0.0, 1.0);
        final isComplete = count >= target;

        return Scaffold(
          backgroundColor: AppColors.darkBg,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: AppColors.darkBg,
                title: Text(
                  'Digital Tasbeeh',
                  style: GoogleFonts.playfairDisplay(
                    color: AppColors.gold,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
                actions: [
                  IconButton(
                    onPressed: () => cubit.resetSession(),
                    icon: const Icon(Icons.refresh_rounded,
                        color: AppColors.gold),
                    tooltip: 'Reset All',
                  ),
                ],
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      // Dhikr selector
                      _buildDhikrSelector(cubit, state),
                      const SizedBox(height: 24),
                      // Arabic text
                      _buildArabicText(state),
                      const SizedBox(height: 32),
                      // Main counter display
                      _buildCounterDisplay(count, target, progress, isComplete),
                      const Spacer(),
                      // Session info
                      _buildSessionInfo(state),
                      const SizedBox(height: 24),
                      // Tap button
                      _buildTapButton(cubit, state, isComplete),
                      const SizedBox(height: 16),
                      // Reset button
                      _buildResetButton(cubit),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDhikrSelector(TasbeehCubit cubit, TasbeehUpdated state) {
    final options = cubit.tasbeehOptions;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final isSelected = cubit.selectedIndex == i;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              cubit.selectDhikr(i);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: isSelected ? AppColors.primary : AppColors.darkCard,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryLight
                      : AppColors.darkCardLight,
                  width: 1.5,
                ),
              ),
              child: Text(
                options[i]['name'] as String,
                style: GoogleFonts.nunito(
                  color: isSelected ? Colors.white : AppColors.textDim,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildArabicText(TasbeehUpdated state) {
    return Column(
      children: [
        Text(
          state.currentArabic,
          style: GoogleFonts.amiri(
            fontSize: 36,
            color: AppColors.gold,
            fontWeight: FontWeight.bold,
            height: 1.8,
          ),
          textDirection: TextDirection.rtl,
        )
            .animate(key: ValueKey(state.currentDhikr))
            .fadeIn(duration: 400.ms)
            .scale(),
        Text(
          state.currentDhikr,
          style: GoogleFonts.nunito(
            color: AppColors.textDim,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildCounterDisplay(
      int count, int target, double progress, bool isComplete) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Rotating beads ring
        AnimatedBuilder(
          animation: _rotationController,
          builder: (context, _) {
            return CustomPaint(
              size: const Size(220, 220),
              painter: _TasbeehBeadsPainter(
                progress: progress,
                angle: _rotationController.value * 2 * math.pi,
                isComplete: isComplete,
              ),
            );
          },
        ),
        // Glow effect when complete
        if (isComplete)
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, _) {
              return Container(
                width: 160 + _glowController.value * 20,
                height: 160 + _glowController.value * 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.goldLight
                        .withOpacity(0.3 + _glowController.value * 0.3),
                    width: 2,
                  ),
                ),
              );
            },
          ),
        // Center circle
        Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: isComplete
                  ? [AppColors.goldDark.withOpacity(0.4), AppColors.darkCard]
                  : [AppColors.darkCardLight, AppColors.darkCard],
            ),
            boxShadow: [
              BoxShadow(
                color: (isComplete ? AppColors.gold : AppColors.primary)
                    .withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Text(
                  count.toString(),
                  key: ValueKey(count),
                  style: GoogleFonts.playfairDisplay(
                    color: isComplete ? AppColors.gold : Colors.white,
                    fontSize: 52,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'of $target',
                style: GoogleFonts.nunito(
                  color: AppColors.textDim,
                  fontSize: 14,
                ),
              ),
              if (isComplete) ...[
                const SizedBox(height: 4),
                Text(
                  '✨ Complete!',
                  style: GoogleFonts.nunito(
                    color: AppColors.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSessionInfo(TasbeehUpdated state) {
    final cycles = (state.count / state.targetCount).floor();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildInfoCard('Rounds', cycles.toString(), Icons.repeat_rounded,
            AppColors.primary),
        _buildInfoCard('Total Session', state.sessionCount.toString(),
            Icons.bar_chart_rounded, AppColors.gold),
        _buildInfoCard('Target', state.targetCount.toString(),
            Icons.flag_rounded, AppColors.ishaColor),
      ],
    );
  }

  Widget _buildInfoCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.nunito(
              color: AppColors.textLight,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildTapButton(
      TasbeehCubit cubit, TasbeehUpdated state, bool isComplete) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.mediumImpact();
        _tapController.forward();
        cubit.tap();

        // Auto reset when target reached
        if (state.count + 1 >= state.targetCount) {
          Future.delayed(const Duration(milliseconds: 500), () {
            cubit.reset();
          });
        }
      },
      onTapUp: (_) => _tapController.reverse(),
      onTapCancel: () => _tapController.reverse(),
      child: AnimatedBuilder(
        animation: _tapController,
        builder: (context, child) {
          final scale = 1.0 - _tapController.value * 0.05;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryLight, AppColors.primaryDark],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary
                        .withOpacity(0.4 + _tapController.value * 0.2),
                    blurRadius: 25 - _tapController.value * 10,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('☪️', style: TextStyle(fontSize: 36)),
                  const SizedBox(height: 8),
                  Text(
                    'TAP',
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResetButton(TasbeehCubit cubit) {
    return TextButton.icon(
      onPressed: () {
        HapticFeedback.lightImpact();
        cubit.reset();
      },
      icon: const Icon(Icons.refresh_rounded, size: 18),
      label: const Text('Reset Count'),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textDim,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    );
  }
}

class _TasbeehBeadsPainter extends CustomPainter {
  final double progress;
  final double angle;
  final bool isComplete;

  _TasbeehBeadsPainter({
    required this.progress,
    required this.angle,
    required this.isComplete,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const beadCount = 33;
    final filledBeads = (progress * beadCount).round();

    for (int i = 0; i < beadCount; i++) {
      final beadAngle = (i / beadCount) * 2 * math.pi + angle;
      final x = center.dx + radius * math.cos(beadAngle);
      final y = center.dy + radius * math.sin(beadAngle);

      final isFilled = i < filledBeads;
      final paint = Paint()
        ..color = isFilled
            ? (isComplete ? AppColors.gold : AppColors.primary)
            : AppColors.darkCardLight
        ..style = PaintingStyle.fill;

      if (isFilled) {
        paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      }

      canvas.drawCircle(Offset(x, y), isFilled ? 7 : 5, paint);

      if (isFilled) {
        final highlightPaint = Paint()
          ..color = Colors.white.withOpacity(0.4)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(x - 2, y - 2), 2, highlightPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_TasbeehBeadsPainter old) =>
      old.progress != progress ||
      old.angle != angle ||
      old.isComplete != isComplete;
}
