import 'package:flutter/foundation.dart';

/// Un cuadre de caja ya registrado: quién lo hizo y cuánto contó.
class CuadreCaja {
  const CuadreCaja({
    required this.fecha,
    required this.usuario,
    required this.empleado,
    required this.rol,
    required this.codigo,
    required this.totalMonedas,
    required this.totalBilletes,
  });

  final DateTime fecha;
  final String usuario;
  final String empleado;
  final String rol;

  /// Código de 4 dígitos del empleado que cuadró la caja.
  final String codigo;

  final double totalMonedas;
  final double totalBilletes;

  /// Efectivo contado (monedas + billetes).
  double get total => totalMonedas + totalBilletes;

  /// Hora del cuadre en formato 24 h (`HH:mm`).
  String get hora =>
      '${fecha.hour.toString().padLeft(2, '0')}:'
      '${fecha.minute.toString().padLeft(2, '0')}';

  /// Fecha corta (`dd/MM/yyyy`).
  String get fechaCorta =>
      '${fecha.day.toString().padLeft(2, '0')}/'
      '${fecha.month.toString().padLeft(2, '0')}/'
      '${fecha.year}';
}

/// Guarda en memoria el historial de cuadres de caja.
///
/// (Cuando esté el backend, esto se guardará en su propia tabla.)
class CuadresCajaStore extends ChangeNotifier {
  CuadresCajaStore._() {
    _sembrarEjemplos();
  }

  static final CuadresCajaStore instance = CuadresCajaStore._();

  final List<CuadreCaja> _cuadres = [];

  /// Historial de cuadres, del MÁS RECIENTE al más antiguo.
  List<CuadreCaja> get historial => List.unmodifiable(_cuadres);

  /// Registra un cuadre: queda arriba del historial.
  void registrar(CuadreCaja cuadre) {
    _cuadres.insert(0, cuadre);
    notifyListeners();
  }

  /// Vacía el historial (se usa en los tests).
  void limpiar() {
    _cuadres.clear();
    notifyListeners();
  }

  /// Datos de prueba (mientras no exista el backend).
  void _sembrarEjemplos() {
    final DateTime ahora = DateTime.now();
    _cuadres.addAll([
      CuadreCaja(
        fecha: ahora.subtract(const Duration(hours: 2, minutes: 35)),
        usuario: 'jperez',
        empleado: 'Juan Pérez',
        rol: 'Vendedor',
        codigo: '1002',
        totalMonedas: 29.90,
        totalBilletes: 550.00,
      ),
      CuadreCaja(
        fecha: ahora.subtract(const Duration(hours: 5, minutes: 10)),
        usuario: 'mrodriguez',
        empleado: 'María Rodríguez',
        rol: 'Cajera',
        codigo: '1003',
        totalMonedas: 12.50,
        totalBilletes: 780.00,
      ),
      CuadreCaja(
        fecha: ahora.subtract(const Duration(hours: 26, minutes: 5)),
        usuario: 'admin',
        empleado: 'Javier Arancibia',
        rol: 'Administrador',
        codigo: '1001',
        totalMonedas: 45.30,
        totalBilletes: 320.00,
      ),
    ]);
  }
}
