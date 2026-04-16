// lib/core/router/vendor_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/vendor_auth_provider.dart';
import '../../features/auth/screens/vendor_login_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/listings/screens/listings_screen.dart';
import '../../features/orders/screens/vendor_orders_screen.dart';
import '../../features/profile/screens/vendor_profile_screen.dart';
import '../theme/app_theme.dart';

final vendorRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(vendorAuthProvider);
  return GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      final loggedIn = auth.isAuthenticated;
      final onAuth   = state.matchedLocation == '/login';
      if (!loggedIn && !onAuth) return '/login';
      if (loggedIn  &&  onAuth) return '/dashboard';
      return null;
    },
    routes: [
      ShellRoute(
        builder: (context, state, child) => _VendorShell(child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
          GoRoute(path: '/listings',  builder: (_, __) => const ListingsScreen()),
          GoRoute(path: '/orders',    builder: (_, __) => const VendorOrdersScreen()),
          GoRoute(path: '/profile',   builder: (_, __) => const VendorProfileScreen()),
        ],
      ),
      GoRoute(path: '/login', builder: (_, __) => const VendorLoginScreen()),
    ],
  );
});

class _VendorShell extends ConsumerWidget {
  final Widget child;
  const _VendorShell({required this.child});
  static const _routes = ['/dashboard', '/listings', '/orders', '/profile'];
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final idx = _routes.indexOf(location).clamp(0, 3);
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: idx,
        selectedItemColor: AppColors.orange400,
        unselectedItemColor: AppColors.gray400,
        type: BottomNavigationBarType.fixed,
        elevation: 12,
        backgroundColor: AppColors.white,
        onTap: (i) => context.go(_routes[i]),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt_outlined),  activeIcon: Icon(Icons.list_alt),  label: 'Listings'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.store_outlined),     activeIcon: Icon(Icons.store),     label: 'Profile'),
        ],
      ),
    );
  }
}
