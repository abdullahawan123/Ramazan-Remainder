// ignore_for_file: unused_field

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../core/theme/app_theme.dart';
import '../../core/services/prayer_times_service.dart';
import '../../core/services/notification_service.dart';
import '../viewmodels/ramadan_cubits.dart';
import '../state/ramadan_states.dart';
import 'prayer_times_view.dart';
import 'qibla_view.dart';
import 'tasbeeh_view.dart';
import 'duas_view.dart';
import 'settings_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _starController;
  late AnimationController _moonController;
  late AnimationController _pulseController;
  Timer? _clockTimer;
  String _currentTime = '';
  String _currentDate = '';
  String _hijriDate = '';

  final List<Widget> _screens = const [
    _HomeTab(),
    PrayerTimesView(),
    QiblaView(),
    TasbeehView(),
    DuasView(),
  ];

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _moonController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _updateTime();
    _clockTimer =
        Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());

    // Load prayer times
    context.read<PrayerTimesCubit>().loadPrayerTimes();

    // Initialize notifications
    NotificationService.instance.initialize().then((_) {
      NotificationService.instance.schedulePrayerNotifications();
    });
  }

  void _updateTime() {
    if (mounted) {
      setState(() {
        _currentTime = DateFormat('hh:mm:ss a').format(DateTime.now());
        _currentDate = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());
        _hijriDate = _getHijriDate();
      });
    }
  }

  String _getHijriDate() {
    // Simple Hijri date approximation
    final now = DateTime.now();
    final hijriMonths = [
      'Muharram',
      'Safar',
      'Rabi al-Awwal',
      'Rabi al-Thani',
      'Jumada al-Awwal',
      'Jumada al-Thani',
      'Rajab',
      "Sha'ban",
      'Ramadan',
      'Shawwal',
      'Dhul Qa\'dah',
      'Dhul Hijjah'
    ];

    // Approximate Hijri calculation
    final julianDay = (now.millisecondsSinceEpoch / 86400000.0) + 2440587.5;
    final l = julianDay.toInt() - 1948440 + 10632;
    final n = ((l - 1) / 10631).toInt();
    final l2 = l - 10631 * n + 354;
    final j = ((10985 - l2) / 5316).toInt() * ((50 * l2) / 17719).toInt() +
        (l2 / 5670).toInt() * ((43 * l2) / 15238).toInt();
    final l3 = l2 -
        ((30 - j) / 15).toInt() * ((17719 * j) / 50).toInt() -
        (j / 16).toInt() * ((15238 * j) / 43).toInt() +
        29;
    final m = (24 * l3 / 709).toInt();
    final d = l3 - (709 * m / 24).toInt();
    final y = 30 * n + j - 30;

    final monthName = m >= 1 && m <= 12 ? hijriMonths[m - 1] : 'Ramadan';
    return '$d $monthName $y AH';
  }

  @override
  void dispose() {
    _starController.dispose();
    _moonController.dispose();
    _pulseController.dispose();
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: _screens[_currentIndex],
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        border: Border(
          top: BorderSide(color: AppColors.gold.withOpacity(0.3), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_rounded, 'Home'),
              _buildNavItem(1, Icons.access_time_rounded, 'Prayer'),
              _buildNavItem(2, Icons.explore_rounded, 'Qibla'),
              _buildNavItem(3, Icons.fiber_manual_record_rounded, 'Tasbeeh'),
              _buildNavItem(4, Icons.menu_book_rounded, 'Duas'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _currentIndex = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.gold.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: Icon(
                icon,
                color: isSelected ? AppColors.gold : AppColors.textDim,
                size: 24,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.gold : AppColors.textDim,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  Timer? _clockTimer;
  String _currentTime = '';
  String _currentDate = '';
  Duration _countdownDuration = Duration.zero;
  Timer? _countdownTimer;
  String _nextPrayerName = '';
  bool _isIftar = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _updateTime();
    _clockTimer =
        Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void _updateTime() {
    if (mounted) {
      setState(() {
        _currentTime = DateFormat('hh:mm:ss a').format(DateTime.now());
        _currentDate = DateFormat('EEEE, MMMM d').format(DateTime.now());
      });
    }
  }

  void _startCountdown(PrayerTimesModel times) {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          final remaining = times.timeUntilNextPrayer;
          _countdownDuration = remaining.isNegative ? Duration.zero : remaining;
          _nextPrayerName = times.nextPrayer;
          _isIftar = times.nextPrayer.contains('Maghrib');
        });
      }
    });

    // Initial update
    setState(() {
      final remaining = times.timeUntilNextPrayer;
      _countdownDuration = remaining.isNegative ? Duration.zero : remaining;
      _nextPrayerName = times.nextPrayer;
      _isIftar = times.nextPrayer.contains('Maghrib');
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _clockTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _formatCountdown(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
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

      return CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverHeader(state),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),
                if (state is PrayerTimesLoaded) ...[
                  _buildSehrIftarCard(state.prayerTimes),
                  const SizedBox(height: 16),
                  _buildPrayerRow(state.prayerTimes),
                  const SizedBox(height: 16),
                ],
                _buildRamadanProgressCard(),
                const SizedBox(height: 16),
                _buildQuickActions(),
                const SizedBox(height: 16),
                _buildDailyVerse(),
                const SizedBox(height: 16),
                _buildRamadanFact(),
              ]),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildSliverHeader(PrayerTimesState state) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.darkBg,
      flexibleSpace: FlexibleSpaceBar(
        background: _buildHeaderBackground(state),
        collapseMode: CollapseMode.parallax,
      ),
      actions: [
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsView()),
          ),
          icon: const Icon(Icons.settings_rounded, color: AppColors.gold),
        ),
      ],
    );
  }

  Widget _buildHeaderBackground(PrayerTimesState state) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0A0E1A),
            Color(0xFF0D1B35),
            Color(0xFF0A0E1A),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Stars
          ..._buildStars(),
          // Crescent Moon
          Positioned(
            top: 60,
            right: 40,
            child: _buildCrescentMoon(),
          ),
          // Content
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Text(
                  'رمضان كريم',
                  style: GoogleFonts.amiri(
                    fontSize: 32,
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.3),
                Text(
                  'Ramadan Mubarak',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    color: AppColors.textLight.withOpacity(0.8),
                    fontStyle: FontStyle.italic,
                  ),
                ).animate().fadeIn(duration: 800.ms, delay: 200.ms),
                const SizedBox(height: 16),
                // Live Clock
                Text(
                  _currentTime,
                  style: GoogleFonts.sourceCodePro(
                    fontSize: 36,
                    color: Colors.white,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  _currentDate,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    color: AppColors.textDim,
                  ),
                ),
                const SizedBox(height: 12),
                // Countdown
                if (state is PrayerTimesLoaded &&
                    _countdownDuration != Duration.zero)
                  _buildCountdownWidget(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStars() {
    final random = math.Random(42);
    return List.generate(25, (i) {
      final x = random.nextDouble() * 400;
      final y = random.nextDouble() * 300;
      final size = random.nextDouble() * 2 + 1;
      return Positioned(
        left: x,
        top: y,
        child: AnimatedBuilder(
          animation: _animController,
          builder: (context, _) {
            final opacity =
                (0.3 + 0.7 * math.sin(_animController.value * math.pi * 2 + i))
                    .abs();
            return Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(opacity * 0.8),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(opacity * 0.5),
                    blurRadius: 2,
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildCrescentMoon() {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, _) {
        return Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [AppColors.goldLight, AppColors.gold],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Transform.translate(
            offset: const Offset(14, -14),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF0D1B35),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCountdownWidget() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isIftar
              ? AppColors.sunsetGradient.colors.first
              : AppColors.gold.withOpacity(0.3),
          width: 1,
        ),
        gradient: LinearGradient(
          colors: [
            Colors.black.withOpacity(0.5),
            (_isIftar ? AppColors.maghribColor : AppColors.fajrColor)
                .withOpacity(0.2),
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _isIftar ? Icons.wb_sunny_outlined : Icons.nightlight_round,
            color: _isIftar ? AppColors.goldLight : AppColors.fajrColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            _isIftar ? 'Iftar in: ' : '$_nextPrayerName in: ',
            style: GoogleFonts.nunito(
              color: AppColors.textDim,
              fontSize: 12,
            ),
          ),
          Text(
            _formatCountdown(_countdownDuration),
            style: GoogleFonts.sourceCodePro(
              color: _isIftar ? AppColors.goldLight : Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 400.ms);
  }

  Widget _buildSehrIftarCard(PrayerTimesModel times) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2235), Color(0xFF0D1B35)],
        ),
        border: Border.all(color: AppColors.gold.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.schedule_rounded,
                    color: AppColors.gold, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Today\'s Schedule',
                  style: GoogleFonts.nunito(
                    color: AppColors.gold,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  times.location,
                  style: GoogleFonts.nunito(
                    color: AppColors.textDim,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                    child: _buildTimeCard(
                  'Sehr (Fajr)',
                  times.sehrTime,
                  Icons.nights_stay_rounded,
                  AppColors.fajrGradient,
                )),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildTimeCard(
                  'Iftar (Maghrib)',
                  times.iftarTime,
                  Icons.wb_sunny_rounded,
                  AppColors.sunsetGradient,
                )),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2);
  }

  Widget _buildTimeCard(
      String label, String time, IconData icon, LinearGradient gradient) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: gradient,
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.nunito(
              color: Colors.white.withOpacity(0.85),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: GoogleFonts.sourceCodePro(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerRow(PrayerTimesModel times) {
    final prayers = [
      {
        'name': 'Fajr',
        'time': times.formatTime(times.fajr),
        'icon': Icons.nightlight_rounded,
        'color': AppColors.fajrColor
      },
      {
        'name': 'Dhuhr',
        'time': times.formatTime(times.dhuhr),
        'icon': Icons.wb_sunny_outlined,
        'color': AppColors.dhuhrColor
      },
      {
        'name': 'Asr',
        'time': times.formatTime(times.asr),
        'icon': Icons.cloud_outlined,
        'color': AppColors.asrColor
      },
      {
        'name': 'Maghrib',
        'time': times.formatTime(times.maghrib),
        'icon': Icons.wb_twighlight,
        'color': AppColors.maghribColor
      },
      {
        'name': 'Isha',
        'time': times.formatTime(times.isha),
        'icon': Icons.nights_stay,
        'color': AppColors.ishaColor
      },
    ];

    final currentPrayer = times.currentPrayer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Prayer Times',
          style: GoogleFonts.playfairDisplay(
            color: AppColors.textLight,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...prayers.asMap().entries.map((entry) {
          final i = entry.key;
          final prayer = entry.value;
          final isActive = prayer['name'] == currentPrayer;
          final isPassed = _isPrayerPassed(times, prayer['name'] as String);
          return _buildPrayerItem(
            prayer['name'] as String,
            prayer['time'] as String,
            prayer['icon'] as IconData,
            prayer['color'] as Color,
            isActive,
            isPassed,
            i,
          );
        }),
      ],
    );
  }

  bool _isPrayerPassed(PrayerTimesModel times, String prayerName) {
    final now = DateTime.now();
    switch (prayerName) {
      case 'Fajr':
        return now.isAfter(times.fajr);
      case 'Dhuhr':
        return now.isAfter(times.dhuhr);
      case 'Asr':
        return now.isAfter(times.asr);
      case 'Maghrib':
        return now.isAfter(times.maghrib);
      case 'Isha':
        return now.isAfter(times.isha);
      default:
        return false;
    }
  }

  Widget _buildPrayerItem(String name, String time, IconData icon, Color color,
      bool isActive, bool isPassed, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isActive ? color.withOpacity(0.15) : AppColors.darkCard,
        border: Border.all(
          color: isActive ? color : AppColors.darkCardLight,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          name,
          style: GoogleFonts.nunito(
            color: isActive ? color : AppColors.textLight,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        subtitle: isActive
            ? Text(
                'Current Prayer',
                style: GoogleFonts.nunito(color: color, fontSize: 11),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isPassed && !isActive)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 16),
            const SizedBox(width: 4),
            Text(
              time,
              style: GoogleFonts.sourceCodePro(
                color: isActive ? color : AppColors.textDim,
                fontSize: 14,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: (index * 100).ms)
        .slideX(begin: 0.1);
  }

  Widget _buildRamadanProgressCard() {
    // Calculate Ramadan progress (approximate)
    final now = DateTime.now();
    // Ramadan 2025 starts around March 1
    // Approximate: day 1 to day 30
    final ramadanStart = DateTime(2025, 3, 1);
    final dayOfRamadan = now.difference(ramadanStart).inDays + 1;
    final clampedDay = dayOfRamadan.clamp(1, 30);
    final progress = clampedDay / 30.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B4B2E), Color(0xFF0D2E1A)],
        ),
        border: Border.all(color: AppColors.primary.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Ramadan Progress',
                style: GoogleFonts.playfairDisplay(
                  color: AppColors.textLight,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Day $clampedDay',
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.darkCardLight,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${30 - clampedDay} days remaining',
            style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 12),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 200.ms);
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Access',
          style: GoogleFonts.playfairDisplay(
            color: AppColors.textLight,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.85,
          children: [
            _buildQuickAction(
                Icons.explore_rounded, 'Qibla', AppColors.primaryLight, () {
              // Navigate to Qibla tab
            }),
            _buildQuickAction(Icons.fiber_manual_record_rounded, 'Tasbeeh',
                AppColors.ishaColor, () {}),
            _buildQuickAction(
                Icons.menu_book_rounded, 'Duas', AppColors.dhuhrColor, () {}),
            _buildQuickAction(Icons.calendar_month_rounded, 'Calendar',
                AppColors.asrColor, () {}),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAction(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.nunito(
                color: AppColors.textLight,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyVerse() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppColors.darkCard,
        border: Border.all(color: AppColors.ishaColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.format_quote_rounded,
                  color: AppColors.ishaColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Verse of the Day',
                style: GoogleFonts.nunito(
                  color: AppColors.ishaColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              'شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ هُدًى لِّلنَّاسِ',
              style: GoogleFonts.amiri(
                fontSize: 20,
                color: AppColors.textLight,
                height: 1.8,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '"The month of Ramadan is the one in which the Quran was revealed as guidance for mankind..."',
            style: GoogleFonts.nunito(
              color: AppColors.textDim,
              fontSize: 13,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Quran 2:185',
            style: GoogleFonts.nunito(
              color: AppColors.gold,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 400.ms);
  }

  Widget _buildRamadanFact() {
    final facts = [
      'The word "Ramadan" comes from the Arabic root word for intense heat and dryness.',
      'Laylat al-Qadr is better than a thousand months of worship.',
      'The Quran was first revealed to Prophet Muhammad (SAW) during Ramadan.',
      'Breaking fast with dates is a blessed Sunnah of the Prophet (SAW).',
      'The gates of Heaven are open during Ramadan, and the devils are chained.',
    ];

    final dayIndex = DateTime.now().day % facts.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1040), Color(0xFF0D0A25)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.ishaColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('✨', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                'Did You Know?',
                style: GoogleFonts.nunito(
                  color: AppColors.gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            facts[dayIndex],
            style: GoogleFonts.nunito(
              color: AppColors.textLight,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 600.ms);
  }
}
