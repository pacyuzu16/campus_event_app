import 'package:go_router/go_router.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/events/events_list_screen.dart';
import '../screens/event_detail/event_detail_screen.dart';
import '../screens/my_events/my_events_screen.dart';
import '../screens/student/profile_screen.dart';
import '../screens/organizer/organizer_dashboard_screen.dart';
import '../screens/organizer/create_edit_event_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_events_screen.dart';
import '../screens/admin/admin_users_screen.dart';
import 'student_shell.dart';
import 'organizer_shell.dart';
import 'admin_shell.dart';

class AppRouter {
  static GoRouter createRouter(AuthProvider auth) {
    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: auth,
      redirect: (context, state) {
        final isAuth = auth.isAuthenticated;
        final loc = state.matchedLocation;

        // Public routes — no redirect needed
        final publicRoutes = ['/splash', '/login', '/register'];
        if (publicRoutes.contains(loc)) {
          // If already logged in and trying to visit login/register, redirect home
          if (isAuth && loc != '/splash') {
            return _homeForRole(auth.role);
          }
          return null;
        }

        // Protected routes — must be logged in
        if (!isAuth) return '/login';

        // Role-based access guards
        if (loc.startsWith('/student') && auth.role != UserRole.student) {
          return _homeForRole(auth.role);
        }
        if (loc.startsWith('/organizer') && auth.role != UserRole.organizer) {
          return _homeForRole(auth.role);
        }
        if (loc.startsWith('/admin') && auth.role != UserRole.admin) {
          return _homeForRole(auth.role);
        }

        return null;
      },
      routes: [
        // ── Public ───────────────────────────────────────────────
        GoRoute(
          path: '/splash',
          builder: (_, __) => const SplashScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (_, __) => const RegisterScreen(),
        ),

        // ── Student shell ─────────────────────────────────────────
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => StudentShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/student/home',
                builder: (_, __) => const HomeScreen(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/student/events',
                builder: (_, __) => const EventsListScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => EventDetailScreen(
                      eventId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/student/my-events',
                builder: (_, __) => const MyEventsScreen(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/student/profile',
                builder: (_, __) => const ProfileScreen(),
              ),
            ]),
          ],
        ),

        // ── Organizer shell ───────────────────────────────────────
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => OrganizerShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/organizer/dashboard',
                builder: (_, __) => const OrganizerDashboardScreen(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/organizer/create',
                builder: (_, __) => const CreateEditEventScreen(),
                routes: [
                  GoRoute(
                    path: 'edit/:id',
                    builder: (context, state) => CreateEditEventScreen(
                      eventId: state.pathParameters['id'],
                    ),
                  ),
                ],
              ),
            ]),
          ],
        ),

        // ── Admin shell ───────────────────────────────────────────
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => AdminShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/admin/dashboard',
                builder: (_, __) => const AdminDashboardScreen(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/admin/events',
                builder: (_, __) => const AdminEventsScreen(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/admin/users',
                builder: (_, __) => const AdminUsersScreen(),
              ),
            ]),
          ],
        ),
      ],
    );
  }

  static String _homeForRole(UserRole? role) {
    switch (role) {
      case UserRole.student:   return '/student/home';
      case UserRole.organizer: return '/organizer/dashboard';
      case UserRole.admin:     return '/admin/dashboard';
      default:                 return '/login';
    }
  }
}
