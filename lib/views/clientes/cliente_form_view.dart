import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/clientes_viewmodel.dart';
import '../../models/cliente.dart';

class ClienteFormView extends StatefulWidget {
  final Cliente? cliente;

  const ClienteFormView({super.key, this.cliente});

  @override
  State<ClienteFormView> createState() => _ClienteFormViewState();
}

class _ClienteFormViewState extends State<ClienteFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _direccionCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.cliente != null) {
      _nombreCtrl.text = widget.cliente!.nombre;
      _emailCtrl.text = widget.cliente!.email ?? '';
      _telefonoCtrl.text = widget.cliente!.telefono ?? '';
      _direccionCtrl.text = widget.cliente!.direccion ?? '';
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    _telefonoCtrl.dispose();
    _direccionCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<ClientesViewModel>();
    final cliente = Cliente(
      id: widget.cliente?.id,
      nombre: _nombreCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      telefono: _telefonoCtrl.text.trim().isEmpty ? null : _telefonoCtrl.text.trim(),
      direccion: _direccionCtrl.text.trim().isEmpty ? null : _direccionCtrl.text.trim(),
    );

    final success = widget.cliente == null
        ? await vm.createCliente(cliente)
        : await vm.updateCliente(cliente);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.cliente == null
              ? "Cliente creado exitosamente"
              : "Cliente actualizado exitosamente"),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.error ?? "Error al guardar cliente"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClientesViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cliente == null ? "Nuevo Cliente" : "Editar Cliente"),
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
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                enabled: !vm.loading,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telefonoCtrl,
                decoration: const InputDecoration(
                  labelText: "Teléfono",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                enabled: !vm.loading,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _direccionCtrl,
                decoration: const InputDecoration(
                  labelText: "Dirección",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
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

