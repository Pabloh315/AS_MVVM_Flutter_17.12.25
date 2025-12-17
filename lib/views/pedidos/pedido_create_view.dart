import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/pedidos_viewmodel.dart';
import '../../viewmodels/clientes_viewmodel.dart';
import '../../viewmodels/productos_viewmodel.dart';
import '../../models/pedido_producto.dart';
import '../../models/cliente.dart';
import '../../models/producto.dart';

class PedidoCreateView extends StatefulWidget {
  const PedidoCreateView({super.key});

  @override
  State<PedidoCreateView> createState() => _PedidoCreateViewState();
}

class _PedidoCreateViewState extends State<PedidoCreateView> {
  final _formKey = GlobalKey<FormState>();
  Cliente? _selectedCliente;
  final List<Map<String, dynamic>> _productos = [];
  String? _estado;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientesViewModel>().loadClientes();
      context.read<ProductosViewModel>().loadProductos();
    });
  }

  void _addProducto(Producto producto, int cantidad) {
    setState(() {
      _productos.add({
        'producto': producto,
        'cantidad': cantidad,
        'precio': producto.precio,
      });
    });
  }

  void _removeProducto(int index) {
    setState(() {
      _productos.removeAt(index);
    });
  }

  double _calculateTotal() {
    return _productos.fold(0.0, (sum, item) {
      return sum + (item['precio'] * item['cantidad'] as num);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCliente == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Seleccione un cliente")),
      );
      return;
    }
    if (_productos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Agregue al menos un producto")),
      );
      return;
    }

    final vm = context.read<PedidosViewModel>();
    final pedido = Pedido(
      clienteId: _selectedCliente!.id!,
      estado: _estado ?? 'Pendiente',
      total: _calculateTotal(),
      productos: _productos.map((item) {
        return PedidoProducto(
          productoId: (item['producto'] as Producto).id!,
          cantidad: item['cantidad'] as int,
          precioUnitario: item['precio'] as double,
        );
      }).toList(),
    );

    final success = await vm.createPedido(pedido);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pedido creado exitosamente")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.error ?? "Error al crear pedido"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pedidosVm = context.watch<PedidosViewModel>();
    final clientesVm = context.watch<ClientesViewModel>();
    final productosVm = context.watch<ProductosViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Nuevo Pedido"),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<Cliente>(
                      value: _selectedCliente,
                      decoration: const InputDecoration(
                        labelText: "Cliente *",
                        border: OutlineInputBorder(),
                      ),
                      items: clientesVm.clientes.map((cliente) {
                        return DropdownMenuItem(
                          value: cliente,
                          child: Text(cliente.nombre),
                        );
                      }).toList(),
                      onChanged: (cliente) {
                        setState(() => _selectedCliente = cliente);
                      },
                      validator: (value) {
                        if (value == null) return "Seleccione un cliente";
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _estado,
                      decoration: const InputDecoration(
                        labelText: "Estado",
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Pendiente', child: Text("Pendiente")),
                        DropdownMenuItem(value: 'En Proceso', child: Text("En Proceso")),
                        DropdownMenuItem(value: 'Completado', child: Text("Completado")),
                        DropdownMenuItem(value: 'Cancelado', child: Text("Cancelado")),
                      ],
                      onChanged: (value) {
                        setState(() => _estado = value);
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text("Productos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ..._productos.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      final producto = item['producto'] as Producto;
                      final cantidad = item['cantidad'] as int;
                      return Card(
                        child: ListTile(
                          title: Text(producto.nombre),
                          subtitle: Text("Cantidad: $cantidad - Precio: \$${producto.precio}"),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeProducto(index),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final producto = await showDialog<Producto>(
                          context: context,
                          builder: (context) => _ProductoDialog(productos: productosVm.productos),
                        );
                        if (producto != null && mounted) {
                          final cantidad = await showDialog<int>(
                            context: context,
                            builder: (context) => _CantidadDialog(),
                          );
                          if (cantidad != null && cantidad > 0) {
                            _addProducto(producto, cantidad);
                          }
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text("Agregar Producto"),
                    ),
                    const SizedBox(height: 16),
                    if (_productos.isNotEmpty)
                      Card(
                        color: Colors.blue.shade50,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            "Total: \$${_calculateTotal().toStringAsFixed(2)}",
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: pedidosVm.loading ? null : _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: pedidosVm.loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Guardar Pedido"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductoDialog extends StatelessWidget {
  final List<Producto> productos;

  const _ProductoDialog({required this.productos});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Seleccionar Producto"),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: productos.length,
          itemBuilder: (context, index) {
            final producto = productos[index];
            return ListTile(
              title: Text(producto.nombre),
              subtitle: Text("\$${producto.precio.toStringAsFixed(2)}"),
              onTap: () => Navigator.pop(context, producto),
            );
          },
        ),
      ),
    );
  }
}

class _CantidadDialog extends StatefulWidget {
  const _CantidadDialog();

  @override
  State<_CantidadDialog> createState() => _CantidadDialogState();
}

class _CantidadDialogState extends State<_CantidadDialog> {
  final _cantidadCtrl = TextEditingController(text: '1');

  @override
  void dispose() {
    _cantidadCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Cantidad"),
      content: TextField(
        controller: _cantidadCtrl,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: "Cantidad"),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancelar"),
        ),
        TextButton(
          onPressed: () {
            final cantidad = int.tryParse(_cantidadCtrl.text);
            Navigator.pop(context, cantidad);
          },
          child: const Text("OK"),
        ),
      ],
    );
  }
}

