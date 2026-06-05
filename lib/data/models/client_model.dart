class Client {
  final String id;
  final String nombre;
  final String direccion;
  final String telefono;
  final bool activo;

  Client({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.telefono,
    required this.activo,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      direccion: json['direccion'] ?? '',
      telefono: json['telefono'] ?? '',
      activo: json['activo'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'direccion': direccion,
      'telefono': telefono,
      'activo': activo,
    };
  }

  Client copyWith({
    String? id,
    String? nombre,
    String? direccion,
    String? telefono,
    bool? activo,
  }) {
    return Client(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      direccion: direccion ?? this.direccion,
      telefono: telefono ?? this.telefono,
      activo: activo ?? this.activo,
    );
  }
}