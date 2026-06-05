import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orders_provider.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider);
    final todayCount = ref.watch(todayOrdersCountProvider);
    final monthCount = ref.watch(monthOrdersCountProvider);
    final recentOrders = ref.watch(recentOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Panel Administrador'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authStateProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(ordersProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome
              Text(
                'Hola, ${user?.nombre ?? 'Admin'}',
                style: AppTextStyles.headline2,
              ),
              const SizedBox(height: 24),

              // Stats
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Pedidos Hoy',
                      value: todayCount.toString(),
                      icon: Icons.today,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'Pedidos Mes',
                      value: monthCount.toString(),
                      icon: Icons.calendar_month,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Access
              Text('Accesos Rápidos', style: AppTextStyles.headline3),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  _QuickAccessCard(
                    title: 'Productos',
                    icon: Icons.inventory_2_outlined,
                    onTap: () => context.go('/admin/products'),
                  ),
                  _QuickAccessCard(
                    title: 'Clientes',
                    icon: Icons.people_outline,
                    onTap: () => context.go('/admin/clients'),
                  ),
                  _QuickAccessCard(
                    title: 'Vendedores',
                    icon: Icons.person_outline,
                    onTap: () => context.go('/admin/sellers'),
                  ),
                  _QuickAccessCard(
                    title: 'Pedidos',
                    icon: Icons.receipt_long_outlined,
                    onTap: () => context.go('/admin/orders'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Recent Orders
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Últimos Pedidos', style: AppTextStyles.headline3),
                  TextButton(
                    onPressed: () => context.go('/admin/orders'),
                    child: const Text('Ver todos'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (recentOrders.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No hay pedidos aún'),
                  ),
                )
              else
                ...recentOrders.map((order) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          child: const Icon(Icons.receipt, color: AppColors.primary),
                        ),
                        title: Text(order.clienteNombre),
                        subtitle: Text(
                          '${order.totalProductos} productos - \$${order.total.toStringAsFixed(2)}',
                        ),
                        trailing: Text(
                          _formatDate(order.fechaPedido),
                          style: AppTextStyles.caption,
                        ),
                        onTap: () => context.go('/admin/orders/${order.id}'),
                      ),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(title, style: AppTextStyles.body2),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTextStyles.headline1.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickAccessCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: AppColors.primary),
              const SizedBox(height: 8),
              Text(title, style: AppTextStyles.headline3),
            ],
          ),
        ),
      ),
    );
  }
}