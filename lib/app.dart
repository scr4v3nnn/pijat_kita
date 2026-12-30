import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'data/auth/auth_store.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Aplikasi PijatKita — memakai router URL (go_router) + route guard auth.
class PijatKitaApp extends StatefulWidget {
  const PijatKitaApp({super.key, this.auth});

  /// Opsional: pakai AuthStore tertentu (mis. di widget test).
  final AuthStore? auth;

  @override
  State<PijatKitaApp> createState() => _PijatKitaAppState();
}

class _PijatKitaAppState extends State<PijatKitaApp> {
  late final GoRouter _router = createAppRouter(
    widget.auth ?? AuthStore.instance,
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PijatKita',
      debugShowCheckedModeBanner: false,
      theme: PkTheme.light(),
      routerConfig: _router,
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
