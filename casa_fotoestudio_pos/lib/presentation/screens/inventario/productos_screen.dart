import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/productos_store.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/agregar_stock_dialog.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/producto_card.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/producto_detalle_dialog.dart';
import 'package:flutter/material.dart';

/// Sección Inventario → Productos.
///
/// Catálogo en tarjetas conectado a la tabla `productos` de MySQL:
/// - **Chips** para filtrar por categoría (como en la referencia).
/// - **Agregar** (verde): registra unidades que ingresan al stock.
/// - **Detalles** (naranja): ficha completa del producto.
class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key, this.autoCargar = true});

  /// En los tests se apaga para no hacer peticiones HTTP.
  final bool autoCargar;

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  static const String _todo = 'Todo';

  final TextEditingController _busquedaCtrl = TextEditingController();
  String _categoria = _todo;

  @override
  void initState() {
    super.initState();
    if (widget.autoCargar) {
      ProductosStore.instance.cargar(forzar: true);
    }
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  // ── Filtros ─────────────────────────────────────────────────────────
  List<ProductoCatalogo> _filtrados(ProductosStore store) {
    final String q = _busquedaCtrl.text.trim().toLowerCase();
    final List<String> categorias = store.categorias;
    final String categoria =
        (_categoria == _todo || categorias.contains(_categoria))
            ? _categoria
            : _todo;

    return store.productos.where((p) {
      if (!p.activo) return false;
      if (categoria != _todo && p.categoria != categoria) return false;
      if (q.isEmpty) return true;
      return p.nombre.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          p.categoria.toLowerCase().contains(q);
    }).toList();
  }

  IconData _iconoCategoria(String categoria) {
    final String c = categoria.toLowerCase();
    if (c == 'todo') return Icons.grid_view_rounded;
    if (c.contains('papeler')) return Icons.description_outlined;
    if (c.contains('útil') || c.contains('util')) return Icons.edit_outlined;
    if (c.contains('impres')) return Icons.print_outlined;
    if (c.contains('fotocop')) return Icons.content_copy_outlined;
    return Icons.category_outlined;
  }

  // ── Acciones ────────────────────────────────────────────────────────
  Future<void> _agregarStock(ProductoCatalogo producto) async {
    final ResultadoStock? resultado = await showDialog<ResultadoStock>(
      context: context,
      builder: (_) => AgregarStockDialog(producto: producto),
    );

    if (!mounted || resultado == null) return;

    _snack(
      'Se registraron ${resultado.cantidad} unidades de ${producto.nombre}. '
      'Stock actual: ${resultado.nuevoStock}',
    );
  }

  Future<void> _detalles(ProductoCatalogo producto) async {
    final bool? quiereAgregar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => ProductoDetalleDialog(
        producto: producto,
        onAgregar: () => Navigator.pop(dialogContext, true),
      ),
    );

    if (!mounted || quiereAgregar != true) return;
    await _agregarStock(producto);
  }

  void _snack(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  // ── Pantalla ────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: ListenableBuilder(
        listenable: ProductosStore.instance,
        builder: (context, _) {
          final ProductosStore store = ProductosStore.instance;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _encabezado(store),
              const SizedBox(height: 16),
              _filtros(store),
              const SizedBox(height: 16),
              Expanded(child: _contenido(store)),
            ],
          );
        },
      ),
    );
  }

  // ── Encabezado: título + buscador + actualizar ──────────────────────
  Widget _encabezado(ProductosStore store) {
    final int visibles = _filtrados(store).length;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Productos',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: kTextPrimary,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Catálogo conectado a la base de datos',
              style: TextStyle(fontSize: 13, color: kTextSecondary),
            ),
          ],
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(width: 260, height: 42, child: _campoBusqueda()),
            _botonActualizar(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: kPrimaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                visibles == 1 ? '1 producto' : '$visibles productos',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: kPrimaryColor,
                ),
              ),
            ),
            if (store.cargando)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: kPrimaryColor,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _campoBusqueda() {
    return TextField(
      controller: _busquedaCtrl,
      onChanged: (_) => setState(() {}),
      cursorColor: kPrimaryColor,
      style: const TextStyle(fontSize: 13, color: kTextPrimary),
      decoration: InputDecoration(
        hintText: 'Buscar producto o SKU',
        hintStyle: const TextStyle(fontSize: 13, color: kTextSecondary),
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 18,
          color: kTextSecondary,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 38,
          minHeight: 38,
        ),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: kBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: kPrimaryColor, width: 1.4),
        ),
      ),
    );
  }

  Widget _botonActualizar() {
    return InkWell(
      onTap: () => ProductosStore.instance.cargar(forzar: true),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: kBorderColor),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.refresh_rounded, size: 17, color: kTextSecondary),
            SizedBox(width: 6),
            Text(
              'Actualizar',
              style: TextStyle(fontSize: 12.5, color: kTextPrimary),
            ),
          ],
        ),
      ),
    );
  }

  // ── Chips de categorías ─────────────────────────────────────────────
  Widget _filtros(ProductosStore store) {
    final List<String> categorias = <String>[_todo, ...store.categorias];
    final String seleccionada =
        categorias.contains(_categoria) ? _categoria : _todo;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categorias.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final String categoria = categorias[i];
          return _chip(categoria, seleccionada == categoria);
        },
      ),
    );
  }

  Widget _chip(String categoria, bool seleccionado) {
    return InkWell(
      onTap: () => setState(() => _categoria = categoria),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: seleccionado ? kPrimaryColor : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: seleccionado ? kPrimaryColor : kBorderColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _iconoCategoria(categoria),
              size: 16,
              color: seleccionado ? Colors.white : kTextSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              categoria,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: seleccionado ? Colors.white : kTextPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Catálogo (tarjetas) ─────────────────────────────────────────────
  Widget _contenido(ProductosStore store) {
    if (store.cargando && store.productos.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: kPrimaryColor),
      );
    }

    if (store.error != null && store.productos.isEmpty) {
      return _mensajeError(store.error!);
    }

    final List<ProductoCatalogo> visibles = _filtrados(store);
    if (visibles.isEmpty) return _vacio();

    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 235,
        mainAxisExtent: 290,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemCount: visibles.length,
      itemBuilder: (context, i) {
        final ProductoCatalogo producto = visibles[i];
        return ProductoCard(
          producto: producto,
          onAgregar: () => _agregarStock(producto),
          onDetalles: () => _detalles(producto),
        );
      },
    );
  }

  Widget _vacio() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 44,
              color: kTextSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'No hay productos para mostrar',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: kTextPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Prueba con otra categoría o cambia la búsqueda',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: kTextSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mensajeError(String mensaje) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 44,
              color: Color(0xFFE5484D),
            ),
            const SizedBox(height: 12),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: () => ProductosStore.instance.cargar(forzar: true),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

