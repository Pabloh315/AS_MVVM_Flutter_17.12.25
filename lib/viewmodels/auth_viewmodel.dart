import 'package:flutter/material.dart';
import '../data/repositories/auth_repository.dart';
import '../core/network/api_exception.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  bool loading = false;
  String? error;

  /// Realiza el login y retorna true si es exitoso, false si falla
  /// Los errores se almacenan en [error] para mostrarlos en la UI
  Future<bool> login(String user, String pass) async {
    // Validación básica
    if (user.trim().isEmpty) {
      error = "Por favor ingrese su usuario o email";
      notifyListeners();
      return false;
    }

    if (pass.trim().isEmpty) {
      error = "Por favor ingrese su contraseña";
      notifyListeners();
      return false;
    }

    loading = true;
    error = null;
    notifyListeners();

    try {
      await _repo.login(user.trim(), pass);
      loading = false;
      error = null;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      // Manejar errores de API con mensajes más claros
      String errorMessage;
      switch (e.statusCode) {
        case 401:
          errorMessage = "Credenciales incorrectas. Verifique su usuario y contraseña.";
          break;
        case 403:
          errorMessage = "Acceso denegado. Verifique sus credenciales.";
          break;
        case 404:
          errorMessage = "Servicio no encontrado. Verifique la conexión.";
          break;
        case 500:
          errorMessage = "Error del servidor. Intente más tarde.";
          break;
        default:
          errorMessage = e.message.isNotEmpty 
              ? e.message 
              : "Error al iniciar sesión. Código: ${e.statusCode}";
      }
      error = errorMessage;
      loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      // Manejar otros errores (conexión, formato, etc.)
      error = e.toString().replaceFirst("Exception: ", "");
      if (error!.contains("SocketException") || error!.contains("Failed host lookup")) {
        error = "Error de conexión. Verifique su internet.";
      }
      loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Limpia el token y cierra sesión
  Future<void> logout() async {
    loading = true;
    notifyListeners();
    try {
      await _repo.logout();
    } catch (e) {
      error = "Error al cerrar sesión";
    } finally {
      loading = false;
      error = null;
      notifyListeners();
    }
  }

  /// Limpia el error manualmente
  void clearError() {
    error = null;
    notifyListeners();
  }
}
