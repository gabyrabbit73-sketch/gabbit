import 'order_detail_model.dart';

enum OrderStatus {
  pendiente,
  confirmado,
  completado,
  cancelado;

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => OrderStatus.pendiente,
    );
  }
}

class Order {
  final String id;
  final String clienteId;
  final String clienteNombre;
  final String vendedorId;
  final String vendedorNombre;
  final DateTime fechaPedido;
  final int totalProductos;
  final String observaciones;
  final OrderStatus estatus;
  final List<OrderDetail> detalles;

  Order({
    required this.id,
    required this.clienteId,
    required this.clienteNombre,
    required this.vendedorId,
    required this.vendedorNombre,
    required this.fechaPedido,
    required this.totalProductos,
    required this.observaciones,
    required this.estatus,
    this.detalles = const [],
  });

  double get total => detalles.fold(0, (sum, d) => sum + d.subtotal);

  factory Order.fromJson(Map<String, dynamic> json) {
    final detallesJson = json['order_details'] as List<dynamic>? ?? [];
    return Order(
      id: json['id'] ?? '',
      clienteId: json['cliente_id'] ?? '',
      clienteNombre: json['cliente_nombre'] ?? '',
      vendedorId: json['vendedor_id'] ?? '',
      vendedorNombre: json['vendedor_nombre'] ?? '',
      fechaPedido: DateTime.tryParse(json['fecha_pedido'] ?? '') ?? DateTime.now(),
      totalProductos: json['total_productos'] ?? 0,
      observaciones: json['observaciones'] ?? '',
      estatus: OrderStatus.fromString(json['estatus'] ?? 'pendiente'),
      detalles: detallesJson.map((d) => OrderDetail.fromJson(d)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'cliente_nombre': clienteNombre,
      'vendedor_id': vendedorId,
      'vendedor_nombre': vendedorNombre,
      'fecha_pedido': fechaPedido.toIso8601String(),
      'total_productos': totalProductos,
      'observaciones': observaciones,
      'estatus': estatus.name,
    };
  }

  Order copyWith({
    String? id,
    String? clienteId,
    String? clienteNombre,
    String? vendedorId,
    String? vendedorNombre,
    DateTime? fechaPedido,
    int? totalProductos,
    String? observaciones,
    OrderStatus? estatus,
    List<OrderDetail>? detalles,
  }) {
    return Order(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      clienteNombre: clienteNombre ?? this.clienteNombre,
      vendedorId: vendedorId ?? this.vendedorId,
      vendedorNombre: vendedorNombre ?? this.vendedorNombre,
      fechaPedido: fechaPedido ?? this.fechaPedido,
      totalProductos: totalProductos ?? this.totalProductos,
      observaciones: observaciones ?? this.observaciones,
      estatus: estatus ?? this.estatus,
      detalles: detalles ?? this.detalles,
    );
  }
}