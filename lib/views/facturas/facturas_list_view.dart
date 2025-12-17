import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/facturas_viewmodel.dart';
import '../../models/factura.dart';
import '../../widgets/loading.dart';
import '../../widgets/empty_state.dart';

class FacturasListView extends StatefulWidget {
  const FacturasListView({super.key});

  @override
  State<FacturasListView> createState() => _FacturasListViewState();
}

class _FacturasListViewState extends State<FacturasListView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FacturasViewModel>().loadFacturas();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Facturas"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<FacturasViewModel>().loadFacturas(),
          ),
        ],
      ),
      body: Consumer<FacturasViewModel>(
        builder: (context, vm, _) {
          if (vm.loading && vm.facturas.isEmpty) {
            return const LoadingWidget();
          }

          if (vm.error != null && vm.facturas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(vm.error!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      vm.clearError();
                      vm.loadFacturas();
                    },
                    child: const Text("Reintentar"),
                  ),
                ],
              ),
            );
          }

          if (vm.facturas.isEmpty) {
            return const EmptyStateWidget(
              message: "No hay facturas registradas",
              icon: Icons.receipt_long_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: () => vm.loadFacturas(),
            child: ListView.builder(
              itemCount: vm.facturas.length,
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, index) {
                final factura = vm.facturas[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.receipt_long),
                    ),
                    title: Text("Factura #${factura.id ?? 'N/A'}"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (factura.fecha != null)
                          Text("Fecha: ${factura.fecha!.toString().split(' ')[0]}"),
                        if (factura.estado != null) Text("Estado: ${factura.estado}"),
                        if (factura.total != null)
                          Text("Total: \$${factura.total!.toStringAsFixed(2)}"),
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
                              title: const Text("Eliminar Factura"),
                              content: const Text("¿Está seguro de eliminar esta factura?"),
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
                            await vm.deleteFactura(factura.id!);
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
    );
  }
}
