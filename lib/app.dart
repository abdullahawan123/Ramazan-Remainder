import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ramazan_remainder/presentation/state/ramadan_states.dart';

import 'core/theme/app_theme.dart';
import 'presentation/viewmodels/ramadan_cubits.dart';
import 'presentation/views/home_view.dart';

class RamadanApp extends StatelessWidget {
  const RamadanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PrayerTimesCubit>(create: (_) => PrayerTimesCubit()),
        BlocProvider<TasbeehCubit>(create: (_) => TasbeehCubit()),
        BlocProvider<AppThemeCubit>(create: (_) => AppThemeCubit()),
      ],
      child: BlocBuilder<AppThemeCubit, AppThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: 'Ramadan Companion',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const HomeView(),
            builder: (context, child) {
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.light,
                  systemNavigationBarColor: AppColors.darkCard,
                  systemNavigationBarIconBrightness: Brightness.light,
                ),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}
