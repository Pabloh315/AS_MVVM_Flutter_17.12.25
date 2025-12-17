import 'package:flutter/material.dart';
import '../data/repositories/facturas_repository.dart';
import '../models/factura.dart';
import '../core/network/api_exception.dart';

class FacturasViewModel extends ChangeNotifier {
  final FacturasRepository _repo = FacturasRepository();

  List<Factura> _facturas = [];
  bool _loading = false;
  String? _error;

  List<Factura> get facturas => _facturas;
  bool get loading => _loading;
  String? get error => _error;

  /// Cargar todas las facturas
  Future<void> loadFacturas() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _facturas = await _repo.getAll();
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = "Error al cargar facturas: ${e.toString()}";
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Crear una nueva factura
  Future<bool> createFactura(Factura factura) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final nueva = await _repo.create(factura);
      _facturas.add(nueva);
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
      _error = "Error al crear factura: ${e.toString()}";
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Actualizar una factura
  Future<bool> updateFactura(Factura factura) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final actualizada = await _repo.update(factura);
      final index = _facturas.indexWhere((f) => f.id == factura.id);
      if (index != -1) {
        _facturas[index] = actualizada;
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
      _error = "Error al actualizar factura: ${e.toString()}";
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Eliminar una factura
  Future<bool> deleteFactura(int id) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _repo.delete(id);
      _facturas.removeWhere((f) => f.id == id);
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
      _error = "Error al eliminar factura: ${e.toString()}";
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

