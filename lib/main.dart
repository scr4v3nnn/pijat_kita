import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/auth/auth_store.dart';
import 'router/url_strategy.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureWebUrlStrategy();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  // Muat database akun + pulihkan sesi sebelum UI tampil supaya route guard
  // langsung tahu pengguna sudah masuk atau belum.
  await AuthStore.instance.init();
  runApp(const PijatKitaApp());
}
