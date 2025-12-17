import '../../core/constants/endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../models/producto.dart';

class ProductosRepository {
  final ApiClient _api = ApiClient();

  /// Obtener todos los productos
  Future<List<Producto>> getAll() async {
    try {
      final data = await _api.get(Endpoints.productos);
      
      if (data == null) return [];
      
      // Si la respuesta es una lista directa
      if (data is List) {
        return data
            .map((json) {
              try {
                return Producto.fromJson(json as Map<String, dynamic>);
              } catch (e) {
                return null;
              }
            })
            .whereType<Producto>()
            .toList();
      }
      
      // Si la respuesta está dentro de un objeto (ej: {"data": [...]})
      if (data is Map<String, dynamic>) {
        // Buscar en diferentes campos posibles
        final listData = data['data'] ?? 
                        data['results'] ?? 
                        data['items'] ?? 
                        data['productos'];
        
        if (listData is List) {
          return listData
              .map((json) {
                try {
                  return Producto.fromJson(json as Map<String, dynamic>);
                } catch (e) {
                  return null;
                }
              })
              .whereType<Producto>()
              .toList();
        }
      }
      
      return [];
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al obtener productos: ${e.toString()}", statusCode: 0);
    }
  }

  /// Obtener un producto por ID
  Future<Producto> getById(int id) async {
    try {
      final data = await _api.get("${Endpoints.productos}/$id");
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['producto'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Producto.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al obtener producto: ${e.toString()}", statusCode: 0);
    }
  }

  /// Crear un nuevo producto
  Future<Producto> create(Producto producto) async {
    try {
      final data = await _api.post(Endpoints.productos, producto.toJson());
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['producto'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Producto.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al crear producto: ${e.toString()}", statusCode: 0);
    }
  }

  /// Actualizar un producto existente
  Future<Producto> update(Producto producto) async {
    if (producto.id == null) {
      throw Exception("El producto debe tener un ID para actualizar");
    }
    
    try {
      final data = await _api.put("${Endpoints.productos}/${producto.id}", producto.toJson());
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['producto'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Producto.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al actualizar producto: ${e.toString()}", statusCode: 0);
    }
  }

  /// Eliminar un producto
  Future<void> delete(int id) async {
    try {
      await _api.delete("${Endpoints.productos}/$id");
    } catch (e) {
      throw ApiException("Error al eliminar producto: ${e.toString()}", statusCode: 0);
    }
  }
}

