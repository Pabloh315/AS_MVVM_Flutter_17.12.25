class Factura {
  final int? id;
  final int pedidoId;
  final DateTime? fecha;
  final double? total;
  final String? estado;
  final Map<String, dynamic>? pedido; // Relación opcional

  Factura({
    this.id,
    required this.pedidoId,
    this.fecha,
    this.total,
    this.estado,
    this.pedido,
  });

  factory Factura.fromJson(Map<String, dynamic> json) {
    return Factura(
      id: json['id'] as int?,
      pedidoId: json['pedidoId'] as int? ?? json['pedido_id'] as int? ?? 0,
      fecha: json['fecha'] != null 
          ? DateTime.parse(json['fecha'] as String)
          : null,
      total: (json['total'] as num?)?.toDouble(),
      estado: json['estado'] as String?,
      pedido: json['pedido'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'pedidoId': pedidoId,
    };
    
    if (id != null) map['id'] = id;
    if (fecha != null) map['fecha'] = fecha!.toIso8601String();
    if (total != null) map['total'] = total;
    if (estado != null) map['estado'] = estado;
    
    return map;
  }
}

