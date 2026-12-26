import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/providers/providers.dart';
import '../../presentation/widgets/components.dart';
import '../../presentation/screens/auth/auth_screen.dart';
import '../../presentation/screens/citizen/catalogue_screens.dart';
import '../../presentation/screens/citizen/booking_screen.dart';
import '../../presentation/screens/citizen/appointment_screens.dart';
import '../../presentation/screens/agent/agent_screens.dart';
import '../../presentation/screens/shared/profile_screens.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final initial = ref.read(sessionProvider);
  final onboarded = ref.read(preferencesProvider).getBool('onboarded') ?? false;
  final router = GoRouter(
    initialLocation: initial == null
        ? (onboarded ? '/login' : '/onboarding')
        : (initial.isAgent ? '/agent' : '/home'),
    redirect: (context, state) {
      final user = ref.read(sessionProvider);
      final path = state.uri.path;
      final public = [
        '/login',
        '/register',
        '/reset',
        '/onboarding',
      ].contains(path);
      if (user == null) return public ? null : '/login';
      if (public) return user.isAgent ? '/agent' : '/home';
      if ((path.startsWith('/agent') || path == '/scanner') && !user.isAgent) {
        return '/home';
      }
      if (user.isAgent && (path == '/home' || path.startsWith('/booking'))) {
        return '/agent';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (c, s) => const AuthScreen()),
      GoRoute(
        path: '/register',
        builder: (c, s) => const AuthScreen(mode: 'register'),
      ),
      GoRoute(
        path: '/reset',
        builder: (c, s) => const AuthScreen(mode: 'reset'),
      ),
      ShellRoute(
        builder: (c, s, child) => AppShell(location: s.uri.path, child: child),
        routes: [
          GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
          GoRoute(
            path: '/administrations',
            builder: (c, s) => const AdministrationsScreen(),
          ),
          GoRoute(
            path: '/services',
            builder: (c, s) => ServicesScreen(
              administrationId: s.uri.queryParameters['admin'],
            ),
          ),
          GoRoute(
            path: '/service/:id',
            builder: (c, s) => ServiceDetailScreen(s.pathParameters['id']!),
          ),
          GoRoute(
            path: '/booking/:id',
            builder: (c, s) => BookingScreen(
              s.pathParameters['id']!,
              moveId: s.uri.queryParameters['move'],
            ),
          ),
          GoRoute(
            path: '/appointments',
            builder: (c, s) => const AppointmentsScreen(),
          ),
          GoRoute(
            path: '/appointment/:id',
            builder: (c, s) => AppointmentDetailScreen(
              s.pathParameters['id']!,
              confirmed: s.uri.queryParameters['confirmed'] == 'true',
            ),
          ),
          GoRoute(
            path: '/notifications',
            builder: (c, s) => const InboxScreen(),
          ),
          GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
          GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),
          GoRoute(path: '/agent', builder: (c, s) => const AgentDashboard()),
          GoRoute(
            path: '/agent/services',
            builder: (c, s) => const AgentServicesScreen(),
          ),
          GoRoute(
            path: '/agent/slots',
            builder: (c, s) => const AgentSlotsScreen(),
          ),
          GoRoute(path: '/scanner', builder: (c, s) => const ScannerScreen()),
        ],
      ),
    ],
  );
  ref.listen(sessionProvider, (p, n) {
    router.refresh();
  });
  ref.onDispose(router.dispose);
  return router;
});
