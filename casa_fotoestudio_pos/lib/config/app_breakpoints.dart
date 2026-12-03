import 'package:flutter/material.dart';

/// Puntos de corte para decidir el layout responsive (web/tablet vs móvil).
class AppBreakpoints {
  AppBreakpoints._();

  /// Por debajo de este ancho se considera "móvil" (la barra lateral
  /// se muestra dentro de un [Drawer]).
  static const double mobile = 700;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobile;

  static bool isDesktop(BuildContext context) => !isMobile(context);
}
