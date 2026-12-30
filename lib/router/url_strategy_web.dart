import 'package:flutter_web_plugins/url_strategy.dart' as web;

/// Flutter Web: pakai URL bersih tanpa `#` (`/masuk`, `/beranda`, `/mitra`).
void configureWebUrlStrategy() {
  web.usePathUrlStrategy();
}
