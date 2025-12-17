import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/productos_viewmodel.dart';
import '../../models/producto.dart';

class ProductoFormView extends StatefulWidget {
  final Producto? producto;

  const ProductoFormView({super.key, this.producto});

  @override
  State<ProductoFormView> createState() => _ProductoFormViewState();
}

class _ProductoFormViewState extends State<ProductoFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _categoriaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.producto != null) {
      _nombreCtrl.text = widget.producto!.nombre;
      _descripcionCtrl.text = widget.producto!.descripcion ?? '';
      _precioCtrl.text = widget.producto!.precio.toString();
      _stockCtrl.text = widget.producto!.stock?.toString() ?? '';
      _categoriaCtrl.text = widget.producto!.categoria ?? '';
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    _precioCtrl.dispose();
    _stockCtrl.dispose();
    _categoriaCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<ProductosViewModel>();
    final producto = Producto(
      id: widget.producto?.id,
      nombre: _nombreCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim().isEmpty
          ? null
          : _descripcionCtrl.text.trim(),
      precio: double.tryParse(_precioCtrl.text) ?? 0.0,
      stock: _stockCtrl.text.trim().isEmpty
          ? null
          : int.tryParse(_stockCtrl.text),
      categoria: _categoriaCtrl.text.trim().isEmpty
          ? null
          : _categoriaCtrl.text.trim(),
    );

    final success = widget.producto == null
        ? await vm.createProducto(producto)
        : await vm.updateProducto(producto);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.producto == null
              ? "Producto creado exitosamente"
              : "Producto actualizado exitosamente"),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.error ?? "Error al guardar producto"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductosViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.producto == null ? "Nuevo Producto" : "Editar Producto"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(
                  labelText: "Nombre *",
                  border: OutlineInputBorder(),
                ),
                enabled: !vm.loading,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "El nombre es requerido";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionCtrl,
                decoration: const InputDecoration(
                  labelText: "Descripción",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                enabled: !vm.loading,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _precioCtrl,
                decoration: const InputDecoration(
                  labelText: "Precio *",
                  border: OutlineInputBorder(),
                  prefixText: "\$ ",
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                enabled: !vm.loading,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "El precio es requerido";
                  }
                  if (double.tryParse(value) == null) {
                    return "Ingrese un precio válido";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stockCtrl,
                decoration: const InputDecoration(
                  labelText: "Stock",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                enabled: !vm.loading,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoriaCtrl,
                decoration: const InputDecoration(
                  labelText: "Categoría",
                  border: OutlineInputBorder(),
                ),
                enabled: !vm.loading,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: vm.loading ? null : _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: vm.loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Guardar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

