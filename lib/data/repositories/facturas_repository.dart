import '../../core/constants/endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../models/factura.dart';

class FacturasRepository {
  final ApiClient _api = ApiClient();

  /// Obtener todas las facturas
  Future<List<Factura>> getAll() async {
    try {
      final data = await _api.get(Endpoints.facturas);
      
      if (data == null) return [];
      
      // Si la respuesta es una lista directa
      if (data is List) {
        return data
            .map((json) {
              try {
                return Factura.fromJson(json as Map<String, dynamic>);
              } catch (e) {
                return null;
              }
            })
            .whereType<Factura>()
            .toList();
      }
      
      // Si la respuesta está dentro de un objeto (ej: {"data": [...]})
      if (data is Map<String, dynamic>) {
        // Buscar en diferentes campos posibles
        final listData = data['data'] ?? 
                        data['results'] ?? 
                        data['items'] ?? 
                        data['facturas'];
        
        if (listData is List) {
          return listData
              .map((json) {
                try {
                  return Factura.fromJson(json as Map<String, dynamic>);
                } catch (e) {
                  return null;
                }
              })
              .whereType<Factura>()
              .toList();
        }
      }
      
      return [];
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al obtener facturas: ${e.toString()}", statusCode: 0);
    }
  }

  /// Obtener una factura por ID
  Future<Factura> getById(int id) async {
    try {
      final data = await _api.get("${Endpoints.facturas}/$id");
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['factura'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Factura.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al obtener factura: ${e.toString()}", statusCode: 0);
    }
  }

  /// Crear una nueva factura
  Future<Factura> create(Factura factura) async {
    try {
      final data = await _api.post(Endpoints.facturas, factura.toJson());
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['factura'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Factura.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al crear factura: ${e.toString()}", statusCode: 0);
    }
  }

  /// Actualizar una factura existente
  Future<Factura> update(Factura factura) async {
    if (factura.id == null) {
      throw Exception("La factura debe tener un ID para actualizar");
    }
    
    try {
      final data = await _api.put("${Endpoints.facturas}/${factura.id}", factura.toJson());
      
      // Si la respuesta está dentro de un objeto
      Map<String, dynamic> json;
      if (data is Map<String, dynamic>) {
        json = data['data'] ?? data['result'] ?? data['factura'] ?? data;
      } else {
        json = data as Map<String, dynamic>;
      }
      
      return Factura.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Error al actualizar factura: ${e.toString()}", statusCode: 0);
    }
  }

  /// Eliminar una factura
  Future<void> delete(int id) async {
    try {
      await _api.delete("${Endpoints.facturas}/$id");
    } catch (e) {
      throw ApiException("Error al eliminar factura: ${e.toString()}", statusCode: 0);
    }
  }
}

