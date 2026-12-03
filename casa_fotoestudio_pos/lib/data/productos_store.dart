import 'package:casa_fotoestudio_pos/data/api_service.dart';
import 'package:flutter/foundation.dart';

/// Producto del catálogo que se usa en la sección de Ventas.
///
/// Los datos vienen de la tabla `productos` de MySQL (GET /api/products), así
/// que cada ítem de una venta guarda un `producto_id` real y la base de datos
/// puede descontar el stock con su trigger.
class ProductoCatalogo {
  const ProductoCatalogo({
    required this.id,
    required this.nombre,
    required this.sku,
    this.categoria = '',
    required this.precio,
    required this.stock,
    this.stockMinimo = 0,
    this.imagen = '',
    this.activo = true,
  });

  factory ProductoCatalogo.fromJson(Map<String, dynamic> json) {
    return ProductoCatalogo(
      id: _aEntero(json['id']),
      nombre: (json['nombre'] ?? '').toString(),
      sku: (json['sku'] ?? '').toString(),
      categoria: (json['categoria'] ?? '').toString(),
      precio: _aDecimal(json['precio']),
      stock: _aEntero(json['stock']),
      stockMinimo: _aEntero(json['stock_minimo']),
      imagen: (json['imagen'] ?? '').toString(),
      activo: _aEntero(json['activo'], porDefecto: 1) == 1,
    );
  }

  final int id;
  final String nombre;
  final String sku;
  final String categoria;
  final double precio;
  final int stock;

  /// Stock mínimo antes de considerarse "stock bajo" (columna `stock_minimo`).
  final int stockMinimo;

  /// Nombre del archivo en `assets/images/` (columna `imagen` de MySQL).
  final String imagen;

  /// `productos.activo` (los inactivos no se muestran en el catálogo).
  final bool activo;

  /// Sin stock: no se puede agregar a la venta.
  bool get agotado => stock <= 0;

  /// Tiene stock, pero por debajo del mínimo.
  bool get stockBajo => stock > 0 && stock <= stockMinimo;

  /// Texto del estado (misma lógica que la vista `v_productos_stock_bajo`).
  String get estadoTexto {
    if (agotado) return 'Agotado';
    if (stockBajo) return 'Stock bajo';
    return 'Disponible';
  }

  /// Ruta del asset de la imagen (o `null` si el producto no tiene).
  String? get rutaImagen {
    final String archivo = imagen.trim();
    if (archivo.isEmpty) return null;
    return archivo.startsWith('assets/') ? archivo : 'assets/images/$archivo';
  }

  ProductoCatalogo copyWith({double? precio, int? stock}) {
    return ProductoCatalogo(
      id: id,
      nombre: nombre,
      sku: sku,
      categoria: categoria,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      stockMinimo: stockMinimo,
      imagen: imagen,
      activo: activo,
    );
  }

  /// "Tipos" que se ofrecen en el formulario de venta según el producto.
  /// (La tabla `productos` no guarda variantes, así que se derivan del nombre
  /// y se archivan en `detalle_venta.tipo_producto`).
  List<String> get tipos {
    final String n = nombre.toLowerCase();
    if (n.contains('impres') || n.contains('fotocopia')) {
      return const ['Láser', 'Inyección'];
    }
    if (n.contains('anillado')) {
      return const ['100 Hojas', '50 Hojas', '200 Hojas'];
    }
    if (n.contains('empastado')) {
      return const ['Carta', 'Oficio'];
    }
    return const ['Estándar'];
  }
}

double _aDecimal(dynamic valor) {
  if (valor is num) return valor.toDouble();
  return double.tryParse('${valor ?? ''}'.replaceAll(',', '.')) ?? 0;
}

int _aEntero(dynamic valor, {int porDefecto = 0}) {
  if (valor is num) return valor.toInt();
  return int.tryParse('${valor ?? ''}') ?? porDefecto;
}

/// Catálogo de productos en memoria (una sola descarga por sesión).
class ProductosStore extends ChangeNotifier {
  ProductosStore._();

  static final ProductosStore instance = ProductosStore._();

  List<ProductoCatalogo> _productos = const <ProductoCatalogo>[];
  bool _cargando = false;
  bool _cargado = false;
  String? _error;

  List<ProductoCatalogo> get productos => List.unmodifiable(_productos);
  bool get cargando => _cargando;
  bool get cargado => _cargado;
  String? get error => _error;

  /// Busca por nombre, SKU o categoría.
  List<ProductoCatalogo> buscar(String consulta) {
    final String q = consulta.trim().toLowerCase();
    if (q.isEmpty) return const <ProductoCatalogo>[];
    return _productos
        .where(
          (p) =>
              p.nombre.toLowerCase().contains(q) ||
              p.sku.toLowerCase().contains(q) ||
              p.categoria.toLowerCase().contains(q),
        )
        .toList();
  }

  ProductoCatalogo? porId(int id) {
    for (final ProductoCatalogo p in _productos) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Categorías distintas del catálogo (para los filtros de la sección).
  List<String> get categorias {
    final Set<String> nombres = <String>{};
    for (final ProductoCatalogo p in _productos) {
      if (p.categoria.trim().isNotEmpty) nombres.add(p.categoria.trim());
    }
    final List<String> lista = nombres.toList()..sort();
    return lista;
  }

  /// Descarga el catálogo desde la base de datos.
  Future<void> cargar({bool forzar = false}) async {
    if (_cargando) return;
    if (_cargado && !forzar) return;

    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final Map<String, dynamic> data = await get('/products');
      final List<dynamic> lista =
          (data['products'] as List<dynamic>?) ?? const <dynamic>[];
      _productos = lista
          .whereType<Map<String, dynamic>>()
          .map(ProductoCatalogo.fromJson)
          .toList();
      _cargado = true;
    } catch (e) {
      _error = mensajeDeError(e);
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// Limpia el mensaje de error (al reintentar).
  void limpiarError() {
    _error = null;
    notifyListeners();
  }

  /// Registra el ingreso de unidades al stock (PATCH /api/products/:id/stock).
  ///
  /// Actualiza la columna `productos.stock` en MySQL y refleja el nuevo valor
  /// en el catálogo local, así la tarjeta se actualiza al instante.
  Future<int> agregarStock(
    int productoId,
    int cantidad, {
    String? motivo,
  }) async {
    if (cantidad <= 0) {
      throw Exception('La cantidad debe ser mayor a cero');
    }

    final Map<String, dynamic> data = await patch(
      '/products/$productoId/stock',
      body: <String, dynamic>{
        'quantity': cantidad,
        'reason': motivo,
      },
    );

    final int nuevoStock = _aEntero(data['newStock']);
    _productos = _productos
        .map(
          (p) => p.id == productoId ? p.copyWith(stock: nuevoStock) : p,
        )
        .toList();
    notifyListeners();

    return nuevoStock;
  }

  /// Deja el catálogo listo para mostrar un error amigable.
  static String mensajeDeError(Object error) {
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
  void sembrarParaPruebas(List<ProductoCatalogo> lista) {
    _productos = List<ProductoCatalogo>.of(lista);
    _cargado = true;
    _cargando = false;
    _error = null;
    notifyListeners();
  }

  @visibleForTesting
  void limpiarParaPruebas() {
    _productos = const <ProductoCatalogo>[];
    _cargado = false;
    _cargando = false;
    _error = null;
    notifyListeners();
  }
}
