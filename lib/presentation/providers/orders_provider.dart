import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/order_model.dart';
import '../../data/models/order_detail_model.dart';
import 'auth_provider.dart';

final ordersProvider = StateNotifierProvider<OrdersNotifier, AsyncValue<List<Order>>>((ref) {
  return OrdersNotifier(ref);
});

class OrdersNotifier extends StateNotifier<AsyncValue<List<Order>>> {
  final Ref ref;

  OrdersNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadOrders();
  }

  Future<void> loadOrders() async {
    state = const AsyncValue.loading();
    try {
      final client = ref.read(supabaseProvider);
      final user = ref.read(authStateProvider);

      var query = client
          .from('orders')
          .select('*, order_details(*)')
          .order('fecha_pedido', ascending: false);

      if (user?.isSeller == true) {
        query = query.eq('vendedor_id', user!.id);
      }

      final response = await query;

      final orders = (response as List)
          .map((json) => Order.fromJson(json))
          .toList();

      state = AsyncValue.data(orders);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> createOrder({
    required String clienteId,
    required String clienteNombre,
    required List<Map<String, dynamic>> detalles,
    String observaciones = '',
  }) async {
    try {
      final client = ref.read(supabaseProvider);
      final user = ref.read(authStateProvider);
      if (user == null) return false;

      final orderId = const Uuid().v4();
      final totalProductos = detalles.fold<int>(0, (sum, d) => sum + (d['cantidad'] as int));

      // Create order
      await client.from('orders').insert({
        'id': orderId,
        'cliente_id': clienteId,
        'cliente_nombre': clienteNombre,
        'vendedor_id': user.id,
        'vendedor_nombre': user.nombre,
        'fecha_pedido': DateTime.now().toIso8601String(),
        'total_productos': totalProductos,
        'observaciones': observaciones,
        'estatus': 'pendiente',
      });

      // Create order details
      final detailsToInsert = detalles.map((d) => {
        'id': const Uuid().v4(),
        'order_id': orderId,
        'producto_id': d['producto_id'],
        'producto_nombre': d['producto_nombre'],
        'cantidad': d['cantidad'],
        'precio': d['precio'],
        'subtotal': d['subtotal'],
      }).toList();

      await client.from('order_details').insert(detailsToInsert);

      await loadOrders();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      final client = ref.read(supabaseProvider);
      await client
          .from('orders')
          .update({'estatus': status.name})
          .eq('id', orderId);

      await loadOrders();
      return true;
    } catch (e) {
      return false;
    }
  }
}

// Filter providers
final ordersFilterDateProvider = StateProvider<DateTime?>((ref) => null);
final ordersFilterClientProvider = StateProvider<String?>((ref) => null);

final filteredOrdersProvider = Provider<List<Order>>((ref) {
  final orders = ref.watch(ordersProvider);
  final dateFilter = ref.watch(ordersFilterDateProvider);
  final clientFilter = ref.watch(ordersFilterClientProvider);

  return orders.when(
    data: (list) {
      var filtered = list;

      if (dateFilter != null) {
        filtered = filtered.where((o) {
          return o.fechaPedido.year == dateFilter.year &&
              o.fechaPedido.month == dateFilter.month &&
              o.fechaPedido.day == dateFilter.day;
        }).toList();
      }

      if (clientFilter != null && clientFilter.isNotEmpty) {
        filtered = filtered.where((o) => o.clienteId == clientFilter).toList();
      }

      return filtered;
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Stats providers
final todayOrdersCountProvider = Provider<int>((ref) {
  final orders = ref.watch(ordersProvider);
  final now = DateTime.now();

  return orders.when(
    data: (list) => list.where((o) =>
      o.fechaPedido.year == now.year &&
      o.fechaPedido.month == now.month &&
      o.fechaPedido.day == now.day
    ).length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

final monthOrdersCountProvider = Provider<int>((ref) {
  final orders = ref.watch(ordersProvider);
  final now = DateTime.now();

  return orders.when(
    data: (list) => list.where((o) =>
      o.fechaPedido.year == now.year &&
      o.fechaPedido.month == now.month
    ).length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

final recentOrdersProvider = Provider<List<Order>>((ref) {
  final orders = ref.watch(ordersProvider);

  return orders.when(
    data: (list) => list.take(5).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});