import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_summary.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_table.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Sección Inventario → Stock.
class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _encabezado(context),
          const SizedBox(height: 20),
          const StockSummaryCard(productos: kProductos),
          const SizedBox(height: 20),
          const StockTableCard(productos: kProductos),
        ],
      ),
    );
  }

  Widget _encabezado(BuildContext context) {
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
              'Inventario',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: kTextPrimary,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Gestión de productos y stock',
              style: TextStyle(fontSize: 13, color: kTextSecondary),
            ),
          ],
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            StockActionButton(
              label: 'Importar',
              icon: Icons.file_download_outlined,
              onPressed: () => _importar(context),
            ),
            StockActionButton(
              label: 'Exportar',
              icon: Icons.file_upload_outlined,
              onPressed: () => _exportar(context),
            ),
            StockActionButton(
              label: 'Nuevo Producto',
              icon: Icons.add_rounded,
              filled: true,
              onPressed: () => _nuevoProducto(context),
            ),
          ],
        ),
      ],
    );
  }

  // ── CSV de los productos (mismas columnas que la tabla) ────────────
  String _csv() {
    final buffer = StringBuffer()
      ..writeln('Producto,Categoria,SKU,Ingreso,Stock,Estado,Precio');
    for (final p in kProductos) {
      buffer.writeln(
        '${p.nombre},${p.categoria},${p.sku},${p.incoming},'
        '${p.stock},${stockEstadoInfo(p.estado).texto},'
        '${p.precio.toStringAsFixed(2)}',
      );
    }
    return buffer.toString();
  }

  // ── Exportar: muestra el CSV y lo copia al portapapeles ────────────
  void _exportar(BuildContext context) {
    final csv = _csv();
    final messenger = ScaffoldMessenger.of(context);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Exportar inventario'),
        content: SizedBox(
          width: 540,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Este es el CSV que se exportará (respeta los filtros '
                'aplicados en la tabla).',
                style: TextStyle(fontSize: 13, color: kTextSecondary),
              ),
              const SizedBox(height: 12),
              Container(
                height: 220,
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: kBorderColor),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    csv,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      fontFamily: 'monospace',
                      color: kTextPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: csv));
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              messenger.showSnackBar(
                const SnackBar(content: Text('CSV copiado al portapapeles')),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Copiar CSV'),
          ),
        ],
      ),
    );
  }

  // ── Importar: formato esperado ─────────────────────────────────────
  void _importar(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Importar inventario'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sube un archivo CSV con EXACTAMENTE estas columnas '
                '(la misma plantilla del Exportar):',
                style: TextStyle(fontSize: 13, color: kTextSecondary),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: kBorderColor),
                ),
                child: const Text(
                  'Producto,Categoria,SKU,Ingreso,Stock,Estado,Precio\n'
                  'Anillados,Papelería,AFZ-M847,478,595,Disponible,43.47',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    fontFamily: 'monospace',
                    color: kTextPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Antes de guardar se valida: SKU duplicado, categoría '
                'inexistente y números negativos.',
                style: TextStyle(fontSize: 12.5, color: kTextSecondary),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              messenger.showSnackBar(
                const SnackBar(
                  content: Text(
                    'La subida del archivo se activará al conectar el backend',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.upload_file_rounded, size: 18),
            label: const Text('Elegir archivo'),
          ),
        ],
      ),
    );
  }

  void _nuevoProducto(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('El formulario de producto se activará con el backend'),
      ),
    );
  }
}

