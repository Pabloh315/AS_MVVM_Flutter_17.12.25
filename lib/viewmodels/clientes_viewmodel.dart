import 'package:flutter/material.dart';
import '../data/repositories/clientes_repository.dart';
import '../models/cliente.dart';
import '../core/network/api_exception.dart';

class ClientesViewModel extends ChangeNotifier {
  final ClientesRepository _repo = ClientesRepository();

  List<Cliente> _clientes = [];
  bool _loading = false;
  String? _error;

  List<Cliente> get clientes => _clientes;
  bool get loading => _loading;
  String? get error => _error;

  /// Cargar todos los clientes
  Future<void> loadClientes() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _clientes = await _repo.getAll();
      _error = null;
    } on ApiException catch (e) {
      // Si es error de autenticación, el mensaje ya es claro
      if (e.statusCode == 401 || e.statusCode == 403) {
        _error = e.message;
      } else {
        _error = e.message;
      }
    } catch (e) {
      _error = "Error al cargar clientes: ${e.toString()}";
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Crear un nuevo cliente
  Future<bool> createCliente(Cliente cliente) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final nuevo = await _repo.create(cliente);
      _clientes.add(nuevo);
      _error = null;
      _loading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = "Error al crear cliente: ${e.toString()}";
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Actualizar un cliente
  Future<bool> updateCliente(Cliente cliente) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final actualizado = await _repo.update(cliente);
      final index = _clientes.indexWhere((c) => c.id == cliente.id);
      if (index != -1) {
        _clientes[index] = actualizado;
      }
      _error = null;
      _loading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = "Error al actualizar cliente: ${e.toString()}";
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Eliminar un cliente
  Future<bool> deleteCliente(int id) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _repo.delete(id);
      _clientes.removeWhere((c) => c.id == id);
      _error = null;
      _loading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = "Error al eliminar cliente: ${e.toString()}";
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

