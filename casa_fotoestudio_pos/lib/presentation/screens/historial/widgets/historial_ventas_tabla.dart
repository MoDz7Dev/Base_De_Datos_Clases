import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/ventas_store.dart';
// `formatoMonto` = formateador de dinero del sistema ("Bs 1.234,56").
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_summary.dart'
    show formatoMonto;
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_widgets.dart'
    show stockCardDecoration;
import 'package:flutter/material.dart';

/// Tarjeta del Historial de ventas.
///
/// La tabla ocupa TODO el ancho disponible (las columnas se reparten con
/// `Expanded`, no con anchos fijos) y todo el alto de la página: la lista de
/// filas hace scroll dentro de la tarjeta y la paginación queda siempre
/// visible abajo. En pantallas muy angostas la tabla hace scroll horizontal
/// para que no se rompa.
class HistorialVentasTabla extends StatefulWidget {
  const HistorialVentasTabla({
    super.key,
    required this.ventas,
    required this.cargando,
    required this.error,
    this.onRefrescar,
    this.onVer,
    this.porPagina = 8,
  });

  final List<VentaResumen> ventas;
  final bool cargando;
  final String? error;
  final Future<void> Function()? onRefrescar;
  final void Function(VentaResumen venta)? onVer;

  /// Cuántas ventas se muestran por página.
  final int porPagina;

  @override
  State<HistorialVentasTabla> createState() => _HistorialVentasTablaState();
}

class _HistorialVentasTablaState extends State<HistorialVentasTabla> {
  final TextEditingController _busquedaCtrl = TextEditingController();
  int _pagina = 1;

  @override
  void didUpdateWidget(covariant HistorialVentasTabla oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ventas.length != widget.ventas.length) _pagina = 1;
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  List<VentaResumen> get _filtradas {
    final String q = _busquedaCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return widget.ventas;
    return widget.ventas.where((v) {
      return v.numeroVenta.toLowerCase().contains(q) ||
          v.clienteTexto.toLowerCase().contains(q) ||
          v.vendedor.toLowerCase().contains(q) ||
          (v.metodoPago ?? '').toLowerCase().contains(q) ||
          v.estado.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<VentaResumen> filtradas = _filtradas;
    final int totalPaginas = filtradas.isEmpty
        ? 1
        : (filtradas.length / widget.porPagina).ceil();
    final int pagina = _pagina.clamp(1, totalPaginas);
    final int desde = (pagina - 1) * widget.porPagina;
    final int hasta = (desde + widget.porPagina) > filtradas.length
        ? filtradas.length
        : desde + widget.porPagina;
    final List<VentaResumen> visibles = desde >= filtradas.length
        ? const <VentaResumen>[]
        : filtradas.sublist(desde, hasta);

    return Container(
      decoration: stockCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.all(20), child: _encabezado()),
          const Divider(height: 1, thickness: 1, color: kBorderColor),
          Expanded(child: _contenido(visibles)),
          const Divider(height: 1, thickness: 1, color: kBorderColor),
          Padding(
            padding: const EdgeInsets.all(20),
            child: _paginacion(
              filtradas.length,
              pagina,
              totalPaginas,
              desde,
              hasta,
            ),
          ),
        ],
      ),
    );
  }

  // ── Encabezado de la tarjeta (buscador + actualizar) ────────────────
  Widget _encabezado() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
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
            widget.ventas.length == 1
                ? '1 venta'
                : '${widget.ventas.length} ventas',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kPrimaryColor,
            ),
          ),
        ),
        if (widget.cargando)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: kPrimaryColor,
            ),
          ),
      ],
    );
  }

  Widget _campoBusqueda() {
    return TextField(
      controller: _busquedaCtrl,
      onChanged: (_) => setState(() => _pagina = 1),
      cursorColor: kPrimaryColor,
      style: const TextStyle(fontSize: 13, color: kTextPrimary),
      decoration: InputDecoration(
        hintText: 'Buscar venta, cliente o vendedor',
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
      onTap: widget.onRefrescar == null
          ? null
          : () => widget.onRefrescar!.call(),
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


  // ── Reparto de columnas (proporcional, así llena todo el ancho) ─────
  static const int _fNumero = 13;
  static const int _fFecha = 13;
  static const int _fCliente = 20;
  static const int _fVendedor = 19;
  static const int _fItems = 8;
  static const int _fPago = 12;
  static const int _fEstado = 12;
  static const int _fTotal = 13;
  static const double _anchoAcciones = 56;

  // ── Cuerpo: cabecera de tabla + filas con scroll interno ────────────
  Widget _contenido(List<VentaResumen> visibles) {
    if (widget.error != null && widget.ventas.isEmpty) {
      return _mensajeError(widget.error!);
    }

    if (widget.cargando && widget.ventas.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: kPrimaryColor),
      );
    }

    return LayoutBuilder(
      builder: (context, c) {
        const double anchoMinimo = 1080;
        final bool comprimido = c.maxWidth < anchoMinimo;

        Widget tabla() {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _encabezadoTabla(),
              Expanded(
                child: visibles.isEmpty ? _vacio() : _filas(visibles),
              ),
            ],
          );
        }

        if (!comprimido) return tabla();

        // Pantallas angostas: la tabla conserva su ancho mínimo y se puede
        // desplazar horizontalmente sin romper las columnas.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: anchoMinimo,
            height: c.maxHeight,
            child: tabla(),
          ),
        );
      },
    );
  }

  Widget _encabezadoTabla() {
    return Container(
      color: const Color(0xFFF8F9FA),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          _th(_fNumero, 'N° venta'),
          _th(_fFecha, 'Fecha'),
          _th(_fCliente, 'Cliente'),
          _th(_fVendedor, 'Vendedor'),
          _th(_fItems, 'Ítems'),
          _th(_fPago, 'Pago'),
          _th(_fEstado, 'Estado'),
          _th(_fTotal, 'Total', derecha: true),
          const SizedBox(width: _anchoAcciones),
        ],
      ),
    );
  }

  Widget _th(int flex, String texto, {bool derecha = false}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          texto,
          textAlign: derecha ? TextAlign.right : TextAlign.left,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: kTextSecondary,
          ),
        ),
      ),
    );
  }

  Widget _filas(List<VentaResumen> visibles) {
    return Scrollbar(
      child: ListView.separated(
        primary: false,
        padding: EdgeInsets.zero,
        itemCount: visibles.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, thickness: 1, color: kBorderColor),
        itemBuilder: (context, i) => _fila(visibles[i]),
      ),
    );
  }


  // ── Una fila de la tabla ────────────────────────────────────────────
  Widget _fila(VentaResumen v) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          _tdTexto(
            _fNumero,
            v.numeroVenta,
            estilo: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
            ),
          ),
          _tdWidget(
            _fFecha,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.hora,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                Text(
                  v.fechaCorta,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: kTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          _tdTexto(
            _fCliente,
            v.clienteTexto,
            estilo: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: v.cliente == null ? kTextSecondary : kTextPrimary,
            ),
          ),
          _tdTexto(
            _fVendedor,
            v.vendedor,
            estilo: const TextStyle(fontSize: 12.5, color: kTextPrimary),
          ),
          _tdWidget(
            _fItems,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${v.totalCantidad}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                Text(
                  v.totalProductos == 1
                      ? '1 prod.'
                      : '${v.totalProductos} prods.',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: kTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          _tdTexto(
            _fPago,
            v.metodoPago ?? '—',
            estilo: const TextStyle(fontSize: 12.5, color: kTextPrimary),
          ),
          _tdWidget(
            _fEstado,
            Align(
              alignment: Alignment.centerLeft,
              child: _EstadoVentaBadge(estado: v.estado),
            ),
          ),
          _tdTexto(
            _fTotal,
            formatoMonto(v.total),
            derecha: true,
            estilo: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: v.anulada ? const Color(0xFFE5484D) : kTextPrimary,
              decoration: v.anulada ? TextDecoration.lineThrough : null,
            ),
          ),
          SizedBox(
            width: _anchoAcciones,
            child: Center(
              child: IconButton(
                tooltip: 'Ver detalle',
                onPressed: widget.onVer == null ? null : () => widget.onVer!(v),
                icon: const Icon(
                  Icons.visibility_outlined,
                  size: 19,
                  color: kPrimaryColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _tdTexto(
    int flex,
    String texto, {
    bool derecha = false,
    TextStyle? estilo,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          texto,
          textAlign: derecha ? TextAlign.right : TextAlign.left,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              estilo ?? const TextStyle(fontSize: 13, color: kTextPrimary),
        ),
      ),
    );
  }

  Widget _tdWidget(int flex, Widget hijo) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: hijo,
      ),
    );
  }

  // ── Estados vacío / error ───────────────────────────────────────────
  Widget _vacio() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 44,
              color: kTextSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'Aún no hay ventas registradas',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: kTextPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Las ventas que registres en la sección Ventas aparecerán aquí',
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
              onPressed: widget.onRefrescar == null
                  ? null
                  : () => widget.onRefrescar!.call(),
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


  // ── Paginación (mismo diseño que Stock y Cuadres) ───────────────────
  Widget _paginacion(
    int total,
    int pagina,
    int totalPaginas,
    int desde,
    int hasta,
  ) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          total == 0 ? 'Sin ventas' : 'Mostrando ${desde + 1}-$hasta de $total',
          style: const TextStyle(fontSize: 12.5, color: kTextSecondary),
        ),
        const SizedBox(width: 8),
        _botonPagina(
          icono: Icons.chevron_left_rounded,
          texto: 'Anterior',
          habilitado: pagina > 1,
          onTap: () => setState(() => _pagina = pagina - 1),
        ),
        for (int i = 1; i <= totalPaginas; i++)
          _numeroPagina(
            i,
            activo: i == pagina,
            onTap: () => setState(() => _pagina = i),
          ),
        _botonPagina(
          icono: Icons.chevron_right_rounded,
          texto: 'Siguiente',
          alFinal: true,
          habilitado: pagina < totalPaginas,
          onTap: () => setState(() => _pagina = pagina + 1),
        ),
      ],
    );
  }

  Widget _botonPagina({
    required IconData icono,
    required String texto,
    required bool habilitado,
    required VoidCallback onTap,
    bool alFinal = false,
  }) {
    return Opacity(
      opacity: habilitado ? 1 : 0.45,
      child: InkWell(
        onTap: habilitado ? onTap : null,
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
      ),
    );
  }

  Widget _numeroPagina(
    int n, {
    required bool activo,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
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
      ),
    );
  }

}

/// Badge del estado de una venta (Completada / Pendiente / Anulada).
class _EstadoVentaBadge extends StatelessWidget {
  const _EstadoVentaBadge({required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (estado) {
      'Pendiente' => const Color(0xFFD6820C),
      'Anulada' => const Color(0xFFE5484D),
      _ => const Color(0xFF10B011),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              estado,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

