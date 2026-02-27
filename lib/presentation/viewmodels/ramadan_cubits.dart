import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/prayer_times_service.dart';
import '../state/ramadan_states.dart';

class PrayerTimesCubit extends Cubit<PrayerTimesState> {
  PrayerTimesCubit() : super(PrayerTimesInitial());

  Timer? _refreshTimer;

  Future<void> loadPrayerTimes({bool useLocation = true}) async {
    emit(PrayerTimesLoading());

    try {
      if (useLocation) {
        final position = await PrayerTimesService.instance.getCurrentLocation();
        if (position != null) {
          final cityName = await PrayerTimesService.instance
              .getCityName(position.latitude, position.longitude);
          await PrayerTimesService.instance.saveLocation(
            position.latitude,
            position.longitude,
            cityName,
          );
        }
      }

      final prayerTimes = await PrayerTimesService.instance.getPrayerTimes();
      if (prayerTimes != null) {
        emit(PrayerTimesLoaded(prayerTimes));
        _startRefreshTimer();
      } else {
        emit(const PrayerTimesError('Could not calculate prayer times'));
      }
    } catch (e) {
      emit(PrayerTimesError(e.toString()));
    }
  }

  void _startRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _refreshCurrentState();
    });
  }

  void _refreshCurrentState() {
    final currentState = state;
    if (currentState is PrayerTimesLoaded) {
      emit(PrayerTimesLoaded(currentState.prayerTimes));
    }
  }

  @override
  Future<void> close() {
    _refreshTimer?.cancel();
    return super.close();
  }
}

class TasbeehCubit extends Cubit<TasbeehState> {
  TasbeehCubit() : super(TasbeehInitial()) {
    _loadSavedState();
  }

  int _count = 0;
  int _sessionCount = 0;
  int _selectedIndex = 0;
  int _targetCount = 33;
  String _currentDhikr = 'SubhanAllah';
  String _currentArabic = 'سُبْحَانَ اللَّهِ';

  final List<Map<String, dynamic>> _tasbeehOptions = [
    {'name': 'SubhanAllah', 'arabic': 'سُبْحَانَ اللَّهِ', 'count': 33},
    {'name': 'Alhamdulillah', 'arabic': 'الْحَمْدُ لِلَّهِ', 'count': 33},
    {'name': 'Allahu Akbar', 'arabic': 'اللَّهُ أَكْبَرُ', 'count': 34},
    {
      'name': 'La ilaha illallah',
      'arabic': 'لَا إِلَهَ إِلَّا اللَّهُ',
      'count': 100
    },
    {'name': 'Astaghfirullah', 'arabic': 'أَسْتَغْفِرُ اللَّهَ', 'count': 100},
  ];

  void tap() {
    _count++;
    _sessionCount++;

    final prefsKey = 'tasbeeh_total_$_selectedIndex';
    SharedPreferences.getInstance().then((prefs) {
      final total = (prefs.getInt(prefsKey) ?? 0) + 1;
      prefs.setInt(prefsKey, total);
    });

    _emitState();
  }

  void reset() {
    _count = 0;
    _emitState();
  }

  void resetSession() {
    _count = 0;
    _sessionCount = 0;
    _emitState();
  }

  void selectDhikr(int index) {
    if (index >= 0 && index < _tasbeehOptions.length) {
      _selectedIndex = index;
      _count = 0;
      _currentDhikr = _tasbeehOptions[index]['name'];
      _currentArabic = _tasbeehOptions[index]['arabic'];
      _targetCount = _tasbeehOptions[index]['count'];
      _emitState();
    }
  }

  void _loadSavedState() {
    _emitState();
  }

  void _emitState() {
    emit(TasbeehUpdated(
      count: _count,
      targetCount: _targetCount,
      sessionCount: _sessionCount,
      currentDhikr: _currentDhikr,
      currentArabic: _currentArabic,
    ));
  }

  List<Map<String, dynamic>> get tasbeehOptions => _tasbeehOptions;
  int get selectedIndex => _selectedIndex;
}

class AppThemeCubit extends Cubit<AppThemeState> {
  AppThemeCubit() : super(const AppThemeState(isDarkMode: true)) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('is_dark_mode') ?? true;
    emit(AppThemeState(isDarkMode: isDark));
  }

  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final newValue = !state.isDarkMode;
    await prefs.setBool('is_dark_mode', newValue);
    emit(AppThemeState(isDarkMode: newValue));
  }
}
