import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/services/prayer_times_service.dart';
import '../viewmodels/ramadan_cubits.dart';
import '../state/ramadan_states.dart';

class PrayerTimesView extends StatefulWidget {
  const PrayerTimesView({super.key});

  @override
  State<PrayerTimesView> createState() => _PrayerTimesViewState();
}

class _PrayerTimesViewState extends State<PrayerTimesView> {
  Timer? _countdownTimer;
  Duration _remainingTime = Duration.zero;
  String _nextPrayer = '';

  @override
  void initState() {
    super.initState();
    context.read<PrayerTimesCubit>().loadPrayerTimes();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown(PrayerTimesModel times) {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          final remaining = times.timeUntilNextPrayer;
          _remainingTime = remaining.isNegative ? Duration.zero : remaining;
          _nextPrayer = times.nextPrayer;
        });
      }
    });

    setState(() {
      final remaining = times.timeUntilNextPrayer;
      _remainingTime = remaining.isNegative ? Duration.zero : remaining;
      _nextPrayer = times.nextPrayer;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      builder: (context, state) {
        if (state is PrayerTimesLoaded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _startCountdown(state.prayerTimes);
          });
        }

        return Scaffold(
          backgroundColor: AppColors.darkBg,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAppBar(state),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (state is PrayerTimesLoading)
                      const _LoadingShimmer()
                    else if (state is PrayerTimesError)
                      _buildError(state.message)
                    else if (state is PrayerTimesLoaded) ...[
                      _buildNextPrayerWidget(state.prayerTimes),
                      const SizedBox(height: 20),
                      _buildAllPrayers(state.prayerTimes),
                      const SizedBox(height: 20),
                      _buildSehrIftarHighlight(state.prayerTimes),
                      const SizedBox(height: 20),
                      _buildWeeklySchedule(state.prayerTimes),
                    ],
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar(PrayerTimesState state) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.darkBg,
      title: Text(
        'Prayer Times',
        style: GoogleFonts.playfairDisplay(
          color: AppColors.gold,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: () => context.read<PrayerTimesCubit>().loadPrayerTimes(),
          icon: const Icon(Icons.refresh_rounded, color: AppColors.gold),
        ),
      ],
    );
  }

  Widget _buildNextPrayerWidget(PrayerTimesModel times) {
    final nextPrayerColor = _getNextPrayerColor(times.nextPrayer);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            nextPrayerColor.withOpacity(0.3),
            nextPrayerColor.withOpacity(0.05),
          ],
        ),
        border: Border.all(color: nextPrayerColor.withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        children: [
          Text(
            'Next Prayer',
            style: GoogleFonts.nunito(
              color: AppColors.textDim,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _nextPrayer.isNotEmpty ? _nextPrayer : times.nextPrayer,
            style: GoogleFonts.playfairDisplay(
              color: nextPrayerColor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // Countdown timer
          _buildDigitalCountdown(nextPrayerColor),
          const SizedBox(height: 16),
          // Circular progress
          _buildCircularProgress(times),
        ],
      ),
    ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.9, 0.9));
  }

  Widget _buildDigitalCountdown(Color color) {
    final hours = _remainingTime.inHours;
    final minutes = _remainingTime.inMinutes.remainder(60);
    final seconds = _remainingTime.inSeconds.remainder(60);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildTimeUnit(hours.toString().padLeft(2, '0'), 'HRS', color),
        _buildColon(color),
        _buildTimeUnit(minutes.toString().padLeft(2, '0'), 'MIN', color),
        _buildColon(color),
        _buildTimeUnit(seconds.toString().padLeft(2, '0'), 'SEC', color),
      ],
    );
  }

  Widget _buildTimeUnit(String value, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(
            value,
            style: GoogleFonts.sourceCodePro(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.nunito(
            color: AppColors.textDim,
            fontSize: 10,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildColon(Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, left: 4, right: 4),
      child: Text(
        ':',
        style: TextStyle(
          color: color,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCircularProgress(PrayerTimesModel times) {
    // Calculate progress within the current prayer period
    final nextPrayerTime = times.nextPrayerTime;
    if (nextPrayerTime == null) return const SizedBox.shrink();

    // Find previous prayer time
    final now = DateTime.now();
    DateTime prevTime = times.fajr;
    if (now.isAfter(times.isha)) {
      prevTime = times.isha;
    } else if (now.isAfter(times.maghrib))
      prevTime = times.maghrib;
    else if (now.isAfter(times.asr))
      prevTime = times.asr;
    else if (now.isAfter(times.dhuhr))
      prevTime = times.dhuhr;
    else if (now.isAfter(times.sunrise))
      prevTime = times.sunrise;
    else if (now.isAfter(times.fajr)) prevTime = times.fajr;

    final totalDuration = nextPrayerTime.difference(prevTime).inSeconds;
    final elapsed = now.difference(prevTime).inSeconds;
    final progress =
        totalDuration > 0 ? (elapsed / totalDuration).clamp(0.0, 1.0) : 0.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.darkCardLight,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getNextPrayerColor(times.nextPrayer),
              ),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '${(progress * 100).toStringAsFixed(0)}%',
          style: GoogleFonts.nunito(
            color: AppColors.textDim,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildAllPrayers(PrayerTimesModel times) {
    final prayers = [
      {
        'name': 'Fajr',
        'time': times.fajr,
        'arabic': 'الفجر',
        'icon': Icons.nightlight_rounded,
        'color': AppColors.fajrColor,
        'desc': 'Dawn Prayer'
      },
      {
        'name': 'Sunrise',
        'time': times.sunrise,
        'arabic': 'الشروق',
        'icon': Icons.wb_twilight_rounded,
        'color': AppColors.sunriseColor,
        'desc': 'Sunrise'
      },
      {
        'name': 'Dhuhr',
        'time': times.dhuhr,
        'arabic': 'الظهر',
        'icon': Icons.wb_sunny_rounded,
        'color': AppColors.dhuhrColor,
        'desc': 'Midday Prayer'
      },
      {
        'name': 'Asr',
        'time': times.asr,
        'arabic': 'العصر',
        'icon': Icons.cloud_outlined,
        'color': AppColors.asrColor,
        'desc': 'Afternoon Prayer'
      },
      {
        'name': 'Maghrib',
        'time': times.maghrib,
        'arabic': 'المغرب',
        'icon': Icons.wb_twighlight,
        'color': AppColors.maghribColor,
        'desc': 'Sunset Prayer • Iftar'
      },
      {
        'name': 'Isha',
        'time': times.isha,
        'arabic': 'العشاء',
        'icon': Icons.nights_stay,
        'color': AppColors.ishaColor,
        'desc': 'Night Prayer'
      },
    ];

    final now = DateTime.now();
    final currentPrayer = times.currentPrayer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'All Prayer Times',
          style: GoogleFonts.playfairDisplay(
            color: AppColors.textLight,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...prayers.asMap().entries.map((entry) {
          final i = entry.key;
          final p = entry.value;
          final prayerTime = p['time'] as DateTime;
          final isActive = p['name'] == currentPrayer;
          final isPassed = now.isAfter(prayerTime);
          final color = p['color'] as Color;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: isActive ? color.withOpacity(0.15) : AppColors.darkCard,
              border: Border.all(
                color: isActive ? color : color.withOpacity(0.2),
                width: isActive ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.4), color.withOpacity(0.1)],
                    ),
                  ),
                  child: Icon(p['icon'] as IconData, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            p['name'] as String,
                            style: GoogleFonts.nunito(
                              color: isActive ? color : AppColors.textLight,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            p['arabic'] as String,
                            style: GoogleFonts.amiri(
                              color: color.withOpacity(0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        p['desc'] as String,
                        style: GoogleFonts.nunito(
                          color: AppColors.textDim,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      DateFormat('hh:mm a').format(prayerTime),
                      style: GoogleFonts.sourceCodePro(
                        color: isActive ? color : AppColors.textLight,
                        fontSize: 16,
                        fontWeight:
                            isActive ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'NOW',
                          style: GoogleFonts.nunito(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else if (isPassed)
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.primary, size: 18),
                  ],
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms, delay: (i * 80).ms)
              .slideX(begin: 0.1);
        }),
      ],
    );
  }

  Widget _buildSehrIftarHighlight(PrayerTimesModel times) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2235), Color(0xFF0D1B35)],
        ),
        border: Border.all(color: AppColors.gold.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🕌', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Text(
                'Ramadan Timings',
                style: GoogleFonts.playfairDisplay(
                  color: AppColors.gold,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildRamadanTimingCard(
                  'Sehr',
                  'Pre-dawn Meal',
                  DateFormat('hh:mm a').format(times.fajr),
                  '🌙',
                  const Color(0xFF1A2B5E),
                  AppColors.fajrColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildRamadanTimingCard(
                  'Iftar',
                  'Breaking Fast',
                  DateFormat('hh:mm a').format(times.maghrib),
                  '🌅',
                  const Color(0xFF3D1A10),
                  AppColors.maghribColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.darkCardLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Text('⏱️', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 10),
                Text(
                  'Fasting Duration: ',
                  style: GoogleFonts.nunito(
                      color: AppColors.textDim, fontSize: 13),
                ),
                Text(
                  _calculateFastingDuration(times),
                  style: GoogleFonts.nunito(
                    color: AppColors.textLight,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 300.ms);
  }

  String _calculateFastingDuration(PrayerTimesModel times) {
    final duration = times.maghrib.difference(times.fajr);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  Widget _buildRamadanTimingCard(String title, String subtitle, String time,
      String emoji, Color bgColor, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: bgColor,
        border: Border.all(color: accentColor.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text(title,
              style: GoogleFonts.playfairDisplay(
                  color: accentColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          Text(subtitle,
              style:
                  GoogleFonts.nunito(color: AppColors.textDim, fontSize: 11)),
          const SizedBox(height: 8),
          Text(
            time,
            style: GoogleFonts.sourceCodePro(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySchedule(PrayerTimesModel times) {
    return FutureBuilder<List<PrayerTimesModel?>>(
      future: _getWeeklyTimes(times),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '7-Day Schedule',
              style: GoogleFonts.playfairDisplay(
                color: AppColors.textLight,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: snapshot.data!.asMap().entries.map((entry) {
                  final dayOffset = entry.key;
                  final dayTimes = entry.value;
                  if (dayTimes == null) return const SizedBox.shrink();

                  final date = DateTime.now().add(Duration(days: dayOffset));
                  final isToday = dayOffset == 0;

                  return Container(
                    width: 110,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: isToday
                          ? AppColors.primary.withOpacity(0.2)
                          : AppColors.darkCard,
                      border: Border.all(
                        color: isToday
                            ? AppColors.primary
                            : AppColors.darkCardLight,
                        width: isToday ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEE').format(date),
                          style: GoogleFonts.nunito(
                            color:
                                isToday ? AppColors.primary : AppColors.textDim,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          DateFormat('d').format(date),
                          style: GoogleFonts.playfairDisplay(
                            color:
                                isToday ? AppColors.gold : AppColors.textLight,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(
                            color: AppColors.darkCardLight, height: 16),
                        _buildCompactTime(
                            '🌙', DateFormat('hh:mm').format(dayTimes.fajr)),
                        const SizedBox(height: 4),
                        _buildCompactTime(
                            '🌅', DateFormat('hh:mm').format(dayTimes.maghrib)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ).animate().fadeIn(duration: 600.ms, delay: 500.ms);
      },
    );
  }

  Widget _buildCompactTime(String emoji, String time) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 10)),
        const SizedBox(width: 4),
        Text(
          time,
          style: GoogleFonts.sourceCodePro(
            color: AppColors.textDim,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Future<List<PrayerTimesModel?>> _getWeeklyTimes(
      PrayerTimesModel today) async {
    final List<PrayerTimesModel?> result = [today];
    for (int i = 1; i < 7; i++) {
      final date = DateTime.now().add(Duration(days: i));
      final times =
          await PrayerTimesService.instance.getPrayerTimes(date: date);
      result.add(times);
    }
    return result;
  }

  Color _getNextPrayerColor(String prayerName) {
    switch (prayerName) {
      case 'Fajr':
        return AppColors.fajrColor;
      case 'Sunrise':
        return AppColors.sunriseColor;
      case 'Dhuhr':
        return AppColors.dhuhrColor;
      case 'Asr':
        return AppColors.asrColor;
      case 'Maghrib':
        return AppColors.maghribColor;
      case 'Isha':
        return AppColors.ishaColor;
      default:
        return AppColors.gold;
    }
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off_rounded,
              color: AppColors.textDim, size: 60),
          const SizedBox(height: 16),
          Text(
            'Enable location access',
            style: GoogleFonts.nunito(
              color: AppColors.textLight,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: GoogleFonts.nunito(color: AppColors.textDim),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.read<PrayerTimesCubit>().loadPrayerTimes(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}

class _LoadingShimmer extends StatelessWidget {
  const _LoadingShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
          6,
          (i) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: AppColors.darkCard,
                ),
              )
                  .animate(onPlay: (controller) => controller.repeat())
                  .shimmer(duration: 1200.ms, color: AppColors.darkCardLight)),
    );
  }
}
