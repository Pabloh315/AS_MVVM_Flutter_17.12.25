import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/clientes_viewmodel.dart';
import 'viewmodels/productos_viewmodel.dart';
import 'viewmodels/pedidos_viewmodel.dart';
import 'viewmodels/facturas_viewmodel.dart';
import 'views/auth/login_view.dart';

void main() {
  runApp(const NovaMarketApp());
}

class NovaMarketApp extends StatelessWidget {
  const NovaMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => ClientesViewModel()),
        ChangeNotifierProvider(create: (_) => ProductosViewModel()),
        ChangeNotifierProvider(create: (_) => PedidosViewModel()),
        ChangeNotifierProvider(create: (_) => FacturasViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "NovaMarket Pro",
        theme: ThemeData(useMaterial3: true),
        home: const LoginView(),
      ),
    );
  }
}
