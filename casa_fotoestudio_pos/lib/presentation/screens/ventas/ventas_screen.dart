import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/empleados_activos_panel.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/nueva_venta_panel.dart';
import 'package:flutter/material.dart';

/// Sección de Ventas: [Nueva Venta] (izquierda) + [Empleados Activos] (derecha).
///
/// En pantallas ANCHAS la fila ocupa todo el alto de la página, así la tarjeta
/// de "Empleados Activos" llega hasta el final (antes quedaba "corta" porque
/// tenía un alto fijo de 540). La lista de la venta es la que hace scroll
/// dentro de su propio panel.
///
/// En pantallas ANGOSTAS los dos paneles se apilan y la página hace scroll.
class VentasScreen extends StatelessWidget {
  const VentasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 900;

        if (isNarrow) {
          return const SingleChildScrollView(
            padding: EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NuevaVentaPanel(),
                SizedBox(height: 28),
                EmpleadosActivosPanel(),
              ],
            ),
          );
        }

        // 'stretch' hace que las dos tarjetas midan lo mismo de alto: el alto
        // de la fila lo impone la página (que sí está acotada por el shell).
        return const Padding(
          padding: EdgeInsets.all(25),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 2,
                child: SingleChildScrollView(child: NuevaVentaPanel()),
              ),
              SizedBox(width: 28),
              // height: null => la tarjeta se estira hasta el final de la página.
              Expanded(child: EmpleadosActivosPanel(height: null)),
            ],
          ),
        );
      },
    );
  }
}
