import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/clientes_viewmodel.dart';
import '../../models/cliente.dart';
import '../../widgets/loading.dart';
import '../../widgets/empty_state.dart';
import 'cliente_form_view.dart';

class ClientesListView extends StatefulWidget {
  const ClientesListView({super.key});

  @override
  State<ClientesListView> createState() => _ClientesListViewState();
}

class _ClientesListViewState extends State<ClientesListView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientesViewModel>().loadClientes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Clientes"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ClientesViewModel>().loadClientes(),
          ),
        ],
      ),
      body: Consumer<ClientesViewModel>(
        builder: (context, vm, _) {
          if (vm.loading && vm.clientes.isEmpty) {
            return const LoadingWidget();
          }

          // Si hay error pero no hay clientes, mostrar mensaje con opción de reintentar
          // Pero si hay clientes previos, mostrarlos de todas formas
          if (vm.error != null && vm.clientes.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      vm.error!,
                      style: TextStyle(color: Colors.red.shade700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        vm.clearError();
                        vm.loadClientes();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text("Reintentar"),
                    ),
                  ],
                ),
              ),
            );
          }

          if (vm.clientes.isEmpty) {
            return const EmptyStateWidget(
              message: "No hay clientes registrados",
              icon: Icons.people_outline,
            );
          }

          return RefreshIndicator(
            onRefresh: () => vm.loadClientes(),
            child: ListView.builder(
              itemCount: vm.clientes.length,
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, index) {
                final cliente = vm.clientes[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    title: Text(cliente.nombre),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (cliente.email != null) Text("Email: ${cliente.email}"),
                        if (cliente.telefono != null) Text("Tel: ${cliente.telefono}"),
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
                              builder: (_) => ClienteFormView(cliente: cliente),
                            ),
                          );
                          vm.loadClientes();
                        } else if (value == 'delete') {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Eliminar Cliente"),
                              content: Text("¿Está seguro de eliminar a ${cliente.nombre}?"),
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
                            await vm.deleteCliente(cliente.id!);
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
            MaterialPageRoute(builder: (_) => const ClienteFormView()),
          );
          if (context.mounted) {
            context.read<ClientesViewModel>().loadClientes();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
