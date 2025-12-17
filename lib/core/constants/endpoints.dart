class Endpoints {
  // Endpoint de autenticación
  // Si este endpoint no funciona, el AuthRepository intentará alternativas automáticamente
  static const login = "/auth/login";
  
  // Endpoints alternativos para login (usados como fallback)
  static const List<String> loginAlternatives = [
    "/login",
    "/api/auth/login",
    "/api/login",
    "/auth/signin",
  ];

  // Endpoints de recursos
  static const clientes = "/clientes";
  static const productos = "/productos";
  static const pedidos = "/pedidos";
  static const facturas = "/facturas";
}
