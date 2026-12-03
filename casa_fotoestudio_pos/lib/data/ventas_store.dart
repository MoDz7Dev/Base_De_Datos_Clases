import 'package:casa_fotoestudio_pos/data/api_service.dart';
import 'package:flutter/foundation.dart';

// ── Utilidades de parseo (MySQL devuelve DECIMAL como texto) ──────────────

double _aDecimal(dynamic valor) {
  if (valor is num) return valor.toDouble();
  return double.tryParse('${valor ?? ''}'.replaceAll(',', '.')) ?? 0;
}

int _aEntero(dynamic valor) {
  if (valor is num) return valor.toInt();
  return int.tryParse('${valor ?? ''}') ?? 0;
}

DateTime _aFecha(dynamic valor) {
  final DateTime? fecha = DateTime.tryParse('${valor ?? ''}');
  return (fecha ?? DateTime.now()).toLocal();
}

String? _aTexto(dynamic valor) {
  final String texto = (valor ?? '').toString().trim();
  return texto.isEmpty ? null : texto;
}

String _dosDigitos(int valor) => valor.toString().padLeft(2, '0');

/// Fecha corta `dd/MM/yyyy`.
String formatearFechaCorta(DateTime fecha) =>
    '${_dosDigitos(fecha.day)}/${_dosDigitos(fecha.month)}/${fecha.year}';

/// Hora en formato 24 h `HH:mm`.
String formatearHora(DateTime fecha) =>
    '${_dosDigitos(fecha.hour)}:${_dosDigitos(fecha.minute)}';

// ── Modelos ───────────────────────────────────────────────────────────────

/// Una venta tal como se muestra en el historial (cabecera + totales).
class VentaResumen {
  const VentaResumen({
    required this.id,
    required this.numeroVenta,
    required this.fecha,
    required this.vendedor,
    this.cliente,
    required this.subtotal,
    required this.impuesto,
    required this.total,
    required this.estado,
    this.metodoPago,
    this.totalProductos = 0,
    this.totalCantidad = 0,
  });

  factory VentaResumen.fromJson(
    Map<String, dynamic> json, {
    int? totalProductos,
    int? totalCantidad,
  }) {
    return VentaResumen(
      id: _aEntero(json['id']),
      numeroVenta: (json['numero_venta'] ?? '').toString(),
      fecha: _aFecha(json['fecha_venta']),
      vendedor: (json['vendedor_nombre'] ?? '').toString(),
      cliente: _aTexto(json['cliente']),
      subtotal: _aDecimal(json['subtotal']),
      impuesto: _aDecimal(json['impuesto']),
      total: _aDecimal(json['total']),
      estado: (json['estado'] ?? 'Completada').toString(),
      metodoPago: _aTexto(json['metodo_pago']),
      totalProductos: totalProductos ?? _aEntero(json['total_productos']),
      totalCantidad: totalCantidad ?? _aEntero(json['total_cantidad']),
    );
  }

  final int id;
  final String numeroVenta;
  final DateTime fecha;
  final String vendedor;
  final String? cliente;
  final double subtotal;
  final double impuesto;
  final double total;
  final String estado;
  final String? metodoPago;
  final int totalProductos;
  final int totalCantidad;

  String get fechaCorta => formatearFechaCorta(fecha);
  String get hora => formatearHora(fecha);
  String get clienteTexto => cliente ?? 'Sin nombre';

  bool get anulada => estado == 'Anulada';
  bool get pendiente => estado == 'Pendiente';
}

/// Un producto dentro del detalle de una venta (`detalle_venta`).
class ItemVentaDetalle {
  const ItemVentaDetalle({
    required this.id,
    required this.productoId,
    required this.nombre,
    required this.sku,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
    this.tipo,
    this.extras = const <String>[],
  });

  factory ItemVentaDetalle.fromJson(Map<String, dynamic> json) {
    final dynamic extrasJson = json['extras'];
    final List<String> extras = extrasJson is List
        ? extrasJson.map((e) => e.toString()).toList()
        : const <String>[];

    return ItemVentaDetalle(
      id: _aEntero(json['id']),
      productoId: _aEntero(json['producto_id']),
      nombre: (json['producto_nombre'] ?? '').toString(),
      sku: (json['producto_sku'] ?? '').toString(),
      cantidad: _aEntero(json['cantidad']),
      precioUnitario: _aDecimal(json['precio_unitario']),
      subtotal: _aDecimal(json['subtotal']),
      tipo: _aTexto(json['tipo_producto']),
      extras: extras,
    );
  }

  final int id;
  final int productoId;
  final String nombre;
  final String sku;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;
  final String? tipo;
  final List<String> extras;
}

/// Venta completa (cabecera + ítems) para el formulario de detalle.
class VentaDetalle {
  const VentaDetalle({
    required this.venta,
    required this.items,
    this.observaciones,
    this.vendedorRol,
    this.vendedorCodigo,
  });

  factory VentaDetalle.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> sale =
        (json['sale'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final List<dynamic> itemsJson =
        (json['items'] as List<dynamic>?) ?? const <dynamic>[];
    final List<ItemVentaDetalle> items = itemsJson
        .whereType<Map<String, dynamic>>()
        .map(ItemVentaDetalle.fromJson)
        .toList();

    return VentaDetalle(
      venta: VentaResumen.fromJson(
        sale,
        totalProductos: items.length,
        totalCantidad: items.fold<int>(0, (suma, i) => suma + i.cantidad),
      ),
      items: items,
      observaciones: _aTexto(sale['observaciones']),
      vendedorRol: _aTexto(sale['vendedor_rol']),
      vendedorCodigo: _aTexto(sale['vendedor_codigo']),
    );
  }

  final VentaResumen venta;
  final List<ItemVentaDetalle> items;
  final String? observaciones;
  final String? vendedorRol;
  final String? vendedorCodigo;
}

/// Ítem que se envía al backend al registrar una venta.
class VentaItemInput {
  const VentaItemInput({
    required this.productoId,
    required this.cantidad,
    required this.precioUnitario,
    this.tipo,
    this.extras = const <String>[],
  });

  final int productoId;
  final int cantidad;
  final double precioUnitario;
  final String? tipo;
  final List<String> extras;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'producto_id': productoId,
        'cantidad': cantidad,
        'precio_unitario': precioUnitario,
        'tipo_producto': tipo,
        'extras': extras,
      };
}


/// Historial de ventas de la base de datos (tabla `ventas`).
///
/// `NuevaVentaPanel` lo usa para registrar la venta (POST /api/sales) y la
/// pantalla de Historial para listarla y abrir el detalle.
class VentasStore extends ChangeNotifier {
  VentasStore._();

  static final VentasStore instance = VentasStore._();

  List<VentaResumen> _ventas = <VentaResumen>[];
  bool _cargando = false;
  bool _cargado = false;
  String? _error;

  /// Ventas de la más reciente a la más antigua.
  List<VentaResumen> get ventas => List.unmodifiable(_ventas);
  bool get cargando => _cargando;
  bool get cargado => _cargado;
  String? get error => _error;

  /// Descarga el historial (GET /api/sales).
  Future<void> cargar({bool forzar = false}) async {
    if (_cargando) return;
    if (_cargado && !forzar) return;

    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final Map<String, dynamic> data = await get('/sales?limit=200');
      final List<dynamic> lista =
          (data['sales'] as List<dynamic>?) ?? const <dynamic>[];
      _ventas = lista
          .whereType<Map<String, dynamic>>()
          .map(VentaResumen.fromJson)
          .toList();
      _cargado = true;
    } catch (e) {
      _error = mensajeError(e);
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// Detalle completo de una venta (GET /api/sales/:id).
  Future<VentaDetalle> detalle(int ventaId) async {
    final Map<String, dynamic> data = await get('/sales/$ventaId');
    return VentaDetalle.fromJson(data);
  }

  /// Siguiente número de venta que asignará la base de datos.
  Future<String?> siguienteNumero() async {
    try {
      final Map<String, dynamic> data = await get('/sales/next-number');
      return data['numero_venta'] as String?;
    } catch (_) {
      return null;
    }
  }

  /// Registra la venta en MySQL (POST /api/sales).
  ///
  /// El backend valida el stock, toma el nombre/SKU real del producto, resuelve
  /// al vendedor por su código de 4 dígitos y devuelve la venta creada.
  Future<VentaResumen> registrar({
    required String vendedorCodigo,
    required List<VentaItemInput> items,
    String? numeroVenta,
    String? cliente,
    String? metodoPago,
    String? observaciones,
    String estado = 'Completada',
    double impuesto = 0,
  }) async {
    final Map<String, dynamic> data = await post(
      '/sales',
      body: <String, dynamic>{
        'numero_venta': numeroVenta,
        'vendedor_codigo': vendedorCodigo,
        'cliente': cliente,
        'impuesto': impuesto,
        'metodo_pago': metodoPago,
        'observaciones': observaciones,
        'estado': estado,
        'items': items.map((i) => i.toJson()).toList(),
      },
    );

    final Map<String, dynamic> sale =
        (data['sale'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final VentaResumen venta = VentaResumen.fromJson(sale);

    // Queda arriba del historial sin esperar a recargar la lista.
    _ventas = <VentaResumen>[
      venta,
      ..._ventas.where((v) => v.id != venta.id),
    ];
    _cargado = true;
    notifyListeners();

    return venta;
  }

  /// Mensaje corto para mostrar al usuario.
  static String mensajeError(Object error) {
    final String texto = error.toString().replaceFirst('Exception: ', '');
    if (texto.contains('Connection refused') ||
        texto.contains('ClientException') ||
        texto.contains('Failed host lookup')) {
      return 'No se pudo conectar con el servidor (¿está encendido el backend?)';
    }
    return texto;
  }

  // ── Solo para tests ───────────────────────────────────────────────────
  @visibleForTesting
  void sembrarParaPruebas(List<VentaResumen> lista) {
    _ventas = List<VentaResumen>.of(lista);
    _cargado = true;
    _cargando = false;
    _error = null;
    notifyListeners();
  }

  @visibleForTesting
  void limpiarParaPruebas() {
    _ventas = <VentaResumen>[];
    _cargado = false;
    _cargando = false;
    _error = null;
    notifyListeners();
  }
}

