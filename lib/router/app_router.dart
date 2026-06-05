import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../presentation/providers/auth_provider.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/admin/admin_dashboard_screen.dart';
import '../presentation/screens/admin/products_screen.dart';
import '../presentation/screens/admin/clients_screen.dart';
import '../presentation/screens/admin/sellers_screen.dart';
import '../presentation/screens/admin/orders_screen.dart';
import '../presentation/screens/admin/order_detail_screen.dart';
import '../presentation/screens/seller/seller_dashboard_screen.dart';
import '../presentation/screens/seller/new_order_screen.dart';
import '../presentation/screens/seller/order_history_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isAuthenticated = authState != null;
      final isLoginRoute = state.matchedLocation == '/login';

      if (!isAuthenticated && !isLoginRoute) {
        return '/login';
      }

      if (isAuthenticated && isLoginRoute) {
        final isAdmin = authState.isAdmin;
        return isAdmin ? '/admin' : '/seller';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Admin Routes
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
        routes: [
          GoRoute(
            path: 'products',
            builder: (context, state) => const ProductsScreen(),
          ),
          GoRoute(
            path: 'clients',
            builder: (context, state) => const ClientsScreen(),
          ),
          GoRoute(
            path: 'sellers',
            builder: (context, state) => const SellersScreen(),
          ),
          GoRoute(
            path: 'orders',
            builder: (context, state) => const OrdersScreen(),
          ),
          GoRoute(
            path: 'orders/:id',
            builder: (context, state) {
              final orderId = state.pathParameters['id']!;
              return OrderDetailScreen(orderId: orderId);
            },
          ),
        ],
      ),

      // Seller Routes
      GoRoute(
        path: '/seller',
        builder: (context, state) => const SellerDashboardScreen(),
        routes: [
          GoRoute(
            path: 'new-order',
            builder: (context, state) => const NewOrderScreen(),
          ),
          GoRoute(
            path: 'history',
            builder: (context, state) => const OrderHistoryScreen(),
          ),
          GoRoute(
            path: 'orders/:id',
            builder: (context, state) {
              final orderId = state.pathParameters['id']!;
              return OrderDetailScreen(orderId: orderId);
            },
          ),
        ],
      ),
    ],
  );
});