import 'package:casa_fotoestudio_pos/presentation/screens/cuadrar_caja/widgets/cuadre_caja_panel.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/cuadrar_caja/widgets/historial_cuadres.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/empleados_activos_panel.dart';
import 'package:flutter/material.dart';

/// Sección Cuadrar Caja.
///
/// IZQUIERDA: el conteo de monedas y billetes (igual que el Excel que se usaba)
/// con la entrada del código de 4 dígitos + el botón "Cuadrar Caja", y debajo
/// el mini historial de cuadres (hora + empleado).
///
/// DERECHA: los empleados activos, para saber quién puede cuadrar la caja.
///
/// En pantallas ANCHAS las dos columnas ocupan todo el alto de la página (la
/// izquierda hace scroll dentro de su panel). En pantallas ANGOSTAS todo se
/// apila y la página hace scroll.
class CuadrarCajaScreen extends StatelessWidget {
  const CuadrarCajaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 1000;

        if (isNarrow) {
          return const SingleChildScrollView(
            padding: EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CuadreCajaPanel(),
                SizedBox(height: 28),
                HistorialCuadres(),
                SizedBox(height: 28),
                EmpleadosActivosPanel(),
              ],
            ),
          );
        }

        return const Padding(
          padding: EdgeInsets.all(25),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CuadreCajaPanel(),
                      SizedBox(height: 28),
                      HistorialCuadres(),
                    ],
                  ),
                ),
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

