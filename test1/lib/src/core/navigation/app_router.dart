import 'package:go_router/go_router.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../presentation/features/auth/pages/login_page.dart';
import '../../presentation/features/dashboard/pages/dashboard_page.dart';
import '../../presentation/features/data_entry/pages/orders_page.dart';
import '../../presentation/features/data_entry/pages/stock_page.dart';
import '../../presentation/features/reports/pages/reports_page.dart';
import '../../presentation/common/bottom_nav_scaffold.dart';
import '../di/dependency_injection.dart';

class AppRouter {
  final AuthRepository authRepository = getIt<AuthRepository>();

  late final GoRouter router = GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) async {
      // Authentication disabled for development
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const BottomNavScaffold(
          currentIndex: 0,
          child: DashboardPage(),
        ),
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const BottomNavScaffold(
          currentIndex: 1,
          child: OrdersPage(),
        ),
        redirect: (context, state) => _checkRole(UserRole.staff),
      ),
      GoRoute(
        path: '/stock',
        builder: (context, state) => const BottomNavScaffold(
          currentIndex: 2,
          child: StockPage(),
        ),
        redirect: (context, state) => _checkRole(UserRole.staff),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const BottomNavScaffold(
          currentIndex: 3,
          child: ReportsPage(),
        ),
        redirect: (context, state) => _checkRole(UserRole.owner),
      ),
    ],
  );

  Future<String?> _checkRole(UserRole requiredRole) async {
    final user = await authRepository.getCurrentUser();
    
    if (user == null) {
      return '/login';
    }

    // Owner has access to everything
    if (user.role == UserRole.owner) {
      return null;
    }

    // Staff has limited access
    if (user.role == UserRole.staff) {
      // Staff cannot access reports
      if (requiredRole == UserRole.owner) {
        return '/dashboard';
      }
    }

    return null;
  }
}
