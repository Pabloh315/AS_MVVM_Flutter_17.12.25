import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../views/auth/login_view.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../views/clientes/clientes_list_view.dart';
import '../views/productos/productos_list_view.dart';
import '../views/pedidos/pedidos_list_view.dart';
import '../views/facturas/facturas_list_view.dart';
import '../views/dashboard/dashboard_view.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue,
            ),
            child: Text(
              "NovaMarket Pro",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text("Dashboard"),
            onTap: () {
              Navigator.pop(context); // Cerrar drawer
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DashboardView()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text("Clientes"),
            onTap: () {
              Navigator.pop(context); // Cerrar drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ClientesListView()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2),
            title: const Text("Productos"),
            onTap: () {
              Navigator.pop(context); // Cerrar drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProductosListView()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart),
            title: const Text("Pedidos"),
            onTap: () {
              Navigator.pop(context); // Cerrar drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PedidosListView()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text("Facturas"),
            onTap: () {
              Navigator.pop(context); // Cerrar drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FacturasListView()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Salir"),
            onTap: () async {
              Navigator.pop(context); // Cerrar drawer
              // Cerrar sesión
              final authVm = context.read<AuthViewModel>();
              await authVm.logout();
              // Navegar al login
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginView()),
                  (_) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
