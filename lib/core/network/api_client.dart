import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_config.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  final TokenStorage _tokenStorage = TokenStorage();

  /// Genera headers para las peticiones HTTP
  /// [requireAuth] si es true, incluye el token JWT en Authorization header
  /// si es false, solo incluye Content-Type (útil para login)
  Future<Map<String, String>> _headers({bool requireAuth = true}) async {
    final headers = <String, String>{
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
    
    if (requireAuth) {
      final token = await _tokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers["Authorization"] = "Bearer $token";
      }
    }
    
    return headers;
  }

  Uri _uri(String path) => Uri.parse("${ApiConfig.baseUrl}$path");

  /// GET request con autenticación por defecto
  Future<dynamic> get(String path, {bool requireAuth = true}) async {
    try {
      final headers = await _headers(requireAuth: requireAuth);
      
      // Verificar que si requiere auth, el token esté presente
      if (requireAuth && !headers.containsKey("Authorization")) {
        throw ApiException(
          "Token de autenticación no encontrado. Por favor, inicie sesión nuevamente.",
          statusCode: 401,
        );
      }
      
      final res = await http.get(_uri(path), headers: headers);
      return _handle(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException("Error de conexión: ${e.toString()}", statusCode: 0);
    }
  }

  /// POST request
  /// [requireAuth] por defecto true, usar false para login
  Future<dynamic> post(String path, Map<String, dynamic> body, {bool requireAuth = true}) async {
    try {
      final headers = await _headers(requireAuth: requireAuth);
      
      // Verificar que si requiere auth, el token esté presente
      if (requireAuth && !headers.containsKey("Authorization")) {
        throw ApiException(
          "Token de autenticación no encontrado. Por favor, inicie sesión nuevamente.",
          statusCode: 401,
        );
      }
      
      final res = await http.post(
        _uri(path),
        headers: headers,
        body: jsonEncode(body),
      );
      return _handle(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException("Error de conexión: ${e.toString()}", statusCode: 0);
    }
  }

  /// PUT request con autenticación por defecto
  Future<dynamic> put(String path, Map<String, dynamic> body, {bool requireAuth = true}) async {
    try {
      final headers = await _headers(requireAuth: requireAuth);
      
      // Verificar que si requiere auth, el token esté presente
      if (requireAuth && !headers.containsKey("Authorization")) {
        throw ApiException(
          "Token de autenticación no encontrado. Por favor, inicie sesión nuevamente.",
          statusCode: 401,
        );
      }
      
      final res = await http.put(
        _uri(path),
        headers: headers,
        body: jsonEncode(body),
      );
      return _handle(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException("Error de conexión: ${e.toString()}", statusCode: 0);
    }
  }

  /// DELETE request con autenticación por defecto
  Future<dynamic> delete(String path, {bool requireAuth = true}) async {
    try {
      final headers = await _headers(requireAuth: requireAuth);
      
      // Verificar que si requiere auth, el token esté presente
      if (requireAuth && !headers.containsKey("Authorization")) {
        throw ApiException(
          "Token de autenticación no encontrado. Por favor, inicie sesión nuevamente.",
          statusCode: 401,
        );
      }
      
      final res = await http.delete(_uri(path), headers: headers);
      return _handle(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException("Error de conexión: ${e.toString()}", statusCode: 0);
    }
  }

  /// Maneja la respuesta HTTP y lanza excepciones si hay errores
  dynamic _handle(http.Response res) {
    final status = res.statusCode;
    
    // Si no hay body, retornar null para códigos exitosos
    if (res.body.isEmpty) {
      if (status >= 200 && status < 300) return null;
      throw ApiException("Error HTTP $status", statusCode: status);
    }

    dynamic body;
    try {
      body = jsonDecode(res.body);
    } catch (e) {
      // Si no es JSON válido, lanzar excepción con el body como texto
      if (status >= 200 && status < 300) return res.body;
      throw ApiException("Error HTTP $status: ${res.body}", statusCode: status);
    }

    if (status >= 200 && status < 300) return body;

    // Extraer mensaje de error de diferentes formatos posibles
    String message = "Error HTTP $status";
    if (body is Map) {
      message = body["message"]?.toString() ?? 
                body["error"]?.toString() ?? 
                body["detail"]?.toString() ??
                body["msg"]?.toString() ??
                body["errorMessage"]?.toString() ??
                message;
      
      // Si el mensaje sigue siendo genérico, intentar obtener más información
      if (message == "Error HTTP $status") {
        final errorData = body["error"] ?? body["errors"];
        if (errorData != null) {
          if (errorData is String) {
            message = errorData;
          } else if (errorData is Map) {
            message = errorData.toString();
          }
        }
      }
    }

    // Mensajes más descriptivos para códigos comunes
    // Solo sobrescribir si no se encontró un mensaje específico del servidor
    if (message == "Error HTTP $status" || message.isEmpty) {
      switch (status) {
        case 500:
          message = "Error interno del servidor. Por favor, intente más tarde.";
          break;
        case 401:
          message = "No autorizado. Por favor, inicie sesión nuevamente.";
          break;
        case 403:
          message = "Acceso denegado. No tiene permisos para esta operación.";
          break;
        case 404:
          message = "Recurso no encontrado.";
          break;
        case 400:
          message = "Solicitud incorrecta. Verifique los datos enviados.";
          break;
        case 422:
          message = "Error de validación. Verifique los datos enviados.";
          break;
        default:
          message = "Error HTTP $status";
      }
    }

    throw ApiException(message, statusCode: status);
  }
}
