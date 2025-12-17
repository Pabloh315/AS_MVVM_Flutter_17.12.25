import '../../core/constants/endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../models/cliente.dart';

class ClientesRepository {
  final ApiClient _api = ApiClient();

  /// Obtener todos los clientes
  Future<List<Cliente>> getAll() async {
    try {
      final data = await _api.get(Endpoints.clientes);
      
      if (data == null) return [];
      
      // Si la respuesta es una lista directa
      if (data is List) {
        return data
            .map((json) {
              try {
                return Cliente.fromJson(json as Map<String, dynamic>);
              } catch (e) {
                return null;
              }
            })
            .whereType<Cliente>()
            .toList();
      }
      
      // Si la respuesta está dentro de un objeto (ej: {"data": [...]})
      if (data is Map<String, dynamic>) {
        // Buscar en diferentes campos posibles
        final listData = data['data'] ?? 
                        data['results'] ?? 
                        data['items'] ?? 
                        data['clientes'];
        
        if (listData is List) {
          return listData
              .map((json) {
                try {
                  return Cliente.fromJson(json as Map<String, dynamic>);
                } catch (e) {
                  return null;
                }
              })
              .whereType<Cliente>()
              .toList();
        }
      }
      
      return [];
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al obtener clientes: ${e.toString()}", statusCode: 0);
    }
  }

  /// Obtener un cliente por ID
  Future<Cliente> getById(int id) async {
    try {
      final data = await _api.get("${Endpoints.clientes}/$id");
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['cliente'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Cliente.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al obtener cliente: ${e.toString()}", statusCode: 0);
    }
  }

  /// Crear un nuevo cliente
  Future<Cliente> create(Cliente cliente) async {
    try {
      final data = await _api.post(Endpoints.clientes, cliente.toJson());
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['cliente'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Cliente.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al crear cliente: ${e.toString()}", statusCode: 0);
    }
  }

  /// Actualizar un cliente existente
  Future<Cliente> update(Cliente cliente) async {
    if (cliente.id == null) {
      throw Exception("El cliente debe tener un ID para actualizar");
    }
    
    try {
      final data = await _api.put("${Endpoints.clientes}/${cliente.id}", cliente.toJson());
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['cliente'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Cliente.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al actualizar cliente: ${e.toString()}", statusCode: 0);
    }
  }

  /// Eliminar un cliente
  Future<void> delete(int id) async {
    try {
      await _api.delete("${Endpoints.clientes}/$id");
    } catch (e) {
      throw ApiException("Error al eliminar cliente: ${e.toString()}", statusCode: 0);
    }
  }
}

