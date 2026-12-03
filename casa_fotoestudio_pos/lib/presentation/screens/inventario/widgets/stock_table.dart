import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_summary.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_widgets.dart';
import 'package:flutter/material.dart';

/// Tarjeta con los filtros + la tabla de stock + la paginación.
class StockTableCard extends StatefulWidget {
  const StockTableCard({super.key, required this.productos});

  final List<StockProducto> productos;

  @override
  State<StockTableCard> createState() => _StockTableCardState();
}

class _StockTableCardState extends State<StockTableCard> {
  /// Anchos de cada columna de la tabla.
  static const List<double> _w = [44, 230, 110, 100, 90, 80, 150, 100, 70];
  static const List<String> _titulos = [
    '',
    'Producto',
    'Categoría',
    'SKU',
    'Ingreso',
    'Stock',
    'Estado',
    'Precio',
    '',
  ];

  final TextEditingController _busquedaCtrl = TextEditingController();

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  List<StockProducto> get _filtrados {
    final q = _busquedaCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return widget.productos;
    return widget.productos
        .where(
          (p) =>
              p.nombre.toLowerCase().contains(q) ||
              p.sku.toLowerCase().contains(q) ||
              p.categoria.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = _filtrados;

    return Container(
      decoration: stockCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.all(20), child: _filtros()),
          const Divider(height: 1, thickness: 1, color: kBorderColor),
          _tabla(filtrados),
          const Divider(height: 1, thickness: 1, color: kBorderColor),
          Padding(
            padding: const EdgeInsets.all(20),
            child: _paginacion(filtrados.length),
          ),
        ],
      ),
    );
  }

  // ── Barra de filtros ───────────────────────────────────────────────
  Widget _filtros() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(width: 240, child: _campoBusqueda()),
        _cajaFiltro('12 Sep - 28 Oct 2026', Icons.calendar_today_outlined, 200),
        _cajaFiltro('Estado de monto', null, 170),
        _cajaFiltro('Estado', null, 130),
        _cajaFiltro('Filtro', Icons.filter_list_rounded, 110),
      ],
    );
  }

  Widget _campoBusqueda() {
    return SizedBox(
      height: 42,
      child: TextField(
        controller: _busquedaCtrl,
        onChanged: (_) => setState(() {}),
        cursorColor: kPrimaryColor,
        style: const TextStyle(fontSize: 13, color: kTextPrimary),
        decoration: InputDecoration(
          hintText: 'Buscar',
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
      ),
    );
  }

  Widget _cajaFiltro(String texto, IconData? icono, double ancho) {
    return SizedBox(
      width: ancho,
      height: 42,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: kBorderColor),
        ),
        child: Row(
          children: [
            if (icono != null) ...[
              Icon(icono, size: 16, color: kTextSecondary),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                texto,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: kTextPrimary),
              ),
            ),
            const Icon(
              Icons.expand_more_rounded,
              size: 18,
              color: kTextSecondary,
            ),
          ],
        ),
      ),
    );
  }

  // ── Tabla (ocupa todo el ancho) ────────────────────────────────────
  Widget _tabla(List<StockProducto> lista) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _encabezadoTabla(),
        if (lista.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Text(
              'No se encontraron productos',
              style: TextStyle(fontSize: 13, color: kTextSecondary),
            ),
          )
        else
          for (final p in lista) _filaProducto(p),
      ],
    );
  }

  Widget _encabezadoTabla() {
    return Container(
      color: const Color(0xFFF8F9FA),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          for (int i = 0; i < _w.length; i++)
            if (i == 1)
              Expanded(
                child: _titulos[i].isEmpty
                    ? const SizedBox()
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _titulos[i],
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: kTextSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              )
            else
              SizedBox(
                width: _w[i],
                child: _titulos[i].isEmpty
                  ? (i == 0
                        ? const Center(child: _CheckFalso())
                        : const SizedBox())
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _titulos[i],
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: kTextSecondary,
                              ),
                            ),
                          ),
                          if (i >= 4 && i <= 7)
                            const Icon(
                              Icons.unfold_more_rounded,
                              size: 14,
                              color: kTextSecondary,
                            ),
                        ],
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _filaProducto(StockProducto p) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: kBorderColor)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 44, child: Center(child: _CheckFalso())),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: kBorderColor),
                    ),
                    child: Image.asset(p.imagen, fit: BoxFit.contain),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p.nombre,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _texto(110, p.categoria),
          _texto(100, p.sku),
          _texto(90, '${p.incoming}'),
          _texto(80, '${p.stock}'),
          SizedBox(
            width: 130,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: StockBadge(estado: p.estado),
              ),
            ),
          ),
          _texto(100, formatoMonto(p.precio)),
          const SizedBox(
            width: 70,
            child: Center(
              child: Icon(
                Icons.more_vert_rounded,
                size: 18,
                color: kTextSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _texto(double ancho, String texto) {
    return SizedBox(
      width: ancho,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          texto,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, color: kTextPrimary),
        ),
      ),
    );
  }

  // ── Paginación ─────────────────────────────────────────────────────
  Widget _paginacion(int total) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Mostrando 1-$total de $total',
          style: const TextStyle(fontSize: 12.5, color: kTextSecondary),
        ),
        _cajaFiltro('10', null, 70),
        const SizedBox(width: 8),
        _botonPagina(Icons.chevron_left_rounded, 'Anterior'),
        _numeroPagina(1, activo: true),
        _botonPagina(Icons.chevron_right_rounded, 'Siguiente', alFinal: true),
      ],
    );
  }

  Widget _botonPagina(IconData icono, String texto, {bool alFinal = false}) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: kBorderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!alFinal) ...[
              Icon(icono, size: 16, color: kTextSecondary),
              const SizedBox(width: 6),
            ],
            Text(
              texto,
              style: const TextStyle(fontSize: 12.5, color: kTextPrimary),
            ),
            if (alFinal) ...[
              const SizedBox(width: 6),
              Icon(icono, size: 16, color: kTextSecondary),
            ],
          ],
        ),
      ),
    );
  }

  Widget _numeroPagina(int n, {bool activo = false}) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: activo ? kPrimaryColor : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: activo ? kPrimaryColor : kBorderColor),
      ),
      child: Text(
        '$n',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: activo ? Colors.white : kTextPrimary,
        ),
      ),
    );
  }
}

/// Checkbox "falso" (visual) de la tabla.
class _CheckFalso extends StatelessWidget {
  const _CheckFalso();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFD1D5DB)),
      ),
    );
  }
}
