/// Rutas (URLs) de la aplicación.
///
/// Se usan tanto en el router como en la barra lateral, para no repetir
/// cadenas de texto por el código.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String historial = '/historial';
  static const String inventarioStock = '/inventario/stock';
  static const String inventarioProductos = '/inventario/productos';
  static const String ventas = '/ventas';
  static const String asistencias = '/asistencias';
  static const String adelantos = '/adelantos';
  static const String cuadrarCaja = '/cuadrar-caja';
  static const String gastosCaja = '/gastos-caja';

  /// Título que muestra la barra superior para cada ruta.
  static const Map<String, String> _titles = {
    dashboard: 'Dashboard',
    historial: 'Historial',
    inventarioStock: 'Stock',
    inventarioProductos: 'Productos',
    ventas: 'Ventas',
    asistencias: 'Asistencias',
    adelantos: 'Adelantos',
    cuadrarCaja: 'Cuadrar caja',
    gastosCaja: 'Gastos de caja',
  };

  /// Devuelve el título de la sección según su ruta.
  static String titleFor(String path) =>
      _titles[path] ?? 'Casa del Foto Estudio';
}
