import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/cuadres_caja_store.dart';
import 'package:casa_fotoestudio_pos/data/empleados_store.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/cuadrar_caja/widgets/cuadre_widgets.dart';
// `formatoMonto` = formateador de dinero del sistema ("Bs 1.234,56").
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_summary.dart'
    show formatoMonto;
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/venta_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Fecha corta (`dd/MM/yyyy`) para el distintivo del encabezado.
String _fechaCorta(DateTime f) =>
    '${f.day.toString().padLeft(2, '0')}/'
    '${f.month.toString().padLeft(2, '0')}/${f.year}';

/// Panel de "Cuadrar Caja": se cuentan monedas y billetes, y el cuadre se
/// registra con el **código de 4 dígitos** de un empleado activo.
class CuadreCajaPanel extends StatefulWidget {
  const CuadreCajaPanel({super.key});

  @override
  State<CuadreCajaPanel> createState() => _CuadreCajaPanelState();
}

class _CuadreCajaPanelState extends State<CuadreCajaPanel> {
  final List<TextEditingController> _monedas = List.generate(
    kDenominacionesMonedas.length,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> _billetes = List.generate(
    kDenominacionesBilletes.length,
    (_) => TextEditingController(),
  );
  final TextEditingController _codigoCtrl = TextEditingController();

  @override
  void dispose() {
    for (final c in [..._monedas, ..._billetes]) {
      c.dispose();
    }
    _codigoCtrl.dispose();
    super.dispose();
  }

  double get _totalMonedas =>
      totalDenominaciones(kDenominacionesMonedas, _monedas);

  double get _totalBilletes =>
      totalDenominaciones(kDenominacionesBilletes, _billetes);

  double get _totalEfectivo => _totalMonedas + _totalBilletes;

  void _refrescar() => setState(() {});

  void _snack(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  /// Registra el cuadre: valida el **código de 4 dígitos** de quien lo hizo.
  void _cuadrar() {
    final String codigo = _codigoCtrl.text.trim();
    if (codigo.length != 4) {
      _snack('Ingresa el código de 4 dígitos del empleado que cuadra la caja');
      return;
    }

    final Empleado? empleado = EmpleadosStore.instance.porCodigo(codigo);
    if (empleado == null) {
      _snack('El código $codigo no corresponde a un empleado activo');
      return;
    }

    CuadresCajaStore.instance.registrar(
      CuadreCaja(
        fecha: DateTime.now(),
        usuario: empleado.usuario,
        empleado: empleado.nombre,
        rol: empleado.rol,
        codigo: empleado.codigo,
        totalMonedas: _totalMonedas,
        totalBilletes: _totalBilletes,
      ),
    );

    _snack(
      'Caja cuadrada: ${formatoMonto(_totalEfectivo)} — ${empleado.nombre}',
    );

    // Limpia el conteo para el siguiente cuadre.
    setState(() {
      for (final c in [..._monedas, ..._billetes]) {
        c.clear();
      }
      _codigoCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cuadreCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _encabezado(),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: kBorderColor),
          const SizedBox(height: 18),
          _tablas(),
          const SizedBox(height: 18),
          _filaEfectivo(),
          const SizedBox(height: 18),
          _codigoYboton(),
        ],
      ),
    );
  }

  // ── Encabezado: título + fecha ───────────────────────────────────────
  Widget _encabezado() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Cuadrar Caja',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: kPrimaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _fechaCorta(DateTime.now()),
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

  // ── Tablas de monedas y billetes ─────────────────────────────────────
  Widget _tablas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CuadreTabla(
          titulo: 'Monedas',
          denominaciones: kDenominacionesMonedas,
          controles: _monedas,
          total: _totalMonedas,
          onChanged: _refrescar,
        ),
        const SizedBox(height: 20),
        CuadreTabla(
          titulo: 'Billetes',
          denominaciones: kDenominacionesBilletes,
          controles: _billetes,
          total: _totalBilletes,
          onChanged: _refrescar,
        ),
      ],
    );
  }

  // ── Total contado ────────────────────────────────────────────────────
  Widget _filaEfectivo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'EFECTIVO CONTADO',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: kTextSecondary,
              ),
            ),
          ),
          Text(
            formatoMonto(_totalEfectivo),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Código del empleado + botón ──────────────────────────────────────
  Widget _codigoYboton() {
    final Widget codigo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VentaLabel('Código de empleado'),
        const SizedBox(height: 6),
        SizedBox(
          width: 120,
          child: VentaField(
            controller: _codigoCtrl,
            hint: '0000',
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            onSubmitted: (_) => _cuadrar(),
          ),
        ),
      ],
    );

    final Widget boton = VentaAccionBoton(
      label: 'Cuadrar Caja',
      icon: Icons.point_of_sale_rounded,
      color: const Color(0xFF10B011),
      onPressed: _cuadrar,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth < 520) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  codigo,
                  const SizedBox(height: 14),
                  Align(alignment: Alignment.centerRight, child: boton),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                codigo,
                const SizedBox(width: 16),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: boton,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        const Text(
          'El cuadre se registra con el código de un empleado activo',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            fontStyle: FontStyle.italic,
            color: kTextSecondary,
          ),
        ),
      ],
    );
  }
}
