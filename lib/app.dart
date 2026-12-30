import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

/// Aplikasi PijatKita.
class PijatKitaApp extends StatelessWidget {
  const PijatKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PijatKita',
      debugShowCheckedModeBanner: false,
      theme: PkTheme.light(),
      home: const SplashScreen(),
      builder: (BuildContext context, Widget? child) {
        // Hormati ukuran teks sistem (aksesibilitas), tapi batasi agar layout
        // tidak pecah pada skala ekstrem.
        final double scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final double clamped = scale.clamp(0.9, 1.35);
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(clamped)),
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
