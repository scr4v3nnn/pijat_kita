import 'package:go_router/go_router.dart';

import '../data/auth/auth_store.dart';
import '../models/app_role.dart';
import '../screens/customer/beranda_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/role_select_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/therapist/therapist_shell.dart';

/// Daftar path yang boleh dibuka tanpa masuk.
const Set<String> kPublicPaths = <String>{'/', '/peran', '/masuk', '/daftar'};

AppRole _roleFromUri(Uri uri) =>
    uri.queryParameters['role'] == 'mitra' ? AppRole.mitra : AppRole.pelanggan;

/// Router aplikasi dengan URL ala web (`/masuk`, `/beranda`, `/mitra`) dan
/// route guard: halaman peran terkunci bila belum masuk, dan pengguna yang
/// sudah masuk tidak bisa kembali ke halaman gerbang (splash/peran/masuk/daftar).
GoRouter createAppRouter(AuthStore auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (_, GoRouterState state) {
      final String loc = state.matchedLocation;
      final bool signedIn = auth.isSignedIn;

      if (!signedIn) {
        if (loc == '/beranda') return '/masuk?role=pelanggan';
        if (loc == '/mitra') return '/masuk?role=mitra';
        return null;
      }

      // Sudah masuk: halaman gerbang dilewati.
      if (kPublicPaths.contains(loc)) return homePathForRole(auth.role);

      // Peran tidak cocok dengan halamannya.
      if (loc == '/beranda' && auth.role != AppRole.pelanggan) return '/mitra';
      if (loc == '/mitra' && auth.role != AppRole.mitra) return '/beranda';
      return null;
    },
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/peran', builder: (_, _) => const RoleSelectScreen()),
      GoRoute(
        path: '/masuk',
        builder: (_, GoRouterState s) => LoginScreen(role: _roleFromUri(s.uri)),
      ),
      GoRoute(
        path: '/daftar',
        builder: (_, GoRouterState s) =>
            RegisterScreen(role: _roleFromUri(s.uri)),
      ),
      GoRoute(path: '/beranda', builder: (_, _) => const BerandaScreen()),
      GoRoute(path: '/mitra', builder: (_, _) => const TherapistShell()),
    ],
  );
}
