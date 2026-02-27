import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/prayer_times_service.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  int _calculationMethod = 2;
  String _cityName = 'Loading...';
  double? _latitude;
  double? _longitude;
  bool _isDetectingLocation = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
      _calculationMethod = prefs.getInt('calculation_method') ?? 2;
      _cityName = prefs.getString('city_name') ?? 'Not set';
      _latitude = prefs.getDouble('latitude');
      _longitude = prefs.getDouble('longitude');
    });
  }

  Future<void> _detectLocation() async {
    setState(() => _isDetectingLocation = true);
    try {
      final position = await PrayerTimesService.instance.getCurrentLocation();
      if (position != null) {
        await PrayerTimesService.instance.saveLocation(
          position.latitude,
          position.longitude,
          '${position.latitude.toStringAsFixed(4)}°N, ${position.longitude.toStringAsFixed(4)}°E',
        );
        await _loadSettings();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Location updated!', style: GoogleFonts.nunito()),
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Failed to get location', style: GoogleFonts.nunito()),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      setState(() => _isDetectingLocation = false);
    }
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) await prefs.setBool(key, value);
    if (value is int) await prefs.setInt(key, value);
    if (value is String) await prefs.setString(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        title: Text(
          'Settings',
          style: GoogleFonts.playfairDisplay(
            color: AppColors.gold,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.gold),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          _buildSectionHeader('📍 Location'),
          _buildLocationCard(),
          const SizedBox(height: 20),
          _buildSectionHeader('🕌 Prayer Calculation'),
          _buildCalculationMethodCard(),
          const SizedBox(height: 20),
          _buildSectionHeader('🔔 Notifications'),
          _buildNotificationsCard(),
          const SizedBox(height: 20),
          _buildSectionHeader('ℹ️ About'),
          _buildAboutCard(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: GoogleFonts.nunito(
          color: AppColors.gold,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.darkCard,
        border: Border.all(color: AppColors.darkCardLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_rounded,
                  color: AppColors.gold, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _cityName,
                  style: GoogleFonts.nunito(
                    color: AppColors.textLight,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (_latitude != null && _longitude != null) ...[
            const SizedBox(height: 6),
            Text(
              'Lat: ${_latitude!.toStringAsFixed(4)}, Lng: ${_longitude!.toStringAsFixed(4)}',
              style: GoogleFonts.sourceCodePro(
                color: AppColors.textDim,
                fontSize: 11,
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isDetectingLocation ? null : _detectLocation,
              icon: _isDetectingLocation
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.my_location_rounded),
              label: Text(
                _isDetectingLocation ? 'Detecting...' : 'Auto-Detect Location',
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1);
  }

  Widget _buildCalculationMethodCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.darkCard,
        border: Border.all(color: AppColors.darkCardLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Calculation Method',
            style: GoogleFonts.nunito(
              color: AppColors.textDim,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          ...AppConstants.calculationMethods.asMap().entries.map((entry) {
            final index = entry.key;
            final method = entry.value;
            final isSelected = _calculationMethod == index;

            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _calculationMethod = index);
                _saveSetting('calculation_method', index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isSelected
                      ? AppColors.primary.withOpacity(0.2)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.darkCardLight,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: isSelected ? AppColors.primary : AppColors.textDim,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        method,
                        style: GoogleFonts.nunito(
                          color: isSelected
                              ? AppColors.textLight
                              : AppColors.textDim,
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: 0.1);
  }

  Widget _buildNotificationsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.darkCard,
        border: Border.all(color: AppColors.darkCardLight),
      ),
      child: Column(
        children: [
          _buildToggleRow(
            'Prayer Notifications',
            'Get alerts before each prayer time',
            Icons.notifications_rounded,
            _notificationsEnabled,
            (val) async {
              setState(() => _notificationsEnabled = val);
              await _saveSetting('notifications_enabled', val);
              if (val) {
                await NotificationService.instance
                    .schedulePrayerNotifications();
              } else {
                await NotificationService.instance.cancelAllNotifications();
              }
            },
          ),
          const Divider(color: AppColors.darkCardLight, height: 24),
          _buildToggleRow(
            'Sound Alerts',
            'Play sound with notifications',
            Icons.volume_up_rounded,
            _soundEnabled,
            (val) {
              setState(() => _soundEnabled = val);
              _saveSetting('sound_enabled', val);
            },
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideY(begin: 0.1);
  }

  Widget _buildToggleRow(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: AppColors.primary.withOpacity(0.2),
          ),
          child: Icon(icon, color: AppColors.primaryLight, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.nunito(
                  color: AppColors.textLight,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.nunito(
                  color: AppColors.textDim,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.primaryLight,
          activeTrackColor: AppColors.primary.withOpacity(0.4),
          inactiveThumbColor: AppColors.textDim,
          inactiveTrackColor: AppColors.darkCardLight,
        ),
      ],
    );
  }

  Widget _buildAboutCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [AppColors.darkCard, Color(0xFF1A2235)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.gold.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          const Text('☪️', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'Ramadan Companion',
            style: GoogleFonts.playfairDisplay(
              color: AppColors.gold,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Version 1.0.0',
            style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Text(
            'A complete Ramadan companion app with prayer times,\nQibla direction, Tasbeeh counter, and daily duas.',
            style: GoogleFonts.nunito(
              color: AppColors.textDim,
              fontSize: 13,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'رَمَضَانُ شَهْرٌ مُبَارَكٌ',
            style: GoogleFonts.amiri(
              color: AppColors.gold.withOpacity(0.7),
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '"Ramadan is a blessed month"',
            style: GoogleFonts.nunito(
              color: AppColors.textDim,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 300.ms);
  }
}
