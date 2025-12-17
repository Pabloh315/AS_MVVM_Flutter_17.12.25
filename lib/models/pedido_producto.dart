import 'producto.dart';

class PedidoProducto {
  final int? id;
  final int productoId;
  final int cantidad;
  final double precioUnitario;
  final Producto? producto; // Relación opcional

  PedidoProducto({
    this.id,
    required this.productoId,
    required this.cantidad,
    required this.precioUnitario,
    this.producto,
  });

  factory PedidoProducto.fromJson(Map<String, dynamic> json) {
    return PedidoProducto(
      id: json['id'] as int?,
      productoId: json['productoId'] as int? ?? json['producto_id'] as int? ?? 0,
      cantidad: json['cantidad'] as int? ?? 0,
      precioUnitario: (json['precioUnitario'] as num?)?.toDouble() ?? 
                     (json['precio_unitario'] as num?)?.toDouble() ?? 0.0,
      producto: json['producto'] != null 
          ? Producto.fromJson(json['producto'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productoId': productoId,
      'cantidad': cantidad,
      'precioUnitario': precioUnitario,
    };
  }
}

class Pedido {
  final int? id;
  final int clienteId;
  final DateTime? fecha;
  final String? estado;
  final double? total;
  final List<PedidoProducto>? productos;
  final Map<String, dynamic>? cliente; // Relación opcional

  Pedido({
    this.id,
    required this.clienteId,
    this.fecha,
    this.estado,
    this.total,
    this.productos,
    this.cliente,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'] as int?,
      clienteId: json['clienteId'] as int? ?? json['cliente_id'] as int? ?? 0,
      fecha: json['fecha'] != null 
          ? DateTime.parse(json['fecha'] as String)
          : null,
      estado: json['estado'] as String?,
      total: (json['total'] as num?)?.toDouble(),
      productos: json['productos'] != null
          ? (json['productos'] as List)
              .map((p) => PedidoProducto.fromJson(p as Map<String, dynamic>))
              .toList()
          : null,
      cliente: json['cliente'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'clienteId': clienteId,
    };
    
    if (id != null) map['id'] = id;
    if (fecha != null) map['fecha'] = fecha!.toIso8601String();
    if (estado != null) map['estado'] = estado;
    if (total != null) map['total'] = total;
    if (productos != null) {
      map['productos'] = productos!.map((p) => p.toJson()).toList();
    }
    
    return map;
  }
}

