import '../../core/constants/endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';

class AuthRepository {
  final ApiClient _api = ApiClient();
  final TokenStorage _storage = TokenStorage();

  /// Realiza el login sin enviar header Authorization
  /// Acepta username o email según lo que reciba
  /// Extrae el token de múltiples campos posibles: token, access_token, jwt
  /// Si el endpoint principal falla con 404, intenta endpoints alternativos automáticamente
  /// Intenta múltiples formatos de body para compatibilidad con diferentes APIs
  Future<void> login(String emailOrUser, String password) async {
    // Lista de endpoints a intentar (principal + alternativos)
    final endpointsToTry = [Endpoints.login, ...Endpoints.loginAlternatives];
    
    // Múltiples variantes de body para compatibilidad con diferentes APIs
    final bodyVariants = [
      // Formato estándar con username
      {"username": emailOrUser, "password": password},
      // Formato con email
      {"email": emailOrUser, "password": password},
      // Formato con user
      {"user": emailOrUser, "password": password},
      // Formato con usuario (español)
      {"usuario": emailOrUser, "password": password},
      // Formato con contrasena (español)
      {"username": emailOrUser, "contrasena": password},
      {"email": emailOrUser, "contrasena": password},
      // Formato con pass
      {"username": emailOrUser, "pass": password},
      {"email": emailOrUser, "pass": password},
    ];

    dynamic data;
    ApiException? lastException;

    // Intentar cada combinación de endpoint y body
    // Estrategia: intentar primero el endpoint principal con todas las variantes de body
    // Si falla con 403, intentar siguiente variante de body (puede ser formato incorrecto)
    // Si falla con 404, intentar siguiente endpoint
    bool success = false;
    
    for (final endpoint in endpointsToTry) {
      for (final body in bodyVariants) {
        try {
          // Realizar POST sin autenticación (requireAuth: false)
          data = await _api.post(
            endpoint,
            body,
            requireAuth: false, // Importante: login NO debe enviar Authorization
          );
          
          // Si llegamos aquí, el endpoint y body funcionaron
          success = true;
          break;
        } on ApiException catch (e) {
          lastException = e;
          
          // Si es 404, cambiar de endpoint
          if (e.statusCode == 404) {
            break; // Salir del loop de body y probar siguiente endpoint
          } 
          // Si es 403, puede ser formato incorrecto, intentar siguiente variante de body
          else if (e.statusCode == 403) {
            continue; // Intentar siguiente variante de body con el mismo endpoint
          }
          // Para otros errores (401, 500, etc.), guardar y salir
          else {
            break; // Salir y lanzar el error
          }
        } catch (e) {
          // Otros errores inesperados
          lastException = ApiException(e.toString(), statusCode: 0);
          break;
        }
      }
      
      // Si ya obtuvimos datos, salir del loop de endpoints
      if (success) {
        break;
      }
      
      // Si hay un error que no es 404 ni 403, no intentar más endpoints
      if (lastException != null && 
          lastException.statusCode != 404 && 
          lastException.statusCode != 403) {
        break;
      }
    }

    // Si todos los intentos fallaron con 404
    if (data == null && lastException != null && lastException.statusCode == 404) {
      throw ApiException(
        "Endpoint de login no encontrado. Verifique la configuración del servidor.",
        statusCode: 404,
      );
    }
    
    // Si hay un error que no es 404 y no tenemos datos, lanzarlo
    if (data == null && lastException != null) {
      throw lastException;
    }

    // Si no hay datos, lanzar error
    if (data == null) {
      throw ApiException(
        "El servidor no devolvió datos en la respuesta.",
        statusCode: 200, // Respuesta exitosa pero sin datos
      );
    }

    // Extraer token de múltiples campos posibles y formatos
    String? token;
    
    // Si data es un string directamente (token como string)
    if (data is String && data.trim().isNotEmpty) {
      token = data.trim();
    }
    // Si data es un Map, buscar en múltiples ubicaciones
    else if (data is Map) {
      // Buscar en raíz
      token = data["token"]?.toString() ?? 
              data["access_token"]?.toString() ?? 
              data["accessToken"]?.toString() ??
              data["jwt"]?.toString() ??
              data["JWT"]?.toString() ??
              data["authToken"]?.toString() ??
              data["auth_token"]?.toString();
      
      // Si no está en raíz, buscar en objetos anidados
      if (token == null || token.isEmpty) {
        // Buscar en data.token, data.access_token, etc.
        final nestedData = data["data"];
        if (nestedData is Map) {
          token = nestedData["token"]?.toString() ?? 
                  nestedData["access_token"]?.toString() ??
                  nestedData["accessToken"]?.toString() ??
                  nestedData["jwt"]?.toString();
        }
        
        // Buscar en user.token, user.access_token, etc.
        if ((token == null || token.isEmpty)) {
          final userData = data["user"];
          if (userData is Map) {
            token = userData["token"]?.toString() ?? 
                    userData["access_token"]?.toString();
          }
        }
        
        // Buscar en result.token, result.access_token, etc.
        if ((token == null || token.isEmpty)) {
          final resultData = data["result"];
          if (resultData is Map) {
            token = resultData["token"]?.toString() ?? 
                    resultData["access_token"]?.toString();
          }
        }
      }
    }

    // Si aún no hay token, lanzar error descriptivo
    if (token == null || token.isEmpty) {
      // Crear mensaje de error más útil para debugging
      String debugInfo = "";
      if (data is Map) {
        debugInfo = "\nCampos recibidos: ${data.keys.join(', ')}";
      } else {
        debugInfo = "\nTipo de respuesta: ${data.runtimeType}";
      }
      
      throw Exception(
        "No se encontró el token en la respuesta del servidor.$debugInfo\n"
        "Por favor, verifique que el servidor esté devolviendo el token en uno de estos campos: "
        "token, access_token, jwt, data.token, data.access_token"
      );
    }

    // Guardar token en SharedPreferences
    await _storage.saveToken(token);
  }

  /// Limpia el token almacenado
  Future<void> logout() async => _storage.clear();
}
