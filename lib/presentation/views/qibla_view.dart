import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:geolocator/geolocator.dart';
import 'package:adhan/adhan.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';

class QiblaView extends StatefulWidget {
  const QiblaView({super.key});

  @override
  State<QiblaView> createState() => _QiblaViewState();
}

class _QiblaViewState extends State<QiblaView>
    with SingleTickerProviderStateMixin {
  double? _qiblaDirection;
  double _deviceHeading = 0;
  bool _isLoading = true;
  bool _hasLocation = false;
  String _locationText = 'Getting location...';
  double _latitude = 0;
  double _longitude = 0;
  bool _isAligned = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _initLocation();
  }

  Future<void> _initLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isLoading = false;
          _locationText = 'Location services disabled';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isLoading = false;
            _locationText = 'Location permission denied';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _isLoading = false;
          _locationText = 'Location permission permanently denied';
        });
        return;
      }

      // Check saved location first
      final prefs = await SharedPreferences.getInstance();
      final savedLat = prefs.getDouble('latitude');
      final savedLng = prefs.getDouble('longitude');

      if (savedLat != null && savedLng != null) {
        _latitude = savedLat;
        _longitude = savedLng;
        _calculateQibla();
      } else {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
        );
        _latitude = position.latitude;
        _longitude = position.longitude;
        await prefs.setDouble('latitude', _latitude);
        await prefs.setDouble('longitude', _longitude);
        _calculateQibla();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _locationText = 'Error getting location';
      });
    }
  }

  void _calculateQibla() {
    final coordinates = Coordinates(_latitude, _longitude);
    final qibla = Qibla(coordinates);
    setState(() {
      _qiblaDirection = qibla.direction;
      _isLoading = false;
      _hasLocation = true;
      _locationText =
          '${_latitude.toStringAsFixed(4)}°N, ${_longitude.toStringAsFixed(4)}°E';
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: StreamBuilder<CompassEvent>(
        stream: FlutterCompass.events,
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.heading != null) {
            _deviceHeading = snapshot.data!.heading!;

            if (_qiblaDirection != null) {
              final diff = ((_qiblaDirection! - _deviceHeading) % 360).abs();
              final newAligned = diff < 5 || diff > 355;
              if (newAligned != _isAligned) {
                setState(() => _isAligned = newAligned);
                if (newAligned) HapticFeedback.heavyImpact();
              }
            }
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: AppColors.darkBg,
                title: Text(
                  'Qibla Direction',
                  style: GoogleFonts.playfairDisplay(
                    color: AppColors.gold,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
              ),
              SliverFillRemaining(
                child: _buildBody(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          // Location info
          _buildLocationCard(),
          const SizedBox(height: 32),
          // Compass
          Expanded(child: _buildCompass()),
          const SizedBox(height: 24),
          // Direction info
          if (_hasLocation) _buildDirectionInfo(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: _isAligned
            ? AppColors.primary.withOpacity(0.3)
            : AppColors.darkCard,
        border: Border.all(
          color: _isAligned ? AppColors.primary : AppColors.darkCardLight,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _isAligned ? Icons.check_circle_rounded : Icons.location_on_rounded,
            color: _isAligned ? AppColors.primaryLight : AppColors.gold,
            size: 18,
          ),
          const SizedBox(width: 10),
          Text(
            _isAligned ? '✅ Facing Qibla!' : _locationText,
            style: GoogleFonts.nunito(
              color: _isAligned ? AppColors.primaryLight : AppColors.textDim,
              fontSize: 13,
              fontWeight: _isAligned ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompass() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppColors.gold),
            const SizedBox(height: 16),
            Text(
              'Calculating Qibla direction...',
              style: GoogleFonts.nunito(color: AppColors.textDim),
            ),
          ],
        ),
      );
    }

    if (!_hasLocation) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off_rounded,
                color: AppColors.textDim, size: 60),
            const SizedBox(height: 16),
            Text(
              _locationText,
              style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _initLocation,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      final size = math.min(constraints.maxWidth, constraints.maxHeight) * 0.85;

      return Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow ring when aligned
              if (_isAligned)
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    return Container(
                      width: size * (1.0 + _pulseController.value * 0.05),
                      height: size * (1.0 + _pulseController.value * 0.05),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withOpacity(
                            0.5 - _pulseController.value * 0.3,
                          ),
                          width: 3,
                        ),
                      ),
                    );
                  },
                ),
              // Compass background
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [
                      AppColors.darkCardLight,
                      AppColors.darkCard,
                      AppColors.darkBg,
                    ],
                  ),
                  border: Border.all(
                    color: _isAligned
                        ? AppColors.primary
                        : AppColors.gold.withOpacity(0.4),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (_isAligned ? AppColors.primary : AppColors.gold)
                          .withOpacity(0.2),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
              ),
              // Compass rose ticks
              CustomPaint(
                size: Size(size, size),
                painter: _CompassTicksPainter(),
              ),
              // Rotating compass (device heading)
              Transform.rotate(
                angle: -_deviceHeading * math.pi / 180,
                child: CustomPaint(
                  size: Size(size * 0.85, size * 0.85),
                  painter: _CompassDirectionsPainter(),
                ),
              ),
              // Qibla needle (fixed, pointing to Qibla)
              if (_qiblaDirection != null)
                Transform.rotate(
                  angle: (_qiblaDirection! - _deviceHeading) * math.pi / 180,
                  child: CustomPaint(
                    size: Size(size * 0.7, size * 0.7),
                    painter: _QiblaNeedlePainter(isAligned: _isAligned),
                  ),
                ),
              // Center Kaaba icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.gold, AppColors.goldDark],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.4),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('🕋', style: TextStyle(fontSize: 24)),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildDirectionInfo() {
    final qiblaAngle = _qiblaDirection ?? 0;
    final diff = ((qiblaAngle - _deviceHeading) % 360 + 360) % 360;

    String directionHint;
    if (diff < 5 || diff > 355) {
      directionHint = '✅ You are facing the Qibla!';
    } else if (diff < 180) {
      directionHint = 'Turn ${diff.toStringAsFixed(0)}° clockwise →';
    } else {
      directionHint =
          'Turn ${(360 - diff).toStringAsFixed(0)}° counter-clockwise ←';
    }

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: _isAligned
                ? AppColors.primary.withOpacity(0.2)
                : AppColors.darkCard,
            border: Border.all(
              color: _isAligned ? AppColors.primary : AppColors.darkCardLight,
            ),
          ),
          child: Column(
            children: [
              Text(
                directionHint,
                style: GoogleFonts.nunito(
                  color:
                      _isAligned ? AppColors.primaryLight : AppColors.textLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoChip('Qibla', '${qiblaAngle.toStringAsFixed(1)}°',
                      AppColors.gold),
                  _buildInfoChip(
                      'Heading',
                      '${_deviceHeading.toStringAsFixed(1)}°',
                      AppColors.fajrColor),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Hold your phone flat for best accuracy.\nPoint the top of the phone towards Qibla.',
          style: GoogleFonts.nunito(
            color: AppColors.textDim,
            fontSize: 12,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ).animate().fadeIn(duration: 600.ms);
  }

  Widget _buildInfoChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(label,
            style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 12)),
        Text(
          value,
          style: GoogleFonts.sourceCodePro(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _CompassTicksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..color = AppColors.textDim.withOpacity(0.3)
      ..strokeWidth = 1;

    for (int i = 0; i < 72; i++) {
      final angle = i * 5 * math.pi / 180;
      final isMajor = i % 9 == 0;
      final innerRadius = radius * (isMajor ? 0.85 : 0.9);

      canvas.drawLine(
        Offset(center.dx + innerRadius * math.sin(angle),
            center.dy - innerRadius * math.cos(angle)),
        Offset(center.dx + radius * 0.95 * math.sin(angle),
            center.dy - radius * 0.95 * math.cos(angle)),
        paint..strokeWidth = isMajor ? 2 : 1,
      );
    }
  }

  @override
  bool shouldRepaint(_CompassTicksPainter oldDelegate) => false;
}

class _CompassDirectionsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final directions = {'N': 0.0, 'E': 90.0, 'S': 180.0, 'W': 270.0};
    final colors = {
      'N': const Color(0xFFEF4444),
      'E': AppColors.textDim,
      'S': AppColors.textDim,
      'W': AppColors.textDim,
    };

    directions.forEach((dir, deg) {
      final angle = deg * math.pi / 180;
      final textRadius = radius * 0.75;
      final x = center.dx + textRadius * math.sin(angle);
      final y = center.dy - textRadius * math.cos(angle);

      final textPainter = TextPainter(
        text: TextSpan(
          text: dir,
          style: TextStyle(
            color: colors[dir],
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    });
  }

  @override
  bool shouldRepaint(_CompassDirectionsPainter oldDelegate) => false;
}

class _QiblaNeedlePainter extends CustomPainter {
  final bool isAligned;
  _QiblaNeedlePainter({required this.isAligned});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final length = size.height / 2;

    // Needle shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(center.dx + 1, center.dy - length * 0.9 + 1),
      shadowPaint,
    );

    // Green needle pointing to Qibla
    final needlePaint = Paint()
      ..color = isAligned ? AppColors.primaryLight : AppColors.primary
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        center, Offset(center.dx, center.dy - length * 0.9), needlePaint);

    // Arrow head
    final arrowPaint = Paint()
      ..color = isAligned ? AppColors.primaryLight : AppColors.primary
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(center.dx, center.dy - length * 0.9)
      ..lineTo(center.dx - 8, center.dy - length * 0.75)
      ..lineTo(center.dx + 8, center.dy - length * 0.75)
      ..close();
    canvas.drawPath(path, arrowPaint);

    // Kaaba label
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'Qibla',
        style: TextStyle(
          color: isAligned ? AppColors.primaryLight : AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - length * 0.65),
    );
  }

  @override
  bool shouldRepaint(_QiblaNeedlePainter oldDelegate) =>
      oldDelegate.isAligned != isAligned;
}
