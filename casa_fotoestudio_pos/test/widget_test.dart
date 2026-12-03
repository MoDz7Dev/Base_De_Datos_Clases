// Tests de la app.
//
// Cubre lo que se implementó en la sección de Ventas y en el Login:
//   • Lógica pura de `empleados_store.dart` (usuarios y empleados activos).
//   • Validación del formulario de login.
//   • Panel "Nueva Venta" (ítems, total, código de 4 dígitos y venta).
//   • Panel "Empleados Activos" (entradas, salidas y generado de hoy).
//   • Pantalla de Ventas (armado responsive de los dos paneles).

import 'package:casa_fotoestudio_pos/data/cuadres_caja_store.dart';
import 'package:casa_fotoestudio_pos/data/empleados_store.dart';
import 'package:casa_fotoestudio_pos/data/productos_store.dart';
import 'package:casa_fotoestudio_pos/data/ventas_store.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/cuadrar_caja/cuadrar_caja_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/cuadrar_caja/widgets/cuadre_caja_panel.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/cuadrar_caja/widgets/historial_cuadres.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/historial/historial_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/historial/widgets/detalle_venta_dialog.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/historial/widgets/historial_ventas_tabla.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/productos_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/login/login_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/ventas_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/empleados_activos_panel.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/nueva_venta_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Envuelve un widget con lo mínimo que necesitan los paneles:
/// `MaterialApp` + `Scaffold` (este último para los SnackBar).
Widget _wrap(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

/// Agranda la "pantalla" de prueba para que los paneles entren completos
/// y los taps no fallen por quedar fuera del área visible.
void _pantallaGrande(WidgetTester tester, {double ancho = 1600}) {
  tester.view.physicalSize = Size(ancho, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Busca un `TextField` por el texto de ayuda (hint) de su decoración.
Finder _campoConHint(String hint) {
  return find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.hintText == hint,
  );
}

/// Busca un `TextField` por la etiqueta (label) de su decoración.
Finder _campoConLabel(String label) {
  return find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.labelText == label,
  );
}

/// Busca un `Text` comparando sin distinguir mayúsculas/minúsculas
/// (la etiqueta "Generado" del panel cambió un par de veces de formato).
Finder _textoSinMayusculas(String texto) {
  return find.byWidgetPredicate(
    (w) => w is Text && (w.data ?? '').toLowerCase() == texto.toLowerCase(),
  );
}

/// Busca el campo de CANTIDAD de una denominación (la fila que muestra ese
/// valor, ej. "5,00").
Finder _campoDeDenominacion(String valor) {
  return find.descendant(
    of: find.ancestor(of: find.text(valor), matching: find.byType(Row)).first,
    matching: find.byType(TextField),
  );
}

/// Botón "Cuadrar Caja" del formulario (no el título del panel).
Finder _botonCuadrar() =>
    find.widgetWithText(ElevatedButton, 'Cuadrar Caja');

/// Cuadre de prueba.
CuadreCaja _cuadre(
  String empleado, {
  double monedas = 1,
  double billetes = 2,
}) {
  return CuadreCaja(
    fecha: DateTime(2026, 10, 25, 12, 0),
    usuario: empleado.toLowerCase().replaceAll(' ', ''),
    empleado: empleado,
    rol: 'Vendedor',
    codigo: '1002',
    totalMonedas: monedas,
    totalBilletes: billetes,
  );
}

/// Producto de prueba (fila de la tabla `productos`).
ProductoCatalogo _productoPrueba({
  int id = 9,
  String nombre = 'Anillados',
  String sku = 'AFZ-M847',
  String categoria = 'Papelería',
  double precio = 10,
  int stock = 595,
  int stockMinimo = 100,
  String imagen = 'anillados.png',
}) {
  return ProductoCatalogo(
    id: id,
    nombre: nombre,
    sku: sku,
    categoria: categoria,
    precio: precio,
    stock: stock,
    stockMinimo: stockMinimo,
    imagen: imagen,
  );
}

/// Agrega el producto de prueba "Fotocopias" a la venta.
Future<void> _agregarProducto(WidgetTester tester) async {
  await tester.enterText(
    _campoConHint('Impresión, Fotocopia...'),
    'Fotocopia',
  );
  await tester.pump();
  await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
  await tester.pump();
}

/// Catálogo de productos de prueba (lo mismo que devuelve GET /api/products).
List<ProductoCatalogo> _catalogoPrueba() => const [
      ProductoCatalogo(
        id: 11,
        nombre: 'Impresión Carta',
        sku: 'AFZ-M655',
        categoria: 'Impresiones',
        precio: 0.35,
        stock: 765,
      ),
      ProductoCatalogo(
        id: 14,
        nombre: 'Fotocopias',
        sku: 'AFZ-M633',
        categoria: 'Fotocopias',
        precio: 0.20,
        stock: 575,
      ),
    ];

/// Venta de prueba (fila del Historial).
VentaResumen _ventaPrueba({
  int id = 1,
  String numero = 'V-000001',
  String? cliente = 'Ana Rojas',
  double total = 27.35,
  String estado = 'Completada',
}) {
  return VentaResumen(
    id: id,
    numeroVenta: numero,
    fecha: DateTime(2026, 3, 12, 10, 21),
    vendedor: 'Juan Pérez',
    cliente: cliente,
    subtotal: total,
    impuesto: 0,
    total: total,
    estado: estado,
    metodoPago: 'Efectivo',
    totalProductos: 2,
    totalCantidad: 23,
  );
}

/// Detalle de prueba (lo mismo que devuelve GET /api/sales/:id).
VentaDetalle _detallePrueba() {
  return VentaDetalle(
    venta: VentaResumen(
      id: 1,
      numeroVenta: 'V-000001',
      fecha: DateTime(2026, 3, 12, 10, 21),
      vendedor: 'Javier Arancibia',
      cliente: 'Ana Rojas',
      subtotal: 27.35,
      impuesto: 0,
      total: 27.35,
      estado: 'Completada',
      metodoPago: 'Efectivo',
      totalProductos: 2,
      totalCantidad: 23,
    ),
    items: const [
      ItemVentaDetalle(
        id: 1,
        productoId: 11,
        nombre: 'Impresión Carta',
        sku: 'AFZ-M655',
        cantidad: 21,
        precioUnitario: 0.35,
        subtotal: 7.35,
        tipo: 'Láser',
      ),
      ItemVentaDetalle(
        id: 2,
        productoId: 9,
        nombre: 'Anillados',
        sku: 'AFZ-M847',
        cantidad: 2,
        precioUnitario: 10,
        subtotal: 20,
        tipo: '100 Hojas',
        extras: ['Doble Cara'],
      ),
    ],
    observaciones: 'Entrega el viernes',
    vendedorRol: 'Administrador',
    vendedorCodigo: '1001',
  );
}

void main() {
  // ── Lógica pura: usuarios ────────────────────────────────────────────
  group('empleados_store · usuarios', () {
    test('buscarUsuario encuentra por nombre de usuario (sin distinguir '
        'mayúsculas ni espacios)', () {
      expect(buscarUsuario('admin')?.nombre, 'Javier Arancibia');
      expect(buscarUsuario('  ADMIN ')?.nombre, 'Javier Arancibia');
      expect(buscarUsuario('jperez')?.codigo, '1002');
      expect(buscarUsuario('noexiste'), isNull);
    });

    test('validarCredenciales exige la contraseña correcta', () {
      expect(validarCredenciales('admin', '1234')?.nombre, 'Javier Arancibia');
      expect(validarCredenciales('admin', '0000'), isNull);
      expect(validarCredenciales('nadie', '1234'), isNull);
    });

    test('usuarioParaLogin crea un vendedor cuando el usuario no existe', () {
      final Usuario u = usuarioParaLogin('pedro', '1234');

      expect(u.usuario, 'pedro');
      expect(u.nombre, 'Pedro');
      expect(u.rol, 'Vendedor');
      expect(u.codigo, '1000');
    });

    test('usuarioParaLogin respeta a los usuarios conocidos', () {
      final Usuario u = usuarioParaLogin('mrodriguez', '1234');

      expect(u.nombre, 'María Rodríguez');
      expect(u.rol, 'Cajera');
      expect(u.codigo, '1003');
    });
  });

  // ── Lógica pura: empleados activos ───────────────────────────────────
  group('EmpleadosStore · entradas, salidas y ventas', () {
    setUp(EmpleadosStore.instance.limpiar);
    tearDown(EmpleadosStore.instance.limpiar);

    test('marcarEntrada agrega al empleado y no lo duplica', () {
      final EmpleadosStore store = EmpleadosStore.instance;
      final Usuario jperez = buscarUsuario('jperez')!;

      expect(store.activos, isEmpty);
      expect(store.marcarEntrada(jperez), isTrue);
      expect(store.activos.length, 1);
      expect(store.estaActivo('jperez'), isTrue);

      // La segunda vez no se agrega de nuevo.
      expect(store.marcarEntrada(jperez), isFalse);
      expect(store.activos.length, 1);
    });

    test('porUsuario y porCodigo ubican al empleado activo', () {
      final EmpleadosStore store = EmpleadosStore.instance;
      store.marcarEntrada(buscarUsuario('mrodriguez')!);

      expect(store.porUsuario('MRODRIGUEZ')?.nombre, 'María Rodríguez');
      expect(store.porUsuario('nadie'), isNull);
      expect(store.porCodigo('1003')?.nombre, 'María Rodríguez');
      expect(store.porCodigo('9999'), isNull);
      expect(store.porCodigo(''), isNull);
    });

    test('marcarSalida quita al empleado y devuelve false si no estaba', () {
      final EmpleadosStore store = EmpleadosStore.instance;
      store.marcarEntrada(buscarUsuario('admin')!);

      expect(store.marcarSalida('admin'), isTrue);
      expect(store.estaActivo('admin'), isFalse);
      expect(store.marcarSalida('admin'), isFalse);
    });

    test('sumarVenta acumula en el generado de hoy del empleado activo', () {
      final EmpleadosStore store = EmpleadosStore.instance;
      store.marcarEntrada(buscarUsuario('jperez')!);

      store.sumarVenta('jperez', 10.5);
      store.sumarVenta('jperez', 4.25);

      expect(store.porUsuario('jperez')!.generadoHoy, closeTo(14.75, 0.001));
      // Un usuario que no está activo no altera la lista.
      store.sumarVenta('nadie', 100);
      expect(store.activos.length, 1);
    });

    test('notifica a los listeners al cambiar', () {
      final EmpleadosStore store = EmpleadosStore.instance;
      int avisos = 0;
      void listener() => avisos++;
      store.addListener(listener);
      addTearDown(() => store.removeListener(listener));

      store.marcarEntrada(buscarUsuario('jperez')!);
      expect(avisos, 1);
      store.marcarSalida('jperez');
      expect(avisos, 2);
    });
  });

  // ── Login ────────────────────────────────────────────────────────────
  group('LoginScreen', () {
    setUp(EmpleadosStore.instance.limpiar);
    tearDown(EmpleadosStore.instance.limpiar);

    testWidgets('muestra los campos y el botón de inicio de sesión', (
      tester,
    ) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      expect(find.text('Bienvenido'), findsOneWidget);
      expect(_campoConLabel('Usuario'), findsOneWidget);
      expect(_campoConLabel('Contraseña'), findsOneWidget);
      expect(find.text('INICIAR SESIÓN'), findsOneWidget);
    });

    testWidgets('avisa cuando faltan datos (y no navega)', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      await tester.tap(find.text('INICIAR SESIÓN'));
      await tester.pump();

      expect(
        find.text('Por favor, completa todos los campos'),
        findsOneWidget,
      );
    });

    testWidgets('el mensaje de error desaparece al escribir', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      await tester.tap(find.text('INICIAR SESIÓN'));
      await tester.pump();
      expect(
        find.text('Por favor, completa todos los campos'),
        findsOneWidget,
      );

      await tester.enterText(_campoConLabel('Usuario'), 'admin');
      await tester.pump();

      expect(find.text('Por favor, completa todos los campos'), findsNothing);
    });
  });

  // ── Panel "Nueva Venta" ──────────────────────────────────────────────
  group('NuevaVentaPanel', () {
    setUp(() {
      EmpleadosStore.instance.limpiar();
      ProductosStore.instance.sembrarParaPruebas(_catalogoPrueba());
      VentasStore.instance.limpiarParaPruebas();
    });
    tearDown(() {
      EmpleadosStore.instance.limpiar();
      ProductosStore.instance.limpiarParaPruebas();
      VentasStore.instance.limpiarParaPruebas();
    });

    testWidgets('muestra el formulario vacío y el total en cero', (
      tester,
    ) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(
        _wrap(const NuevaVentaPanel(cargarDatos: false)),
      );

      expect(find.text('Nueva Venta'), findsOneWidget);
      expect(find.text('N° Automático'), findsOneWidget);
      expect(find.text('TOTAL'), findsOneWidget);
      expect(find.text('0,00 Bs.'), findsOneWidget);
      expect(
        find.text('Busca un producto para agregarlo a la venta'),
        findsOneWidget,
      );
      expect(find.text('Vender'), findsOneWidget);
      expect(find.text('MÉTODO DE PAGO'), findsOneWidget);
      expect(find.text('VENDEDOR'), findsOneWidget);
    });

    testWidgets('pide el código de 4 dígitos al vender', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(
        _wrap(const NuevaVentaPanel(cargarDatos: false)),
      );

      await _agregarProducto(tester);
      await tester.tap(find.text('Vender'));
      await tester.pump();

      expect(
        find.text('Ingresa el código de 4 dígitos de quien realizó la venta'),
        findsOneWidget,
      );
    });

    testWidgets('avisa si el código no corresponde a un empleado activo', (
      tester,
    ) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(
        _wrap(const NuevaVentaPanel(cargarDatos: false)),
      );

      await _agregarProducto(tester);
      await tester.enterText(_campoConHint('0000'), '9999');
      await tester.tap(find.text('Vender'));
      await tester.pump();

      expect(
        find.text('El código 9999 no corresponde a un empleado activo'),
        findsOneWidget,
      );
    });

    testWidgets('agrega un producto del catálogo y suma el total', (
      tester,
    ) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(
        _wrap(const NuevaVentaPanel(cargarDatos: false)),
      );

      await tester.enterText(
        _campoConHint('Impresión, Fotocopia...'),
        'Fotocopia',
      );
      await tester.pump();

      // Aparece la lista de resultados (el ícono + solo existe ahí).
      expect(find.byIcon(Icons.add_circle_outline_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pump();

      expect(find.text('Fotocopias'), findsOneWidget);
      expect(
        find.text('Busca un producto para agregarlo a la venta'),
        findsNothing,
      );
      // El total y el subtotal del ítem muestran 0,20 Bs.
      expect(find.text('0,20 Bs.'), findsNWidgets(2));
    });

    testWidgets('muestra al vendedor dueño del código de 4 dígitos', (
      tester,
    ) async {
      _pantallaGrande(tester);
      EmpleadosStore.instance.marcarEntrada(buscarUsuario('jperez')!);

      await tester.pumpWidget(
        _wrap(const NuevaVentaPanel(cargarDatos: false)),
      );
      await tester.enterText(_campoConHint('0000'), '1002');
      await tester.pump();

      expect(find.text('Juan Pérez'), findsOneWidget);
      expect(find.text('Vendedor'), findsOneWidget);
    });
  });

  // ── Panel "Empleados Activos" ────────────────────────────────────────
  group('EmpleadosActivosPanel', () {
    setUp(EmpleadosStore.instance.limpiar);
    tearDown(EmpleadosStore.instance.limpiar);

    testWidgets('muestra el estado vacío y los botones', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_wrap(const EmpleadosActivosPanel()));

      expect(find.text('Empleados Activos'), findsOneWidget);
      expect(find.text('No hay empleados activos'), findsOneWidget);
      expect(find.text('Marcar Entrada'), findsOneWidget);
      expect(find.text('Marcar Salida'), findsOneWidget);
    });

    testWidgets('lista a los activos con lo generado hoy', (tester) async {
      _pantallaGrande(tester);
      EmpleadosStore.instance.marcarEntrada(buscarUsuario('jperez')!);
      EmpleadosStore.instance.sumarVenta('jperez', 12.5);

      await tester.pumpWidget(_wrap(const EmpleadosActivosPanel()));
      await tester.pump();

      expect(find.text('No hay empleados activos'), findsNothing);
      expect(find.text('Juan Pérez'), findsOneWidget);
      expect(find.text('Vendedor'), findsOneWidget);
      expect(_textoSinMayusculas('Generado'), findsOneWidget);
      expect(find.text('12,50 Bs.'), findsOneWidget);
    });

    testWidgets('marcar salida sin selección avisa al usuario', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_wrap(const EmpleadosActivosPanel()));

      await tester.tap(find.text('Marcar Salida'));
      await tester.pump();

      expect(find.text('Selecciona un empleado de la lista'), findsOneWidget);
    });

    testWidgets('marcar entrada valida credenciales y registra al empleado', (
      tester,
    ) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_wrap(const EmpleadosActivosPanel()));

      await tester.tap(find.text('Marcar Entrada'));
      await tester.pumpAndSettle();
      expect(find.text('Registrar Entrada'), findsOneWidget);

      // Credenciales incorrectas: no se registra.
      await tester.enterText(find.byType(TextField).first, 'jperez');
      await tester.enterText(find.byType(TextField).last, '0000');
      await tester.tap(find.text('Confirmar'));
      await tester.pump();

      expect(find.text('Usuario o contraseña incorrectos'), findsOneWidget);
      expect(EmpleadosStore.instance.estaActivo('jperez'), isFalse);

      // Credenciales correctas: entra a la lista.
      await tester.enterText(find.byType(TextField).last, '1234');
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();

      expect(find.text('Registrar Entrada'), findsNothing);
      expect(EmpleadosStore.instance.estaActivo('jperez'), isTrue);
      expect(find.text('Juan Pérez'), findsOneWidget);
      expect(find.text('Entrada registrada'), findsOneWidget);
    });

    testWidgets('seleccionar y marcar salida pide la contraseña', (
      tester,
    ) async {
      _pantallaGrande(tester);
      EmpleadosStore.instance.marcarEntrada(buscarUsuario('jperez')!);

      await tester.pumpWidget(_wrap(const EmpleadosActivosPanel()));
      await tester.pump();

      // Selecciona la fila del empleado.
      await tester.tap(find.text('Juan Pérez'));
      await tester.pump();

      await tester.tap(find.text('Marcar Salida'));
      await tester.pumpAndSettle();

      expect(find.text('Registrar Salida'), findsOneWidget);
      expect(find.text('jperez'), findsOneWidget);

      // Contraseña incorrecta -> error dentro del diálogo.
      await tester.enterText(find.byType(TextField).last, 'mal');
      await tester.tap(find.text('Confirmar'));
      await tester.pump();

      expect(find.text('Contraseña incorrecta'), findsOneWidget);
      expect(EmpleadosStore.instance.estaActivo('jperez'), isTrue);

      // Contraseña correcta -> sale de la lista.
      await tester.enterText(find.byType(TextField).last, '1234');
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();

      expect(find.text('Registrar Salida'), findsNothing);
      expect(EmpleadosStore.instance.estaActivo('jperez'), isFalse);
      expect(find.text('No hay empleados activos'), findsOneWidget);
    });
  });

  // ── Pantalla de Ventas ───────────────────────────────────────────────
  group('VentasScreen', () {
    setUp(EmpleadosStore.instance.limpiar);
    tearDown(EmpleadosStore.instance.limpiar);

    testWidgets('en pantalla ancha muestra los paneles en fila', (
      tester,
    ) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_wrap(const VentasScreen()));

      expect(find.byType(NuevaVentaPanel), findsOneWidget);
      expect(find.byType(EmpleadosActivosPanel), findsOneWidget);
      expect(find.text('Nueva Venta'), findsOneWidget);
      expect(find.text('Empleados Activos'), findsOneWidget);
    });

    testWidgets('en pantalla angosta apila los paneles', (tester) async {
      _pantallaGrande(tester, ancho: 700);
      await tester.pumpWidget(_wrap(const VentasScreen()));

      expect(find.byType(NuevaVentaPanel), findsOneWidget);
      expect(find.byType(EmpleadosActivosPanel), findsOneWidget);
      expect(find.text('Nueva Venta'), findsOneWidget);
      expect(find.text('Empleados Activos'), findsOneWidget);
    });
  });

  // ── Historial de cuadres de caja ─────────────────────────────────────
  group('CuadresCajaStore', () {
    setUp(CuadresCajaStore.instance.limpiar);
    tearDown(CuadresCajaStore.instance.limpiar);

    test('calcula el total y formatea la hora y la fecha', () {
      final CuadreCaja c = CuadreCaja(
        fecha: DateTime(2026, 10, 25, 9, 5),
        usuario: 'jperez',
        empleado: 'Juan Pérez',
        rol: 'Vendedor',
        codigo: '1002',
        totalMonedas: 29.90,
        totalBilletes: 550.00,
      );

      expect(c.total, closeTo(579.90, 0.001));
      expect(c.hora, '09:05');
      expect(c.fechaCorta, '25/10/2026');
    });

    test('registrar deja el cuadre más reciente arriba', () {
      final CuadresCajaStore store = CuadresCajaStore.instance;
      expect(store.historial, isEmpty);

      store.registrar(_cuadre('Primero'));
      store.registrar(_cuadre('Segundo'));

      expect(store.historial.length, 2);
      expect(store.historial.first.empleado, 'Segundo');
      expect(store.historial.last.empleado, 'Primero');
    });
  });

  // ── Sección Cuadrar Caja ─────────────────────────────────────────────
  group('CuadrarCajaScreen', () {
    setUp(() {
      EmpleadosStore.instance.limpiar();
      CuadresCajaStore.instance.limpiar();
    });
    tearDown(() {
      EmpleadosStore.instance.limpiar();
      CuadresCajaStore.instance.limpiar();
    });

    testWidgets('muestra el conteo, el efectivo, el historial y los activos', (
      tester,
    ) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_wrap(const CuadrarCajaScreen()));

      // 'Cuadrar Caja' aparece 2 veces: el título del panel y el botón.
      expect(find.text('Cuadrar Caja'), findsNWidgets(2));
      expect(find.text('MONEDAS'), findsOneWidget);
      expect(find.text('BILLETES'), findsOneWidget);
      expect(find.text('Valor'), findsNWidgets(2));
      expect(find.text('Cantidad'), findsNWidgets(2));
      expect(find.text('Total Monedas'), findsOneWidget);
      expect(find.text('Total Billetes'), findsOneWidget);
      expect(find.text('EFECTIVO CONTADO'), findsOneWidget);
      expect(find.text('CÓDIGO DE EMPLEADO'), findsOneWidget);
      expect(find.text('Historial de cuadres'), findsOneWidget);
      expect(find.text('Empleados Activos'), findsOneWidget);
      // Sin cantidades contadas, todo está en cero.
      expect(find.text('Bs 0,00'), findsWidgets);
    });

    testWidgets('suma las cantidades contadas', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_wrap(const CuadreCajaPanel()));

      // 3 × 5,00 = 15,00  y  2 × 2,00 = 4,00  →  19,00
      await tester.enterText(_campoDeDenominacion('5,00'), '3');
      await tester.enterText(_campoDeDenominacion('2,00'), '2');
      await tester.pump();

      expect(find.text('Bs 15,00'), findsOneWidget); // total de la fila
      expect(find.text('Bs 19,00'), findsNWidgets(2)); // total monedas + efectivo
    });

    testWidgets('pide el código de 4 dígitos al cuadrar', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_wrap(const CuadreCajaPanel()));

      await tester.tap(_botonCuadrar());
      await tester.pump();

      expect(
        find.text(
          'Ingresa el código de 4 dígitos del empleado que cuadra la caja',
        ),
        findsOneWidget,
      );
      expect(CuadresCajaStore.instance.historial, isEmpty);
    });

    testWidgets('avisa si el código no es de un empleado activo', (
      tester,
    ) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_wrap(const CuadreCajaPanel()));

      await tester.enterText(_campoConHint('0000'), '9999');
      await tester.tap(_botonCuadrar());
      await tester.pump();

      expect(
        find.text('El código 9999 no corresponde a un empleado activo'),
        findsOneWidget,
      );
      expect(CuadresCajaStore.instance.historial, isEmpty);
    });

    testWidgets('registra el cuadre con el código de un empleado activo', (
      tester,
    ) async {
      _pantallaGrande(tester);
      EmpleadosStore.instance.marcarEntrada(buscarUsuario('jperez')!);

      await tester.pumpWidget(
        _wrap(
          const SingleChildScrollView(
            child: Column(
              children: [CuadreCajaPanel(), HistorialCuadres()],
            ),
          ),
        ),
      );

      await tester.enterText(_campoDeDenominacion('5,00'), '3');
      await tester.pump();
      await tester.enterText(_campoConHint('0000'), '1002');
      await tester.tap(_botonCuadrar());
      await tester.pump();

      expect(
        find.text('Caja cuadrada: Bs 15,00 — Juan Pérez'),
        findsOneWidget,
      );

      // Queda registrado en el historial (con la hora y el empleado).
      final CuadreCaja registrado = CuadresCajaStore.instance.historial.first;
      expect(registrado.empleado, 'Juan Pérez');
      expect(registrado.codigo, '1002');
      expect(registrado.total, closeTo(15.00, 0.001));
      expect(find.text('1 cuadre'), findsOneWidget);
      expect(find.text('Juan Pérez'), findsOneWidget);
      expect(find.text('Bs 15,00'), findsOneWidget);

      // El conteo y el código quedan limpios para el siguiente cuadre.
      final TextField cantidad = tester.widget<TextField>(
        _campoDeDenominacion('5,00'),
      );
      final TextField codigo = tester.widget<TextField>(_campoConHint('0000'));
      expect(cantidad.controller!.text, isEmpty);
      expect(codigo.controller!.text, isEmpty);
    });

    testWidgets('el historial se pagina de a 5', (tester) async {
      _pantallaGrande(tester);
      for (int i = 1; i <= 7; i++) {
        CuadresCajaStore.instance.registrar(_cuadre('Empleado $i'));
      }

      await tester.pumpWidget(_wrap(const HistorialCuadres()));
      await tester.pump();

      expect(find.text('Mostrando 1-5 de 7'), findsOneWidget);
      expect(find.text('Empleado 7'), findsOneWidget); // el más reciente
      expect(find.text('Empleado 2'), findsNothing); // está en la página 2

      await tester.tap(find.text('Siguiente'));
      await tester.pump();

      expect(find.text('Mostrando 6-7 de 7'), findsOneWidget);
      expect(find.text('Empleado 2'), findsOneWidget);
      expect(find.text('Empleado 1'), findsOneWidget);
      expect(find.text('Empleado 7'), findsNothing);

      await tester.tap(find.text('Anterior'));
      await tester.pump();

      expect(find.text('Mostrando 1-5 de 7'), findsOneWidget);
      expect(find.text('Empleado 7'), findsOneWidget);
    });

    testWidgets('sin cuadres muestra el estado vacío', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_wrap(const HistorialCuadres()));

      expect(find.text('Aún no hay cuadres registrados'), findsOneWidget);
      expect(find.text('Sin cuadres'), findsOneWidget);
      expect(find.text('0 cuadres'), findsOneWidget);
    });

    testWidgets('en pantalla angosta apila los paneles', (tester) async {
      _pantallaGrande(tester, ancho: 700);
      await tester.pumpWidget(_wrap(const CuadrarCajaScreen()));

      expect(find.text('MONEDAS'), findsOneWidget);
      expect(find.text('BILLETES'), findsOneWidget);
      expect(find.text('Historial de cuadres'), findsOneWidget);
      expect(find.text('Empleados Activos'), findsOneWidget);
    });
  });

  // ── Historial de ventas (base de datos) ──────────────────────────────
  group('HistorialVentasTabla', () {
    testWidgets('muestra las ventas y el ojo abre el detalle', (tester) async {
      _pantallaGrande(tester);
      VentaResumen? vista;

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            height: 800,
            child: HistorialVentasTabla(
              ventas: [_ventaPrueba()],
              cargando: false,
              error: null,
              onRefrescar: () async {},
              onVer: (v) => vista = v,
            ),
          ),
        ),
      );

      expect(find.text('V-000001'), findsOneWidget);
      expect(find.text('Ana Rojas'), findsOneWidget);
      expect(find.text('Juan Pérez'), findsOneWidget);
      expect(find.text('Bs 27,35'), findsOneWidget);
      expect(find.text('Completada'), findsOneWidget);

      await tester.tap(find.byTooltip('Ver detalle'));
      await tester.pump();

      expect(vista?.numeroVenta, 'V-000001');
      expect(vista?.cliente, 'Ana Rojas');
    });

    testWidgets('sin ventas muestra el estado vacío', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            height: 700,
            child: HistorialVentasTabla(
              ventas: const [],
              cargando: false,
              error: null,
            ),
          ),
        ),
      );

      expect(find.text('Aún no hay ventas registradas'), findsOneWidget);
      expect(find.text('Sin ventas'), findsOneWidget);
      expect(find.text('0 ventas'), findsOneWidget);
    });

    testWidgets('con error de conexión ofrece reintentar', (tester) async {
      _pantallaGrande(tester);
      int reintentos = 0;

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            height: 700,
            child: HistorialVentasTabla(
              ventas: const [],
              cargando: false,
              error: 'No se pudo conectar con el servidor',
              onRefrescar: () async => reintentos++,
            ),
          ),
        ),
      );

      expect(
        find.text('No se pudo conectar con el servidor'),
        findsOneWidget,
      );

      await tester.tap(find.text('Reintentar'));
      await tester.pump();

      expect(reintentos, 1);
    });

    testWidgets('pagina las ventas de a 5', (tester) async {
      _pantallaGrande(tester);
      final List<VentaResumen> ventas = [
        for (int i = 1; i <= 7; i++)
          _ventaPrueba(
            id: i,
            numero: 'V-00000$i',
            cliente: 'Cliente $i',
          ),
      ];

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            height: 800,
            child: HistorialVentasTabla(
              ventas: ventas,
              cargando: false,
              error: null,
              porPagina: 5,
            ),
          ),
        ),
      );

      expect(find.text('Mostrando 1-5 de 7'), findsOneWidget);
      expect(find.text('V-000001'), findsOneWidget);
      expect(find.text('V-000006'), findsNothing);

      await tester.tap(find.text('Siguiente'));
      await tester.pump();

      expect(find.text('Mostrando 6-7 de 7'), findsOneWidget);
      expect(find.text('V-000006'), findsOneWidget);
      expect(find.text('V-000001'), findsNothing);

      await tester.tap(find.text('Anterior'));
      await tester.pump();

      expect(find.text('Mostrando 1-5 de 7'), findsOneWidget);
      expect(find.text('V-000001'), findsOneWidget);
    });
  });

  group('HistorialScreen', () {
    setUp(() => VentasStore.instance.sembrarParaPruebas([_ventaPrueba()]));
    tearDown(VentasStore.instance.limpiarParaPruebas);

    testWidgets('la tabla ocupa todo el alto disponible', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(
        _wrap(const HistorialScreen(autoCargar: false)),
      );

      expect(find.text('Historial de ventas'), findsOneWidget);
      expect(find.text('V-000001'), findsOneWidget);

      final double altoTabla = tester
          .getSize(find.byType(HistorialVentasTabla))
          .height;
      final double altoPantalla = tester.getSize(find.byType(Scaffold)).height;

      expect(altoTabla, greaterThan(altoPantalla * 0.7));
    });
  });

  group('DetalleVentaDialog', () {
    testWidgets('muestra el formulario de la venta en modo consulta', (
      tester,
    ) async {
      _pantallaGrande(tester);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => DetalleVentaDialog(
                      ventaId: 1,
                      resumen: _ventaPrueba(),
                      detalle: _detallePrueba(),
                    ),
                  ),
                  child: const Text('Abrir detalle'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir detalle'));
      await tester.pumpAndSettle();

      expect(find.text('Detalle de venta'), findsOneWidget);
      expect(find.text('N° V-000001'), findsOneWidget);
      expect(find.text('VENDEDOR'), findsOneWidget);
      expect(find.text('CLIENTE'), findsOneWidget);
      expect(find.text('Impresión Carta'), findsOneWidget);
      expect(find.text('Anillados'), findsOneWidget);
      expect(find.text('CANTIDAD'), findsNWidgets(2));
      expect(find.text('PRECIO'), findsNWidgets(2));
      expect(find.text('SUBTOTAL'), findsNWidgets(2));
      expect(find.text('Bs 27,35'), findsWidgets);
      expect(find.text('Entrega el viernes'), findsOneWidget);
      expect(find.text('Doble Cara'), findsOneWidget);

      await tester.tap(find.text('Cerrar').last);
      await tester.pumpAndSettle();

      expect(find.text('Detalle de venta'), findsNothing);
    });
  });

  // ── Catálogo de productos (base de datos) ────────────────────────────
  group('ProductoCatalogo', () {
    test('interpreta las columnas de la tabla productos', () {
      final ProductoCatalogo p = ProductoCatalogo.fromJson({
        'id': 12,
        'nombre': 'Impresión Oficio',
        'sku': 'AFZ-M653',
        'categoria': 'Impresiones',
        'precio': '0.50',
        'stock': 0,
        'stock_minimo': 100,
        'imagen': 'impresiones.png',
        'activo': 1,
      });

      expect(p.id, 12);
      expect(p.nombre, 'Impresión Oficio');
      expect(p.precio, closeTo(0.50, 0.001));
      expect(p.stock, 0);
      expect(p.stockMinimo, 100);
      expect(p.estadoTexto, 'Agotado');
      expect(p.rutaImagen, 'assets/images/impresiones.png');
      expect(p.activo, isTrue);
    });

    test('calcula el estado según el stock mínimo', () {
      expect(_productoPrueba(stock: 0).estadoTexto, 'Agotado');
      expect(
        _productoPrueba(stock: 40, stockMinimo: 100).estadoTexto,
        'Stock bajo',
      );
      expect(
        _productoPrueba(stock: 150, stockMinimo: 100).estadoTexto,
        'Disponible',
      );
      expect(_productoPrueba(imagen: '').rutaImagen, isNull);
    });
  });

  group('ProductosScreen', () {
    setUp(() {
      ProductosStore.instance.sembrarParaPruebas([
        _productoPrueba(),
        _productoPrueba(
          id: 12,
          nombre: 'Impresión Oficio',
          sku: 'AFZ-M653',
          categoria: 'Impresiones',
          precio: 0.50,
          stock: 0,
          stockMinimo: 100,
          imagen: 'impresiones.png',
        ),
      ]);
    });
    tearDown(ProductosStore.instance.limpiarParaPruebas);

    testWidgets('muestra las tarjetas con precio, estado y botones', (
      tester,
    ) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(
        _wrap(const ProductosScreen(autoCargar: false)),
      );

      expect(find.text('Productos'), findsOneWidget);
      expect(find.text('2 productos'), findsOneWidget);
      expect(find.text('Anillados'), findsOneWidget);
      expect(find.text('Impresión Oficio'), findsOneWidget);
      expect(find.text('Bs 10,00'), findsOneWidget);
      expect(find.text('Bs 0,50'), findsOneWidget);
      expect(find.text('Agotado'), findsOneWidget);
      expect(find.text('Disponible'), findsOneWidget);
      expect(find.text('Agregar'), findsNWidgets(2));
      expect(find.text('Detalles'), findsNWidgets(2));
    });

    testWidgets('filtra por categoría con los chips', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(
        _wrap(const ProductosScreen(autoCargar: false)),
      );

      await tester.tap(find.text('Impresiones'));
      await tester.pump();

      expect(find.text('Anillados'), findsNothing);
      expect(find.text('Impresión Oficio'), findsOneWidget);
      expect(find.text('1 producto'), findsOneWidget);

      await tester.tap(find.text('Todo'));
      await tester.pump();

      expect(find.text('Anillados'), findsOneWidget);
      expect(find.text('2 productos'), findsOneWidget);
    });

    testWidgets('Detalles abre la ficha del producto', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(
        _wrap(const ProductosScreen(autoCargar: false)),
      );

      await tester.tap(find.text('Detalles').first);
      await tester.pumpAndSettle();

      expect(find.text('Detalles del producto'), findsOneWidget);
      expect(find.text('Stock actual'), findsOneWidget);
      expect(find.text('Stock mínimo'), findsOneWidget);
      expect(find.text('595 unidades'), findsOneWidget);
      expect(find.text('100 unidades'), findsOneWidget);
      expect(find.text('Agregar stock'), findsOneWidget);
    });

    testWidgets('Agregar abre el registro de stock y valida la cantidad', (
      tester,
    ) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(
        _wrap(const ProductosScreen(autoCargar: false)),
      );

      await tester.tap(find.text('Agregar').first);
      await tester.pumpAndSettle();

      expect(find.text('Agregar stock'), findsOneWidget);
      expect(find.text('QUEDARÁ EN'), findsOneWidget);
      expect(find.text('MOTIVO'), findsOneWidget);

      // Vista previa: 595 + 25 = 620.
      await tester.enterText(_campoConHint('Ej. 100'), '25');
      await tester.pump();
      expect(find.text('620'), findsOneWidget);

      // Sin cantidad no se envía nada al backend.
      await tester.enterText(_campoConHint('Ej. 100'), '');
      await tester.tap(find.text('Registrar'));
      await tester.pump();

      expect(
        find.text('Ingresa una cantidad mayor a cero'),
        findsOneWidget,
      );
    });
  });
}
