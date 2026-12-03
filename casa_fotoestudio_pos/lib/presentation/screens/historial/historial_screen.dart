import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/ventas_store.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/historial/widgets/detalle_venta_dialog.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/historial/widgets/historial_ventas_tabla.dart';
// `formatoMonto` = formateador de dinero del sistema ("Bs 1.234,56").
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_summary.dart'
    show formatoMonto;
import 'package:flutter/material.dart';

/// Sección Historial: todas las ventas guardadas en MySQL (`ventas`).
///
/// La tarjeta de la tabla ocupa TODO el espacio disponible de la página
/// (ancho completo y alto completo) y el botón del ojo abre el detalle de la
/// venta con el mismo formato del formulario de "Nueva Venta".
class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key, this.autoCargar = true});

  /// En los tests se apaga para no hacer peticiones HTTP.
  final bool autoCargar;

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.autoCargar) {
      VentasStore.instance.cargar(forzar: true);
    }
  }

  Future<void> _verDetalle(VentaResumen venta) async {
    await showDialog<void>(
      context: context,
      builder: (_) => DetalleVentaDialog(ventaId: venta.id, resumen: venta),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _encabezado(),
          const SizedBox(height: 20),
          Expanded(
            child: ListenableBuilder(
              listenable: VentasStore.instance,
              builder: (context, _) {
                final VentasStore store = VentasStore.instance;
                return HistorialVentasTabla(
                  ventas: store.ventas,
                  cargando: store.cargando,
                  error: store.error,
                  onRefrescar: () => store.cargar(forzar: true),
                  onVer: _verDetalle,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _encabezado() {
    return ListenableBuilder(
      listenable: VentasStore.instance,
      builder: (context, _) {
        final List<VentaResumen> ventas = VentasStore.instance.ventas;
        final double ingresos = ventas
            .where((v) => !v.anulada)
            .fold<double>(0, (suma, v) => suma + v.total);
        final int pendientes = ventas.where((v) => v.pendiente).length;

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
                  'Historial de ventas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Todas las ventas registradas en la base de datos',
                  style: TextStyle(fontSize: 13, color: kTextSecondary),
                ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _resumen(
                  'Ventas',
                  '${ventas.length}',
                  Icons.receipt_long_outlined,
                  kPrimaryColor,
                ),
                _resumen(
                  'Ingresos',
                  formatoMonto(ingresos),
                  Icons.trending_up_rounded,
                  const Color(0xFF10B011),
                ),
                _resumen(
                  'Pendientes',
                  '$pendientes',
                  Icons.schedule_rounded,
                  const Color(0xFFD6820C),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _resumen(String etiqueta, String valor, IconData icono, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 18, color: color),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                etiqueta.toUpperCase(),
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: kTextSecondary,
                ),
              ),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: kTextPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
