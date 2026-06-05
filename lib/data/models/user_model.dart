enum UserRole {
  administrador,
  vendedor;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => UserRole.vendedor,
    );
  }
}

class User {
  final String id;
  final String email;
  final String nombre;
  final UserRole rol;

  User({
    required this.id,
    required this.email,
    required this.nombre,
    required this.rol,
  });

  bool get isAdmin => rol == UserRole.administrador;
  bool get isSeller => rol == UserRole.vendedor;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      nombre: json['nombre'] ?? '',
      rol: UserRole.fromString(json['rol'] ?? 'vendedor'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nombre': nombre,
      'rol': rol.name,
    };
  }
}