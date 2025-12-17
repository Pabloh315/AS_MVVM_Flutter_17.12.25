import '../../core/constants/endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../models/pedido_producto.dart';

class PedidosRepository {
  final ApiClient _api = ApiClient();

  /// Obtener todos los pedidos
  Future<List<Pedido>> getAll() async {
    try {
      final data = await _api.get(Endpoints.pedidos);
      
      if (data == null) return [];
      
      // Si la respuesta es una lista directa
      if (data is List) {
        return data
            .map((json) {
              try {
                return Pedido.fromJson(json as Map<String, dynamic>);
              } catch (e) {
                return null;
              }
            })
            .whereType<Pedido>()
            .toList();
      }
      
      // Si la respuesta está dentro de un objeto (ej: {"data": [...]})
      if (data is Map<String, dynamic>) {
        // Buscar en diferentes campos posibles
        final listData = data['data'] ?? 
                        data['results'] ?? 
                        data['items'] ?? 
                        data['pedidos'];
        
        if (listData is List) {
          return listData
              .map((json) {
                try {
                  return Pedido.fromJson(json as Map<String, dynamic>);
                } catch (e) {
                  return null;
                }
              })
              .whereType<Pedido>()
              .toList();
        }
      }
      
      return [];
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al obtener pedidos: ${e.toString()}", statusCode: 0);
    }
  }

  /// Obtener un pedido por ID
  Future<Pedido> getById(int id) async {
    try {
      final data = await _api.get("${Endpoints.pedidos}/$id");
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['pedido'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Pedido.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al obtener pedido: ${e.toString()}", statusCode: 0);
    }
  }

  /// Crear un nuevo pedido
  Future<Pedido> create(Pedido pedido) async {
    try {
      final data = await _api.post(Endpoints.pedidos, pedido.toJson());
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['pedido'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Pedido.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al crear pedido: ${e.toString()}", statusCode: 0);
    }
  }

  /// Actualizar un pedido existente
  Future<Pedido> update(Pedido pedido) async {
    if (pedido.id == null) {
      throw Exception("El pedido debe tener un ID para actualizar");
    }
    
    try {
      final data = await _api.put("${Endpoints.pedidos}/${pedido.id}", pedido.toJson());
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['pedido'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Pedido.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al actualizar pedido: ${e.toString()}", statusCode: 0);
    }
  }

  /// Eliminar un pedido
  Future<void> delete(int id) async {
    try {
      await _api.delete("${Endpoints.pedidos}/$id");
    } catch (e) {
      throw ApiException("Error al eliminar pedido: ${e.toString()}", statusCode: 0);
    }
  }
}

