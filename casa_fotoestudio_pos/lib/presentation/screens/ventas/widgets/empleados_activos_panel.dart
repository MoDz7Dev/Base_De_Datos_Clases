import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/empleados_store.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/venta_widgets.dart';
import 'package:flutter/material.dart';

/// Alto por defecto de la tarjeta de empleados (cuando los paneles se apilan).
const double kAltoPanelEmpleados = 540;

/// Panel de Ventas: quién está activo (marcar entrada / salida).
class EmpleadosActivosPanel extends StatefulWidget {
  const EmpleadosActivosPanel({super.key, this.height = kAltoPanelEmpleados});

  /// Alto de la tarjeta.
  ///
  /// Con `null` la tarjeta se estira para llenar TODO el alto disponible: es
  /// lo que usa la sección de Ventas en pantallas anchas para que la tarjeta
  /// llegue hasta el final de la página (requiere que el alto del padre esté
  /// acotado, si no daría error por altura infinita).
  final double? height;

  @override
  State<EmpleadosActivosPanel> createState() => _EmpleadosActivosPanelState();
}

class _EmpleadosActivosPanelState extends State<EmpleadosActivosPanel> {
  String? _seleccionado;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EmpleadosStore.instance,
      builder: (context, _) {
        final List<Empleado> activos = EmpleadosStore.instance.activos;

        return Container(
          height: widget.height,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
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
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Empleados Activos',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, thickness: 1, color: kBorderColor),
              const SizedBox(height: 14),

              // ── Lista de activos ───────────────────────────────────
              Expanded(
                child: activos.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay empleados activos',
                          style: TextStyle(
                            fontSize: 13,
                            color: kTextSecondary,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          children: [
                            for (final e in activos)
                              _EmpleadoTile(
                                empleado: e,
                                seleccionado: _seleccionado == e.usuario,
                                onTap: () => setState(
                                  () => _seleccionado =
                                      _seleccionado == e.usuario
                                      ? null
                                      : e.usuario,
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 14),

              // ── Botones ────────────────────────────────────────────
              _BotonPanel(
                label: 'Marcar Entrada',
                filled: true,
                onPressed: _dialogoEntrada,
              ),
              const SizedBox(height: 10),
              _BotonPanel(
                label: 'Marcar Salida',
                filled: false,
                onPressed: _dialogoSalida,
              ),
              if (_seleccionado == null) ...[
                const SizedBox(height: 12),
                const Text(
                  'Selecciona un empleado de la lista para marcar su salida',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontStyle: FontStyle.italic,
                    color: kTextSecondary,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _dialogoEntrada() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => const _DialogoEntrada(),
    );
    if (!mounted || ok != true) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Entrada registrada')));
  }

  Future<void> _dialogoSalida() async {
    final String? usuario = _seleccionado;
    if (usuario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un empleado de la lista')),
      );
      return;
    }

    final Empleado? emp = EmpleadosStore.instance.porUsuario(usuario);
    if (emp == null) return;

    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => _DialogoSalida(empleado: emp),
    );
    if (!mounted || ok != true) return;

    setState(() => _seleccionado = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Salida registrada: ${emp.nombre}')),
    );
  }
}

/// Fila de un empleado activo: a la IZQUIERDA sus datos (avatar, nombre y
/// rol) y a la DERECHA lo generado hoy.
class _EmpleadoTile extends StatelessWidget {
  const _EmpleadoTile({
    required this.empleado,
    required this.seleccionado,
    required this.onTap,
  });

  final Empleado empleado;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: seleccionado
                ? kPrimaryColor.withValues(alpha: 0.07)
                : const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: seleccionado ? kPrimaryColor : kBorderColor,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // ── Izquierda: datos del empleado ────────────────────
              Expanded(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: kPrimaryColor.withValues(alpha: 0.12),
                      child: Text(
                        empleado.inicial,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: kPrimaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            empleado.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: kTextPrimary,
                            ),
                          ),
                          Text(
                            empleado.rol,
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
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // ── Derecha: generado hoy ────────────────────────────
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Generado',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: kTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${empleado.generadoHoy.toStringAsFixed(2).replaceAll('.', ',')} Bs.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF10B011),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón grande del panel.
class _BotonPanel extends StatelessWidget {
  const _BotonPanel({
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: filled ? kPrimaryColor : const Color(0xFFEDEDF2),
          foregroundColor: filled ? Colors.white : kTextPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

/// Diálogo "Marcar Entrada": pide usuario + contraseña (igual que el login).
class _DialogoEntrada extends StatefulWidget {
  const _DialogoEntrada();

  @override
  State<_DialogoEntrada> createState() => _DialogoEntradaState();
}

class _DialogoEntradaState extends State<_DialogoEntrada> {
  final TextEditingController _usuarioCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _usuarioCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _confirmar() {
    final Usuario? u = validarCredenciales(_usuarioCtrl.text, _passCtrl.text);
    if (u == null) {
      setState(() => _error = 'Usuario o contraseña incorrectos');
      return;
    }
    if (EmpleadosStore.instance.estaActivo(u.usuario)) {
      setState(() => _error = '${u.nombre} ya tiene la sesión abierta');
      return;
    }
    EmpleadosStore.instance.marcarEntrada(u);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Registrar Entrada',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Ingresa tus credenciales para marcar tu entrada.',
              style: TextStyle(fontSize: 13, color: kTextSecondary),
            ),
            const SizedBox(height: 20),
            const VentaLabel('Nombre de Usuario'),
            const SizedBox(height: 6),
            VentaField(
              controller: _usuarioCtrl,
              hint: 'jperez',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 14),
            const VentaLabel('Contraseña'),
            const SizedBox(height: 6),
            VentaField(
              controller: _passCtrl,
              hint: '••••••••',
              icon: Icons.lock_outline_rounded,
              obscure: true,
              onSubmitted: (_) => _confirmar(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              _ErrorDialogo(texto: _error!),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: VentaAccionBoton(
                    label: 'Cancelar',
                    icon: Icons.close_rounded,
                    color: kTextSecondary,
                    filled: false,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: VentaAccionBoton(
                    label: 'Confirmar',
                    icon: Icons.check_rounded,
                    color: kPrimaryColor,
                    onPressed: _confirmar,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Diálogo "Marcar Salida": el usuario ya viene seleccionado, así que
/// **solo** se pide su contraseña.
class _DialogoSalida extends StatefulWidget {
  const _DialogoSalida({required this.empleado});

  final Empleado empleado;

  @override
  State<_DialogoSalida> createState() => _DialogoSalidaState();
}

class _DialogoSalidaState extends State<_DialogoSalida> {
  final TextEditingController _passCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _passCtrl.dispose();
    super.dispose();
  }

  void _confirmar() {
    final Usuario? u = buscarUsuario(widget.empleado.usuario);
    if (u == null || u.password != _passCtrl.text) {
      setState(() => _error = 'Contraseña incorrecta');
      return;
    }
    EmpleadosStore.instance.marcarSalida(widget.empleado.usuario);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Registrar Salida',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const VentaLabel('Nombre de Usuario'),
            const SizedBox(height: 6),
            Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kBorderColor),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 18,
                    color: kTextSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.empleado.usuario,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const VentaLabel('Contraseña'),
            const SizedBox(height: 6),
            VentaField(
              controller: _passCtrl,
              hint: '••••••••',
              icon: Icons.lock_outline_rounded,
              obscure: true,
              onSubmitted: (_) => _confirmar(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              _ErrorDialogo(texto: _error!),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: VentaAccionBoton(
                    label: 'Cancelar',
                    icon: Icons.close_rounded,
                    color: kTextSecondary,
                    filled: false,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: VentaAccionBoton(
                    label: 'Confirmar',
                    icon: Icons.check_rounded,
                    color: kPrimaryColor,
                    onPressed: _confirmar,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Mensaje de error dentro de un diálogo.
class _ErrorDialogo extends StatelessWidget {
  const _ErrorDialogo({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    const Color rojo = Color(0xFFE5484D);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: rojo.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 18, color: rojo),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: rojo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
