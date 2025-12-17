import 'package:flutter/material.dart';
import '../data/repositories/pedidos_repository.dart';
import '../models/pedido_producto.dart';
import '../core/network/api_exception.dart';

class PedidosViewModel extends ChangeNotifier {
  final PedidosRepository _repo = PedidosRepository();

  List<Pedido> _pedidos = [];
  bool _loading = false;
  String? _error;

  List<Pedido> get pedidos => _pedidos;
  bool get loading => _loading;
  String? get error => _error;

  /// Cargar todos los pedidos
  Future<void> loadPedidos() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _pedidos = await _repo.getAll();
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = "Error al cargar pedidos: ${e.toString()}";
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Crear un nuevo pedido
  Future<bool> createPedido(Pedido pedido) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final nuevo = await _repo.create(pedido);
      _pedidos.add(nuevo);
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
      _error = "Error al crear pedido: ${e.toString()}";
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Actualizar un pedido
  Future<bool> updatePedido(Pedido pedido) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final actualizado = await _repo.update(pedido);
      final index = _pedidos.indexWhere((p) => p.id == pedido.id);
      if (index != -1) {
        _pedidos[index] = actualizado;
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
      _error = "Error al actualizar pedido: ${e.toString()}";
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Eliminar un pedido
  Future<bool> deletePedido(int id) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _repo.delete(id);
      _pedidos.removeWhere((p) => p.id == id);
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
      _error = "Error al eliminar pedido: ${e.toString()}";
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

