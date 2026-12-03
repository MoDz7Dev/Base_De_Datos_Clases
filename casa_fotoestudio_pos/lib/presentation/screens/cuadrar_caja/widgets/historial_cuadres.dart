import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/cuadres_caja_store.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/cuadrar_caja/widgets/cuadre_widgets.dart';
// `formatoMonto` = formateador de dinero del sistema ("Bs 1.234,56").
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_summary.dart'
    show formatoMonto;
import 'package:flutter/material.dart';

/// Mini historial de cuadres de caja: hora (con la fecha) + el empleado que
/// cuadró la caja + el total contado. Con paginación, igual que Stock.
class HistorialCuadres extends StatefulWidget {
  const HistorialCuadres({super.key, this.porPagina = 5});

  /// Cuántos cuadres se muestran por página.
  final int porPagina;

  @override
  State<HistorialCuadres> createState() => _HistorialCuadresState();
}

class _HistorialCuadresState extends State<HistorialCuadres> {
  /// Anchos de las columnas (Hora / Empleado / Total).
  static const List<double> _anchos = [110, 230, 150];

  int _pagina = 1;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CuadresCajaStore.instance,
      builder: (context, _) {
        final List<CuadreCaja> todos = CuadresCajaStore.instance.historial;
        final int totalPaginas = todos.isEmpty
            ? 1
            : (todos.length / widget.porPagina).ceil();
        final int pagina = _pagina.clamp(1, totalPaginas);
        final int desde = (pagina - 1) * widget.porPagina;
        final int hasta = (desde + widget.porPagina) > todos.length
            ? todos.length
            : desde + widget.porPagina;
        final List<CuadreCaja> visibles = desde >= todos.length
            ? const <CuadreCaja>[]
            : todos.sublist(desde, hasta);

        return Container(
          decoration: cuadreCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: _encabezado(todos.length),
              ),
              const Divider(height: 1, thickness: 1, color: kBorderColor),
              _tabla(visibles),
              const Divider(height: 1, thickness: 1, color: kBorderColor),
              Padding(
                padding: const EdgeInsets.all(20),
                child: _paginacion(todos.length, pagina, totalPaginas, desde, hasta),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Encabezado ───────────────────────────────────────────────────────
  Widget _encabezado(int total) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Historial de cuadres',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: kTextPrimary,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Hora y empleado que cuadró la caja',
              style: TextStyle(fontSize: 12.5, color: kTextSecondary),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: kPrimaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            total == 1 ? '1 cuadre' : '$total cuadres',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kPrimaryColor,
            ),
          ),
        ),
      ],
    );
  }

  // ── Tabla (con scroll horizontal, igual que Stock) ───────────────────
  Widget _tabla(List<CuadreCaja> visibles) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: _anchos.reduce((a, b) => a + b),
        child: Column(
          children: [
            _encabezadoTabla(),
            if (visibles.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  'Aún no hay cuadres registrados',
                  style: TextStyle(fontSize: 13, color: kTextSecondary),
                ),
              )
            else
              for (final c in visibles) _fila(c),
          ],
        ),
      ),
    );
  }

  Widget _encabezadoTabla() {
    return Container(
      color: const Color(0xFFF8F9FA),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          _celda(_anchos[0], 'Hora'),
          _celda(_anchos[1], 'Empleado'),
          _celda(_anchos[2], 'Total', derecha: true),
        ],
      ),
    );
  }

  Widget _celda(double ancho, String texto, {bool derecha = false}) {
    return SizedBox(
      width: ancho,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          texto,
          textAlign: derecha ? TextAlign.right : TextAlign.left,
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

  Widget _fila(CuadreCaja c) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: kBorderColor)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _anchos[0],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.hora,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: kTextPrimary,
                    ),
                  ),
                  Text(
                    c.fechaCorta,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: kTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: _anchos[1],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.empleado,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: kTextPrimary,
                    ),
                  ),
                  Text(
                    c.rol,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: kTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: _anchos[2],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                formatoMonto(c.total),
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF10B011),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Paginación (mismo diseño que la tabla de Stock) ──────────────────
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
          total == 0 ? 'Sin cuadres' : 'Mostrando ${desde + 1}-$hasta de $total',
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
