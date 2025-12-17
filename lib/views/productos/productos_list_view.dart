import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/productos_viewmodel.dart';
import '../../models/producto.dart';
import '../../widgets/loading.dart';
import '../../widgets/empty_state.dart';
import 'producto_form_view.dart';

class ProductosListView extends StatefulWidget {
  const ProductosListView({super.key});

  @override
  State<ProductosListView> createState() => _ProductosListViewState();
}

class _ProductosListViewState extends State<ProductosListView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductosViewModel>().loadProductos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Productos"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ProductosViewModel>().loadProductos(),
          ),
        ],
      ),
      body: Consumer<ProductosViewModel>(
        builder: (context, vm, _) {
          if (vm.loading && vm.productos.isEmpty) {
            return const LoadingWidget();
          }

          if (vm.error != null && vm.productos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(vm.error!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      vm.clearError();
                      vm.loadProductos();
                    },
                    child: const Text("Reintentar"),
                  ),
                ],
              ),
            );
          }

          if (vm.productos.isEmpty) {
            return const EmptyStateWidget(
              message: "No hay productos registrados",
              icon: Icons.inventory_2_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: () => vm.loadProductos(),
            child: ListView.builder(
              itemCount: vm.productos.length,
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, index) {
                final producto = vm.productos[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.inventory_2),
                    ),
                    title: Text(producto.nombre),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Precio: \$${producto.precio.toStringAsFixed(2)}"),
                        if (producto.stock != null) Text("Stock: ${producto.stock}"),
                        if (producto.categoria != null) Text("Categoría: ${producto.categoria}"),
                      ],
                    ),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 20),
                              SizedBox(width: 8),
                              Text("Editar"),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 20, color: Colors.red),
                              SizedBox(width: 8),
                              Text("Eliminar", style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) async {
                        if (value == 'edit') {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductoFormView(producto: producto),
                            ),
                          );
                          vm.loadProductos();
                        } else if (value == 'delete') {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Eliminar Producto"),
                              content: Text("¿Está seguro de eliminar ${producto.nombre}?"),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text("Cancelar"),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                                  child: const Text("Eliminar"),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true && context.mounted) {
                            await vm.deleteProducto(producto.id!);
                            if (vm.error != null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(vm.error!)),
                              );
                            }
                          }
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductoFormView()),
          );
          if (context.mounted) {
            context.read<ProductosViewModel>().loadProductos();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
