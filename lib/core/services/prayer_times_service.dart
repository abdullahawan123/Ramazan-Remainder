import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrayerTimesModel {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime date;
  final String location;

  PrayerTimesModel({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
    required this.location,
  });

  // Get current and next prayer
  String get currentPrayer {
    final now = DateTime.now();
    if (now.isBefore(fajr)) return 'Isha';
    if (now.isBefore(sunrise)) return 'Fajr';
    if (now.isBefore(dhuhr)) return 'Sunrise';
    if (now.isBefore(asr)) return 'Dhuhr';
    if (now.isBefore(maghrib)) return 'Asr';
    if (now.isBefore(isha)) return 'Maghrib';
    return 'Isha';
  }

  String get nextPrayer {
    final now = DateTime.now();
    if (now.isBefore(fajr)) return 'Fajr';
    if (now.isBefore(sunrise)) return 'Sunrise';
    if (now.isBefore(dhuhr)) return 'Dhuhr';
    if (now.isBefore(asr)) return 'Asr';
    if (now.isBefore(maghrib)) return 'Maghrib';
    if (now.isBefore(isha)) return 'Isha';
    return 'Fajr (Tomorrow)';
  }

  DateTime? get nextPrayerTime {
    final now = DateTime.now();
    if (now.isBefore(fajr)) return fajr;
    if (now.isBefore(sunrise)) return sunrise;
    if (now.isBefore(dhuhr)) return dhuhr;
    if (now.isBefore(asr)) return asr;
    if (now.isBefore(maghrib)) return maghrib;
    if (now.isBefore(isha)) return isha;
    return null; // Tomorrow's Fajr
  }

  Duration get timeUntilNextPrayer {
    final nextTime = nextPrayerTime;
    if (nextTime == null) return Duration.zero;
    return nextTime.difference(DateTime.now());
  }

  String formatTime(DateTime time) {
    return DateFormat('hh:mm a').format(time);
  }

  String get sehrTime => formatTime(fajr);
  String get iftarTime => formatTime(maghrib);
}

class PrayerTimesService {
  static PrayerTimesService? _instance;
  static PrayerTimesService get instance =>
      _instance ??= PrayerTimesService._();
  PrayerTimesService._();

  Position? _lastPosition;
  PrayerTimesModel? _cachedTimes;

  Future<Position?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }
      if (permission == LocationPermission.deniedForever) return null;

      _lastPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      return _lastPosition;
    } catch (e) {
      return null;
    }
  }

  Future<PrayerTimesModel?> getPrayerTimes({DateTime? date}) async {
    final now = date ?? DateTime.now();

    // First use cached if same day
    if (_cachedTimes != null &&
        _cachedTimes!.date.day == now.day &&
        _cachedTimes!.date.month == now.month &&
        _cachedTimes!.date.year == now.year &&
        date == null) {
      return _cachedTimes;
    }

    try {
      // Get saved location or use defaults (Makkah)
      final prefs = await SharedPreferences.getInstance();
      final savedLat = prefs.getDouble('latitude');
      final savedLng = prefs.getDouble('longitude');
      final savedLocation = prefs.getString('city_name') ?? 'Current Location';
      final methodIndex = prefs.getInt('calculation_method') ?? 2;

      double lat = savedLat ?? 21.4225;
      double lng = savedLng ?? 39.8262;

      final myCoordinates = Coordinates(lat, lng);

      // Select calculation method
      final params = _getCalculationParameters(methodIndex);

      final dateComponents = DateComponents.from(now);
      final prayerTimes = PrayerTimes(myCoordinates, dateComponents, params);

      _cachedTimes = PrayerTimesModel(
        fajr: prayerTimes.fajr.toLocal(),
        sunrise: prayerTimes.sunrise.toLocal(),
        dhuhr: prayerTimes.dhuhr.toLocal(),
        asr: prayerTimes.asr.toLocal(),
        maghrib: prayerTimes.maghrib.toLocal(),
        isha: prayerTimes.isha.toLocal(),
        date: now,
        location: savedLocation,
      );

      return _cachedTimes;
    } catch (e) {
      return null;
    }
  }

  CalculationParameters _getCalculationParameters(int methodIndex) {
    switch (methodIndex) {
      case 0:
        return CalculationMethod.muslim_world_league.getParameters();
      case 1:
        return CalculationMethod.egyptian.getParameters();
      case 2:
        return CalculationMethod.karachi.getParameters();
      case 3:
        return CalculationMethod.north_america.getParameters();
      case 4:
        return CalculationMethod.umm_al_qura.getParameters();
      case 5:
        return CalculationMethod.dubai.getParameters();
      case 6:
        return CalculationMethod.kuwait.getParameters();
      case 7:
        return CalculationMethod.qatar.getParameters();
      case 8:
        return CalculationMethod.turkey.getParameters();
      default:
        return CalculationMethod.karachi.getParameters();
    }
  }

  Future<double> getQiblaDirection() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble('latitude') ?? 21.4225;
      final lng = prefs.getDouble('longitude') ?? 39.8262;

      final myCoordinates = Coordinates(lat, lng);
      final qibla = Qibla(myCoordinates);
      return qibla.direction;
    } catch (e) {
      return 0.0;
    }
  }

  Future<void> saveLocation(double lat, double lng, String cityName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('latitude', lat);
    await prefs.setDouble('longitude', lng);
    await prefs.setString('city_name', cityName);
    _cachedTimes = null; // Clear cache
  }

  Future<String> getCityName(double lat, double lng) async {
    // Return coordinate string as fallback
    return '${lat.toStringAsFixed(2)}°N, ${lng.toStringAsFixed(2)}°E';
  }
}
