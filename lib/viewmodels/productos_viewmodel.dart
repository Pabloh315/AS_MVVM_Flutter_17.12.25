import 'package:flutter/material.dart';
import '../data/repositories/productos_repository.dart';
import '../models/producto.dart';
import '../core/network/api_exception.dart';

class ProductosViewModel extends ChangeNotifier {
  final ProductosRepository _repo = ProductosRepository();

  List<Producto> _productos = [];
  bool _loading = false;
  String? _error;

  List<Producto> get productos => _productos;
  bool get loading => _loading;
  String? get error => _error;

  /// Cargar todos los productos
  Future<void> loadProductos() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _productos = await _repo.getAll();
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = "Error al cargar productos: ${e.toString()}";
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Crear un nuevo producto
  Future<bool> createProducto(Producto producto) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final nuevo = await _repo.create(producto);
      _productos.add(nuevo);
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
      _error = "Error al crear producto: ${e.toString()}";
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Actualizar un producto
  Future<bool> updateProducto(Producto producto) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final actualizado = await _repo.update(producto);
      final index = _productos.indexWhere((p) => p.id == producto.id);
      if (index != -1) {
        _productos[index] = actualizado;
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
      _error = "Error al actualizar producto: ${e.toString()}";
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Eliminar un producto
  Future<bool> deleteProducto(int id) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _repo.delete(id);
      _productos.removeWhere((p) => p.id == id);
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
      _error = "Error al eliminar producto: ${e.toString()}";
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

