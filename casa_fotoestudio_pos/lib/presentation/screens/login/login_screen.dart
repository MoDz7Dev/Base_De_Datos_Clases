import 'package:casa_fotoestudio_pos/config/router/app_routes.dart';
import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/empleados_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

// ── Colores del sistema (los mismos tonos que el resto de la app) ───────
const Color _kPrimary = kPrimaryColor; // Verde de la marca (#21955D)
const Color _kPageBg = kBackgroundColor; // Fondo general (#ebf2f2)
const Color _kSurface = Colors.white; // Tarjeta del formulario
const Color _kFieldBorder = Color(0xFFD1D5DB); // Borde de los campos en reposo
const Color _kTextPrimary = Color(0xFF111827);
const Color _kTextSecondary = Color(0xFF6B7280);
const Color _kError = Color(0xFFD93A3A); // Rojo de alerta

/// Ancho a partir del cual el login se muestra en dos columnas.
const double _kSplitBreakpoint = 900;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Al escribir, ocultamos el mensaje de error.
    _userCtrl.addListener(_clearError);
    _passCtrl.addListener(_clearError);
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  @override
  void dispose() {
    _userCtrl.removeListener(_clearError);
    _passCtrl.removeListener(_clearError);
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_userCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Por favor, completa todos los campos');
      return;
    }
    setState(() => _error = null);

    // Autentica contra la API (requerido)
    final respuestaApi = await EmpleadosStore.instance.loginApi(
      _userCtrl.text.trim(),
      _passCtrl.text,
    );

    if (respuestaApi == null || !respuestaApi.success) {
      setState(() => _error = 'Usuario o contraseña incorrectos');
      return;
    }

    // Login exitoso vía API
    final userData = respuestaApi.user;
    final usuario = Usuario(
      usuario: userData['usuario'] ?? _userCtrl.text.trim(),
      password: _passCtrl.text,
      nombre: userData['nombre'] ?? _userCtrl.text.trim(),
      rol: userData['rol'] ?? 'Vendedor',
      codigo: userData['codigo'] ?? '0000',
    );
    EmpleadosStore.instance.marcarEntrada(usuario);
    if (mounted) context.go(AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.sizeOf(context).width >= _kSplitBreakpoint;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: _kPageBg,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _kPageBg,
        body: SafeArea(
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Expanded(child: _BrandPanel()),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(40),
                          child: _formCard(),
                        ),
                      ),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      const _BrandPanel(compact: true),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                        child: _formCard(),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _formCard() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDF0F2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Bienvenido',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: _kTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ingresa tus credenciales para continuar',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.5, color: _kTextSecondary),
            ),
            const SizedBox(height: 32),
            _LoginField(
              controller: _userCtrl,
              hint: 'Usuario',
              icon: Icons.person_outline,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            _LoginField(
              controller: _passCtrl,
              hint: 'Contraseña',
              icon: Icons.lock_outline,
              obscure: _obscure,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              trailing: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _obscure = !_obscure),
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Icon(
                    _obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: _kTextSecondary,
                    size: 20,
                  ),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 24),
              _ErrorBanner(message: _error!),
            ],
            const SizedBox(height: 28),
            _LoginButton(onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

/// Panel de marca (logo + nombre). En móvil se muestra compacto arriba.
class _BrandPanel extends StatelessWidget {
  const _BrandPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? 24 : 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/foto_estudio.png',
              height: compact ? 88 : 170,
              fit: BoxFit.contain,
            ),
            SizedBox(height: compact ? 16 : 24),
            Text(
              'LA CASA DEL FOTOESTUDIO',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kTextPrimary,
                fontSize: compact ? 22 : 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Fotografias, Impresiones y mas..',
              textAlign: TextAlign.center,
              style: TextStyle(color: _kTextSecondary, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

/// Campo de texto con etiqueta flotante (animación NATIVA de Material).
///
/// Igual que el sistema de referencia (Flet/Flutter): el texto "Usuario" se
/// desliza desde dentro del campo hasta el borde al enfocar o escribir.
/// Va SIN relleno (`filled: false`) para que el borde se corte limpiamente
/// alrededor de la etiqueta (sin parches de color).
class _LoginField extends StatelessWidget {
  const _LoginField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.trailing,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? trailing;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      cursorColor: _kPrimary,
      style: const TextStyle(color: _kTextPrimary, fontSize: 16),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: _kTextSecondary, fontSize: 16),
        floatingLabelStyle: const TextStyle(
          color: _kPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: Icon(icon, color: _kTextSecondary, size: 20),
        suffixIcon: trailing,
        filled: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _kFieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _kPrimary, width: 1.6),
        ),
      ),
    );
  }
}

/// Botón principal de "Iniciar sesión".
class _LoginButton extends StatelessWidget {
  const _LoginButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _kPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.login, size: 20),
            SizedBox(width: 10),
            Text('INICIAR SESIÓN'),
          ],
        ),
      ),
    );
  }
}

/// Mensaje de error que se muestra dentro del formulario (no una barra).
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: _kError,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
