import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Barra superior común a TODAS las secciones (se muestra desde [MainShell]).
///
/// - Izquierda: el título de la sección.
/// - Derecha: buscador, notificaciones (con contador) y usuario.
class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.sizeOf(context).width < 700;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: 12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: kTextPrimary,
              ),
            ),
          ),
          if (!isMobile) ...[
            const SearchField(),
            const SizedBox(width: 14),
          ],
          const CircleIconButton(
            icon: Icons.notifications_none_rounded,
            badge: '21',
          ),
          const SizedBox(width: 10),
          const CircleIconButton(icon: Icons.person_outline_rounded),
        ],
      ),
    );
  }
}

/// Buscador de la barra superior.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.width = 340,
    this.hint = 'Buscar producto o empleado...',
  });

  final double width;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 44,
      child: TextField(
        style: const TextStyle(fontSize: 14.5, color: kTextPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14.5, color: kTextSecondary),
          filled: true,
          fillColor: const Color(0xFFF1F3F5),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18),
          suffixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: kTextSecondary,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

/// Botón circular de la barra superior (con badge opcional).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.badge,
    this.onTap,
  });

  final IconData icon;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: const Color(0xFFF1F3F5),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(child: Icon(icon, size: 22, color: kTextPrimary)),
            ),
          ),
        ),
        if (badge != null)
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE5484D),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
