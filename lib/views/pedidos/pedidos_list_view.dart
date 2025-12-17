import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/pedidos_viewmodel.dart';
import '../../models/pedido_producto.dart';
import '../../widgets/loading.dart';
import '../../widgets/empty_state.dart';
import 'pedido_create_view.dart';

class PedidosListView extends StatefulWidget {
  const PedidosListView({super.key});

  @override
  State<PedidosListView> createState() => _PedidosListViewState();
}

class _PedidosListViewState extends State<PedidosListView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PedidosViewModel>().loadPedidos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pedidos"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<PedidosViewModel>().loadPedidos(),
          ),
        ],
      ),
      body: Consumer<PedidosViewModel>(
        builder: (context, vm, _) {
          if (vm.loading && vm.pedidos.isEmpty) {
            return const LoadingWidget();
          }

          if (vm.error != null && vm.pedidos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(vm.error!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      vm.clearError();
                      vm.loadPedidos();
                    },
                    child: const Text("Reintentar"),
                  ),
                ],
              ),
            );
          }

          if (vm.pedidos.isEmpty) {
            return const EmptyStateWidget(
              message: "No hay pedidos registrados",
              icon: Icons.shopping_cart_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: () => vm.loadPedidos(),
            child: ListView.builder(
              itemCount: vm.pedidos.length,
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, index) {
                final pedido = vm.pedidos[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.shopping_cart),
                    ),
                    title: Text("Pedido #${pedido.id ?? 'N/A'}"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (pedido.fecha != null)
                          Text("Fecha: ${pedido.fecha!.toString().split(' ')[0]}"),
                        if (pedido.estado != null) Text("Estado: ${pedido.estado}"),
                        if (pedido.total != null)
                          Text("Total: \$${pedido.total!.toStringAsFixed(2)}"),
                      ],
                    ),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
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
                        if (value == 'delete') {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Eliminar Pedido"),
                              content: const Text("¿Está seguro de eliminar este pedido?"),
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
                            await vm.deletePedido(pedido.id!);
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
            MaterialPageRoute(builder: (_) => const PedidoCreateView()),
          );
          if (context.mounted) {
            context.read<PedidosViewModel>().loadPedidos();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
