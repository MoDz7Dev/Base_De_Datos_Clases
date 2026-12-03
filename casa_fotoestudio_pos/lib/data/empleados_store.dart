import 'package:flutter/foundation.dart';
import 'package:casa_fotoestudio_pos/data/api_service.dart';

/// Usuario del sistema (datos de prueba; luego vendrán del backend).
class Usuario {
  const Usuario({
    required this.usuario,
    required this.password,
    required this.nombre,
    required this.rol,
    required this.codigo,
  });

  final String usuario;
  final String password;
  final String nombre;
  final String rol;

  /// Código de 4 dígitos que identifica al empleado en las ventas.
  final String codigo;
}

/// Usuarios de prueba (todos con contraseña `1234`).
const List<Usuario> kUsuarios = [
  Usuario(
    usuario: 'admin',
    password: '1234',
    nombre: 'Javier Arancibia',
    rol: 'Administrador',
    codigo: '1001',
  ),
  Usuario(
    usuario: 'jperez',
    password: '1234',
    nombre: 'Juan Pérez',
    rol: 'Vendedor',
    codigo: '1002',
  ),
  Usuario(
    usuario: 'mrodriguez',
    password: '1234',
    nombre: 'María Rodríguez',
    rol: 'Cajera',
    codigo: '1003',
  ),
];

/// Busca un usuario por su nombre de usuario (o `null`).
Usuario? buscarUsuario(String usuario) {
  final String u = usuario.trim().toLowerCase();
  for (final Usuario x in kUsuarios) {
    if (x.usuario.toLowerCase() == u) return x;
  }
  return null;
}

/// Valida usuario + contraseña. Devuelve el usuario o `null`.
Usuario? validarCredenciales(String usuario, String password) {
  final Usuario? u = buscarUsuario(usuario);
  if (u != null && u.password == password) return u;
  return null;
}

/// Devuelve el usuario para el login. Si no está en la lista, se crea al vuelo
/// (así cualquier usuario puede iniciar sesión en esta etapa sin backend).
Usuario usuarioParaLogin(String usuario, String password) {
  final Usuario? u = validarCredenciales(usuario, password);
  if (u != null) return u;

  final String limpio = usuario.trim();
  final String nombre = limpio.isEmpty
      ? 'Usuario'
      : limpio[0].toUpperCase() + limpio.substring(1);

  return Usuario(
    usuario: limpio,
    password: password,
    nombre: nombre,
    rol: 'Vendedor',
    codigo: '1000',
  );
}

/// Respuesta de login desde la API
class LoginResponse {
  LoginResponse({required this.success, required this.user});

  final bool success;
  final Map<String, dynamic> user;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] as bool,
      user: json['user'] as Map<String, dynamic>,
    );
  }
}

/// Empleado con la sesión abierta (activo).
class Empleado {
  Empleado({
    required this.usuario,
    required this.nombre,
    required this.rol,
    required this.codigo,
    required this.entrada,
    this.generadoHoy = 0,
  });

  final String usuario;
  final String nombre;
  final String rol;
  final String codigo;
  final DateTime entrada;

  /// Lo que lleva vendido hoy (se irá llenando con las ventas).
  double generadoHoy;

  String get inicial =>
      nombre.trim().isEmpty ? '?' : nombre.trim()[0].toUpperCase();
}

/// Guarda en memoria quién está activo.
///
/// (Cuando esté el backend, esto se guardará en la tabla `asistencias`.)
class EmpleadosStore extends ChangeNotifier {
  EmpleadosStore._();

  static final EmpleadosStore instance = EmpleadosStore._();

  final List<Empleado> _activos = [];

  List<Empleado> get activos => List.unmodifiable(_activos);

  bool estaActivo(String usuario) {
    final String u = usuario.trim().toLowerCase();
    return _activos.any((e) => e.usuario.toLowerCase() == u);
  }

  Empleado? porUsuario(String usuario) {
    final String u = usuario.trim().toLowerCase();
    for (final Empleado e in _activos) {
      if (e.usuario.toLowerCase() == u) return e;
    }
    return null;
  }

  /// Busca al empleado activo por su código de 4 dígitos.
  Empleado? porCodigo(String codigo) {
    final String c = codigo.trim();
    if (c.isEmpty) return null;
    for (final Empleado e in _activos) {
      if (e.codigo == c) return e;
    }
    return null;
  }

  /// Autentica un usuario contra la API.
  /// Si la API no está disponible, usa validación local como fallback.
  Future<LoginResponse?> loginApi(String usuario, String password) async {
    try {
      final data = await post('/auth/login', body: {
        'usuario': usuario,
        'password': password,
      });
      return LoginResponse.fromJson(data);
    } catch (e) {
      debugPrint('Error en login API: $e');
      return null;
    }
  }

  /// Marca la entrada en la API y en memoria local.
  Future<bool> marcarEntradaApi(Usuario u) async {
    try {
      await post('/attendance/clock-in', body: {
        'usuario_id': 1,
        'usuario_nombre': u.nombre,
        'usuario_rol': u.rol,
        'codigo_empleado': u.codigo,
      });
    } catch (e) {
      debugPrint('Error marcando entrada en API: $e');
    }
    return marcarEntrada(u);
  }

  /// Marca la entrada. Devuelve `false` si ya estaba activo.
  bool marcarEntrada(Usuario u) {
    if (estaActivo(u.usuario)) return false;
    _activos.add(
      Empleado(
        usuario: u.usuario,
        nombre: u.nombre,
        rol: u.rol,
        codigo: u.codigo,
        entrada: DateTime.now(),
      ),
    );
    notifyListeners();
    return true;
  }

  /// Marca la salida. Devuelve `false` si no estaba activo.
  bool marcarSalida(String usuario) {
    final String u = usuario.trim().toLowerCase();
    final int antes = _activos.length;
    _activos.removeWhere((e) => e.usuario.toLowerCase() == u);
    if (_activos.length != antes) {
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Suma una venta a lo generado hoy por un empleado.
  void sumarVenta(String usuario, double monto) {
    final Empleado? e = porUsuario(usuario);
    if (e != null) {
      e.generadoHoy += monto;
      notifyListeners();
    }
  }

  /// Vacía la lista (se usa en los tests).
  void limpiar() {
    _activos.clear();
    notifyListeners();
  }
}
