class Producto {
  final int? id;
  final String nombre;
  final String? descripcion;
  final double precio;
  final int? stock;
  final String? categoria;

  Producto({
    this.id,
    required this.nombre,
    this.descripcion,
    required this.precio,
    this.stock,
    this.categoria,
  });

  // Convertir desde JSON
  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] as int?,
      nombre: json['nombre'] as String? ?? '',
      descripcion: json['descripcion'] as String?,
      precio: (json['precio'] as num?)?.toDouble() ?? 0.0,
      stock: json['stock'] as int?,
      categoria: json['categoria'] as String?,
    );
  }

  // Convertir a JSON
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'nombre': nombre,
      'precio': precio,
    };
    
    if (id != null) map['id'] = id;
    if (descripcion != null && descripcion!.isNotEmpty) map['descripcion'] = descripcion;
    if (stock != null) map['stock'] = stock;
    if (categoria != null && categoria!.isNotEmpty) map['categoria'] = categoria;
    
    return map;
  }

  // Crear copia con cambios
  Producto copyWith({
    int? id,
    String? nombre,
    String? descripcion,
    double? precio,
    int? stock,
    String? categoria,
  }) {
    return Producto(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      categoria: categoria ?? this.categoria,
    );
  }
}

