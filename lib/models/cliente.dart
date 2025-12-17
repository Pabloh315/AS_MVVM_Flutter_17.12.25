class Cliente {
  final int? id;
  final String nombre;
  final String? email;
  final String? telefono;
  final String? direccion;

  Cliente({
    this.id,
    required this.nombre,
    this.email,
    this.telefono,
    this.direccion,
  });

  // Convertir desde JSON
  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: json['id'] as int?,
      nombre: json['nombre'] as String? ?? '',
      email: json['email'] as String?,
      telefono: json['telefono'] as String?,
      direccion: json['direccion'] as String?,
    );
  }

  // Convertir a JSON
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'nombre': nombre,
    };
    
    if (id != null) map['id'] = id;
    if (email != null && email!.isNotEmpty) map['email'] = email;
    if (telefono != null && telefono!.isNotEmpty) map['telefono'] = telefono;
    if (direccion != null && direccion!.isNotEmpty) map['direccion'] = direccion;
    
    return map;
  }

  // Crear copia con cambios
  Cliente copyWith({
    int? id,
    String? nombre,
    String? email,
    String? telefono,
    String? direccion,
  }) {
    return Cliente(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
    );
  }
}

