import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/order_model.dart';
import '../../providers/orders_provider.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final isAdmin = ref.watch(authStateProvider)?.isAdmin ?? false;

    return orders.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
      data: (orderList) {
        final order = orderList.firstWhere(
          (o) => o.id == orderId,
          orElse: () => throw Exception('Orden no encontrada'),
        );

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Pedido #${order.id.substring(0, 8)}'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go(isAdmin ? '/admin/orders' : '/seller/history'),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order Info Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Cliente', style: AppTextStyles.body2),
                            _StatusBadge(status: order.estatus),
                          ],
                        ),
                        Text(order.clienteNombre, style: AppTextStyles.headline3),
                        const Divider(),
                        _InfoRow(label: 'Vendedor', value: order.vendedorNombre),
                        _InfoRow(
                          label: 'Fecha',
                          value: DateFormat('dd/MM/yyyy HH:mm').format(order.fechaPedido),
                        ),
                        _InfoRow(
                          label: 'Total Productos',
                          value: order.totalProductos.toString(),
                        ),
                        if (order.observaciones.isNotEmpty)
                          _InfoRow(label: 'Observaciones', value: order.observaciones),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Products
                Text('Productos', style: AppTextStyles.headline3),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ...order.detalles.map((detail) => ListTile(
                            title: Text(detail.productoNombre),
                            subtitle: Text('${detail.cantidad} x \$${detail.precio.toStringAsFixed(2)}'),
                            trailing: Text(
                              '\$${detail.subtotal.toStringAsFixed(2)}',
                              style: AppTextStyles.headline3,
                            ),
                          )),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total', style: AppTextStyles.headline2),
                            Text(
                              '\$${order.total.toStringAsFixed(2)}',
                              style: AppTextStyles.headline2.copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Actions (Admin only)
                if (isAdmin && order.estatus != OrderStatus.completado && order.estatus != OrderStatus.cancelado)
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      if (order.estatus == OrderStatus.pendiente)
                        ElevatedButton.icon(
                          onPressed: () => _updateStatus(ref, OrderStatus.confirmado),
                          icon: const Icon(Icons.check),
                          label: const Text('Confirmar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                          ),
                        ),
                      if (order.estatus == OrderStatus.confirmado)
                        ElevatedButton.icon(
                          onPressed: () => _updateStatus(ref, OrderStatus.completado),
                          icon: const Icon(Icons.done_all),
                          label: const Text('Completar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                          ),
                        ),
                      ElevatedButton.icon(
                        onPressed: () => _updateStatus(ref, OrderStatus.cancelado),
                        icon: const Icon(Icons.cancel),
                        label: const Text('Cancelar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _updateStatus(WidgetRef ref, OrderStatus status) async {
    await ref.read(ordersProvider.notifier).updateOrderStatus(orderId, status);
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: AppTextStyles.body2),
          ),
          Expanded(child: Text(value, style: AppTextStyles.body1)),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case OrderStatus.pendiente:
        color = AppColors.warning;
        label = 'Pendiente';
        break;
      case OrderStatus.confirmado:
        color = AppColors.secondary;
        label = 'Confirmado';
        break;
      case OrderStatus.completado:
        color = AppColors.success;
        label = 'Completado';
        break;
      case OrderStatus.cancelado:
        color = AppColors.error;
        label = 'Cancelado';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w500),
      ),
    );
  }
}