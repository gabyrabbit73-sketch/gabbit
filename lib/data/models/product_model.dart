class Product {
  final String id;
  final String nombre;
  final String sku;
  final double precio;
  final bool activo;
  final DateTime fechaCreacion;

  Product({
    required this.id,
    required this.nombre,
    required this.sku,
    required this.precio,
    required this.activo,
    required this.fechaCreacion,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      sku: json['sku'] ?? '',
      precio: (json['precio'] ?? 0).toDouble(),
      activo: json['activo'] ?? true,
      fechaCreacion: DateTime.tryParse(json['fecha_creacion'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'sku': sku,
      'precio': precio,
      'activo': activo,
      'fecha_creacion': fechaCreacion.toIso8601String(),
    };
  }

  Product copyWith({
    String? id,
    String? nombre,
    String? sku,
    double? precio,
    bool? activo,
    DateTime? fechaCreacion,
  }) {
    return Product(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      sku: sku ?? this.sku,
      precio: precio ?? this.precio,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}