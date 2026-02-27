import 'package:equatable/equatable.dart';
import 'package:ramazan_remainder/core/services/prayer_times_service.dart';

abstract class PrayerTimesState extends Equatable {
  const PrayerTimesState();
  @override
  List<Object?> get props => [];
}

class PrayerTimesInitial extends PrayerTimesState {}

class PrayerTimesLoading extends PrayerTimesState {}

class PrayerTimesLoaded extends PrayerTimesState {
  final PrayerTimesModel prayerTimes;
  const PrayerTimesLoaded(this.prayerTimes);
  @override
  List<Object?> get props => [prayerTimes];
}

class PrayerTimesError extends PrayerTimesState {
  final String message;
  const PrayerTimesError(this.message);
  @override
  List<Object?> get props => [message];
}

// Tasbeeh State
abstract class TasbeehState extends Equatable {
  const TasbeehState();
  @override
  List<Object?> get props => [];
}

class TasbeehInitial extends TasbeehState {}

class TasbeehUpdated extends TasbeehState {
  final int count;
  final int targetCount;
  final int sessionCount;
  final String currentDhikr;
  final String currentArabic;
  const TasbeehUpdated({
    required this.count,
    required this.targetCount,
    required this.sessionCount,
    required this.currentDhikr,
    required this.currentArabic,
  });
  @override
  List<Object?> get props => [count, targetCount, sessionCount, currentDhikr];
}

// Qibla State
abstract class QiblaState extends Equatable {
  const QiblaState();
  @override
  List<Object?> get props => [];
}

class QiblaInitial extends QiblaState {}

class QiblaLoading extends QiblaState {}

class QiblaLoaded extends QiblaState {
  final double qiblaDirection;
  final double deviceHeading;
  const QiblaLoaded(
      {required this.qiblaDirection, required this.deviceHeading});
  @override
  List<Object?> get props => [qiblaDirection, deviceHeading];
}

class QiblaError extends QiblaState {
  final String message;
  const QiblaError(this.message);
  @override
  List<Object?> get props => [message];
}

// App Theme State
class AppThemeState extends Equatable {
  final bool isDarkMode;
  const AppThemeState({required this.isDarkMode});
  @override
  List<Object?> get props => [isDarkMode];
}
