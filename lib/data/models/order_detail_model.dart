class OrderDetail {
  final String id;
  final String orderId;
  final String productoId;
  final String productoNombre;
  final int cantidad;
  final double precio;
  final double subtotal;

  OrderDetail({
    required this.id,
    required this.orderId,
    required this.productoId,
    required this.productoNombre,
    required this.cantidad,
    required this.precio,
    required this.subtotal,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    return OrderDetail(
      id: json['id'] ?? '',
      orderId: json['order_id'] ?? '',
      productoId: json['producto_id'] ?? '',
      productoNombre: json['producto_nombre'] ?? '',
      cantidad: json['cantidad'] ?? 0,
      precio: (json['precio'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'producto_id': productoId,
      'producto_nombre': productoNombre,
      'cantidad': cantidad,
      'precio': precio,
      'subtotal': subtotal,
    };
  }
}