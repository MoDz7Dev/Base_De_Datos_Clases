import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
// `formatoMonto` es el formateador de dinero del sistema ("Bs 1.234,56"),
// el mismo que usa la sección de Inventario → Stock.
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_summary.dart'
    show formatoMonto;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Denominaciones (Bs) que se cuentan en la caja.
const List<double> kDenominacionesMonedas = [5, 2, 1, 0.5, 0.2, 0.1];
const List<double> kDenominacionesBilletes = [200, 100, 50, 20, 10];

/// Formatea una denominación como "5,00" (sin el "Bs").
String formatoDenominacion(double v) =>
    v.toStringAsFixed(2).replaceAll('.', ',');

/// Decoración estándar de las tarjetas (igual que Stock y Ventas).
BoxDecoration cuadreCardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: kBorderColor),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );

/// Suma `denominación × cantidad` de todos los campos de la tabla.
double totalDenominaciones(
  List<double> denominaciones,
  List<TextEditingController> controles,
) {
  double suma = 0;
  for (int i = 0; i < denominaciones.length && i < controles.length; i++) {
    suma += denominaciones[i] * cantidadDe(controles[i]);
  }
  return suma;
}

/// Cantidad escrita en un campo (0 si está vacío).
int cantidadDe(TextEditingController control) =>
    int.tryParse(control.text.trim()) ?? 0;

/// Campo compacto para escribir la CANTIDAD contada de una denominación.
class CuadreCantidadField extends StatelessWidget {
  const CuadreCantidadField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: TextField(
        controller: controller,
        onChanged: (_) => onChanged(),
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        cursorColor: kPrimaryColor,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: kTextPrimary,
        ),
        decoration: InputDecoration(
          hintText: '0',
          hintStyle: const TextStyle(fontSize: 13, color: kTextSecondary),
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 10,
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
}


/// Tabla de conteo de una lista de denominaciones (MONEDAS o BILLETES).
///
/// Columnas: `Valor | Cantidad | Total`, igual que el Excel que se usaba.
class CuadreTabla extends StatelessWidget {
  const CuadreTabla({
    super.key,
    required this.titulo,
    required this.denominaciones,
    required this.controles,
    required this.total,
    required this.onChanged,
  });

  /// Anchos de las columnas (Valor / Cantidad / Total).
  static const List<double> _anchos = [86, 104, 120];

  /// Nombre de la tabla ("Monedas", "Billetes").
  final String titulo;

  final List<double> denominaciones;

  /// Un controlador de texto por denominación (la cantidad contada).
  final List<TextEditingController> controles;

  /// Suma ya calculada por quien usa la tabla.
  final double total;

  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Título ─────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: kPrimaryColor.withValues(alpha: 0.08),
            child: Text(
              titulo.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: kPrimaryColor,
              ),
            ),
          ),

          // ── Encabezado de columnas ─────────────────────────────────
          Container(
            color: const Color(0xFFF8F9FA),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                _celda(_anchos[0], 'Valor', expandir: true),
                _celda(_anchos[1], 'Cantidad'),
                _celda(_anchos[2], 'Total', derecha: true),
              ],
            ),
          ),

          // ── Filas ──────────────────────────────────────────────────
          for (int i = 0; i < denominaciones.length; i++) _fila(i),

          // ── Total de la tabla ──────────────────────────────────────
          Container(
            color: const Color(0xFFF8F9FA),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Total $titulo',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: kTextPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: _anchos[2],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      formatoMonto(total),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: kTextPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _celda(double ancho, String texto, {bool derecha = false, bool expandir = false}) {
    final Widget contenido = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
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
    );
    if (expandir) {
      return Expanded(child: contenido);
    }
    return SizedBox(
      width: ancho,
      child: contenido,
    );
  }

  Widget _fila(int i) {
    final double valor = denominaciones[i];
    final int cantidad = cantidadDe(controles[i]);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: kBorderColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                formatoDenominacion(valor),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: kTextPrimary,
                ),
              ),
            ),
          ),
          SizedBox(
            width: _anchos[1],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: CuadreCantidadField(
                controller: controles[i],
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: _anchos[2],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                formatoMonto(valor * cantidad),
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 13, color: kTextPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
