const { pool } = require('../config/db');

const ESTADOS_VALIDOS = ['Completada', 'Pendiente', 'Anulada'];
const METODOS_PAGO_VALIDOS = ['Efectivo', 'Tarjeta', 'Transferencia', 'QR', 'Mixto'];

// ── Utilidades ────────────────────────────────────────────────────────────

function aNumero(valor, porDefecto = NaN) {
  if (valor === null || valor === undefined || valor === '') return porDefecto;
  const numero = Number(String(valor).replace(',', '.'));
  return Number.isFinite(numero) ? numero : porDefecto;
}

function redondear(valor) {
  return Math.round((valor + Number.EPSILON) * 100) / 100;
}

/** Convierte la columna JSON `extras` en un array (mysql2 puede devolver texto). */
function normalizarExtras(extras) {
  if (extras === null || extras === undefined) return [];
  if (Array.isArray(extras)) return extras;
  try {
    const parsed = JSON.parse(extras);
    if (Array.isArray(parsed)) return parsed;
    return parsed === null ? [] : [String(parsed)];
  } catch (_) {
    return [];
  }
}

/** Genera un número de venta libre con el formato `V-000001`. */
async function generarNumeroVenta(connection) {
  const [rows] = await connection.query(
    'SELECT COALESCE(MAX(id), 0) + 1 AS siguiente FROM ventas'
  );
  let consecutivo = Number(rows[0].siguiente) || 1;

  for (let intento = 0; intento < 50; intento += 1) {
    const numero = `V-${String(consecutivo).padStart(6, '0')}`;
    const [existe] = await connection.query(
      'SELECT id FROM ventas WHERE numero_venta = ?',
      [numero]
    );
    if (existe.length === 0) return numero;
    consecutivo += 1;
  }

  return `V-${Date.now()}`;
}

/**
 * Resuelve al vendedor contra la tabla `usuarios` (la FK de `ventas` es
 * obligatoria). La app solo conoce el código de 4 dígitos del empleado, así
 * que se acepta `vendedor_codigo` además de `vendedor_id`.
 */
async function resolverVendedor(connection, { vendedor_id, vendedor_codigo }) {
  const id = parseInt(vendedor_id, 10);
  if (Number.isFinite(id) && id > 0) {
    const [rows] = await connection.query(
      'SELECT id, usuario, nombre, rol, codigo FROM usuarios WHERE id = ?',
      [id]
    );
    if (rows.length > 0) return rows[0];
  }

  const codigo = (vendedor_codigo || '').toString().trim();
  if (codigo.length > 0) {
    const [rows] = await connection.query(
      'SELECT id, usuario, nombre, rol, codigo FROM usuarios WHERE codigo = ?',
      [codigo]
    );
    if (rows.length > 0) return rows[0];
  }

  return null;
}

const SELECT_RESUMEN = `
  SELECT v.id, v.numero_venta, v.fecha_venta, v.vendedor_id, v.vendedor_nombre,
         v.cliente, v.subtotal, v.impuesto, v.total, v.estado, v.metodo_pago,
         v.observaciones,
         COALESCE(d.total_productos, 0) AS total_productos,
         COALESCE(d.total_cantidad, 0) AS total_cantidad
  FROM ventas v
  LEFT JOIN (
    SELECT venta_id, COUNT(*) AS total_productos, SUM(cantidad) AS total_cantidad
    FROM detalle_venta
    GROUP BY venta_id
  ) d ON d.venta_id = v.id
`;

// ── POST /api/sales ───────────────────────────────────────────────────────
exports.createSale = async (req, res) => {
  let connection;
  try {
    const {
      numero_venta,
      vendedor_id,
      vendedor_codigo,
      cliente,
      impuesto,
      metodo_pago,
      observaciones,
      estado,
      items,
    } = req.body;

    if (!Array.isArray(items) || items.length === 0) {
      return res
        .status(400)
        .json({ error: 'La venta debe tener al menos un producto' });
    }

    // 1) Validar los ítems recibidos.
    const itemsNormalizados = [];
    for (const item of items) {
      const productoId = parseInt(item.producto_id, 10);
      const cantidad = parseInt(item.cantidad, 10);
      const precioUnitario = aNumero(
        item.precio_unitario !== undefined ? item.precio_unitario : item.precio
      );

      if (
        !Number.isFinite(productoId) ||
        productoId <= 0 ||
        !Number.isFinite(cantidad) ||
        cantidad <= 0 ||
        !Number.isFinite(precioUnitario) ||
        precioUnitario < 0
      ) {
        return res
          .status(400)
          .json({ error: 'Hay productos con datos incompletos en la venta' });
      }

      itemsNormalizados.push({
        producto_id: productoId,
        cantidad,
        precio_unitario: redondear(precioUnitario),
        tipo_producto: item.tipo_producto || item.tipo || null,
        extras: normalizarExtras(item.extras),
      });
    }

    connection = await pool.getConnection();
    await connection.beginTransaction();

    // 2) Vendedor real (la FK de `ventas` apunta a `usuarios`).
    const vendedor = await resolverVendedor(connection, {
      vendedor_id,
      vendedor_codigo,
    });

    if (!vendedor) {
      await connection.rollback();
      return res.status(400).json({
        error: 'El código del vendedor no corresponde a un empleado registrado',
      });
    }

    // 3) Productos reales (nombre, SKU y stock salen de la base de datos).
    const ids = [...new Set(itemsNormalizados.map((i) => i.producto_id))];
    const [productos] = await connection.query(
      `SELECT id, sku, nombre, stock FROM productos
       WHERE id IN (${ids.map(() => '?').join(', ')})`,
      ids
    );
    const productosPorId = new Map(productos.map((p) => [p.id, p]));

    const cantidadesPorProducto = new Map();
    for (const item of itemsNormalizados) {
      cantidadesPorProducto.set(
        item.producto_id,
        (cantidadesPorProducto.get(item.producto_id) || 0) + item.cantidad
      );
    }

    for (const [productoId, cantidad] of cantidadesPorProducto) {
      const producto = productosPorId.get(productoId);
      if (!producto) {
        await connection.rollback();
        return res
          .status(400)
          .json({ error: `El producto #${productoId} no existe` });
      }
      if (Number(producto.stock) < cantidad) {
        await connection.rollback();
        return res.status(400).json({
          error: `Stock insuficiente de ${producto.nombre} (disponible: ${producto.stock})`,
        });
      }
    }



    const itemsFinales = itemsNormalizados.map((item) => {
      const producto = productosPorId.get(item.producto_id);
      return {
        ...item,
        producto_nombre: producto.nombre,
        producto_sku: producto.sku,
        subtotal: redondear(item.cantidad * item.precio_unitario),
      };
    });

    const subtotal = redondear(
      itemsFinales.reduce((suma, item) => suma + item.subtotal, 0)
    );
    const impuestoFinal = Math.max(redondear(aNumero(impuesto, 0)), 0);
    const total = redondear(subtotal + impuestoFinal);
    const estadoFinal = ESTADOS_VALIDOS.includes(estado) ? estado : 'Completada';
    const metodoPagoFinal = METODOS_PAGO_VALIDOS.includes(metodo_pago)
      ? metodo_pago
      : null;
    const numeroFinal =
      (numero_venta || '').toString().trim() ||
      (await generarNumeroVenta(connection));

    // 4) Cabecera de la venta.
    const [saleResult] = await connection.query(
      `INSERT INTO ventas
         (numero_venta, vendedor_id, vendedor_nombre, cliente, subtotal,
          impuesto, total, estado, metodo_pago, observaciones)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        numeroFinal,
        vendedor.id,
        vendedor.nombre,
        (cliente || '').toString().trim() || null,
        subtotal,
        impuestoFinal,
        total,
        estadoFinal,
        metodoPagoFinal,
        (observaciones || '').toString().trim() || null,
      ]
    );

    const saleId = saleResult.insertId;

    // 5) Detalle (el trigger `trg_ventas_after_insert` descuenta el stock).
    for (const item of itemsFinales) {
      await connection.query(
        `INSERT INTO detalle_venta
           (venta_id, producto_id, producto_nombre, producto_sku, cantidad,
            precio_unitario, subtotal, tipo_producto, extras)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          saleId,
          item.producto_id,
          item.producto_nombre,
          item.producto_sku,
          item.cantidad,
          item.precio_unitario,
          item.subtotal,
          item.tipo_producto,
          item.extras.length > 0 ? JSON.stringify(item.extras) : null,
        ]
      );
    }

    // 6) Lo generado hoy por el empleado (tabla `asistencias`).
    if (estadoFinal === 'Completada') {
      await connection.query(
        `UPDATE asistencias
         SET generado_hoy = generado_hoy + ?
         WHERE usuario_id = ? AND activo = 1`,
        [total, vendedor.id]
      );
    }

    await connection.commit();

    const [creadas] = await pool.query(`${SELECT_RESUMEN} WHERE v.id = ?`, [
      saleId,
    ]);

    res.status(201).json({ success: true, sale: creadas[0] });
  } catch (error) {
    if (connection) await connection.rollback();
    console.error('Error creando venta:', error);

    if (error && error.code === 'ER_DUP_ENTRY') {
      return res
        .status(400)
        .json({ error: 'Ya existe una venta con ese número' });
    }

    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    if (connection) connection.release();
  }
};

// ── GET /api/sales ────────────────────────────────────────────────────────
exports.getAllSales = async (req, res) => {
  try {
    const limit = Math.min(
      Math.max(parseInt(req.query.limit, 10) || 100, 1),
      500
    );
    const offset = Math.max(parseInt(req.query.offset, 10) || 0, 0);
    const busqueda = (req.query.q || '').toString().trim();
    const estado = (req.query.estado || '').toString().trim();

    const filtros = [];
    const valores = [];

    if (busqueda.length > 0) {
      filtros.push(
        '(v.numero_venta LIKE ? OR v.cliente LIKE ? OR v.vendedor_nombre LIKE ?)'
      );
      const patron = `%${busqueda}%`;
      valores.push(patron, patron, patron);
    }

    if (estado.length > 0) {
      filtros.push('v.estado = ?');
      valores.push(estado);
    }

    const where = filtros.length > 0 ? `WHERE ${filtros.join(' AND ')}` : '';

    const [rows] = await pool.query(
      `${SELECT_RESUMEN}
       ${where}
       ORDER BY v.fecha_venta DESC, v.id DESC
       LIMIT ? OFFSET ?`,
      [...valores, limit, offset]
    );

    const [totales] = await pool.query(
      `SELECT COUNT(*) AS total FROM ventas v ${where}`,
      valores
    );

    res.json({
      sales: rows,
      total: totales[0].total,
      limit,
      offset,
    });
  } catch (error) {
    console.error('Error obteniendo ventas:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

// ── GET /api/sales/next-number ────────────────────────────────────────────
exports.getNextSaleNumber = async (req, res) => {
  let connection;
  try {
    connection = await pool.getConnection();
    const numero = await generarNumeroVenta(connection);
    res.json({ numero_venta: numero });
  } catch (error) {
    console.error('Error generando el número de venta:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    if (connection) connection.release();
  }
};

// ── GET /api/sales/:id ────────────────────────────────────────────────────
exports.getSaleById = async (req, res) => {
  try {
    const { id } = req.params;

    const [saleRows] = await pool.query(
      `SELECT v.*, u.rol AS vendedor_rol, u.codigo AS vendedor_codigo
       FROM ventas v
       LEFT JOIN usuarios u ON u.id = v.vendedor_id
       WHERE v.id = ?`,
      [id]
    );

    if (saleRows.length === 0) {
      return res.status(404).json({ error: 'Venta no encontrada' });
    }

    const [items] = await pool.query(
      `SELECT id, venta_id, producto_id, producto_nombre, producto_sku,
              cantidad, precio_unitario, subtotal, tipo_producto, extras
       FROM detalle_venta
       WHERE venta_id = ?
       ORDER BY id`,
      [id]
    );

    res.json({
      success: true,
      sale: saleRows[0],
      items: items.map((item) => ({
        ...item,
        extras: normalizarExtras(item.extras),
      })),
    });
  } catch (error) {
    console.error('Error obteniendo venta:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};


// ── GET /api/sales/summary ────────────────────────────────────────────────
exports.getSalesSummary = async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT COUNT(*) AS total_ventas,
              COALESCE(SUM(total), 0) AS total_generado,
              COALESCE(AVG(total), 0) AS promedio_venta
       FROM ventas
       WHERE estado = 'Completada'`
    );

    const [byVendedor] = await pool.query(
      `SELECT vendedor_nombre, COUNT(*) AS total_ventas,
              SUM(total) AS total_generado
       FROM ventas
       WHERE estado = 'Completada'
       GROUP BY vendedor_nombre
       ORDER BY total_generado DESC`
    );

    res.json({
      summary: rows[0],
      byVendedor,
    });
  } catch (error) {
    console.error('Error obteniendo resumen de ventas:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

// ── PATCH /api/sales/:id/void ─────────────────────────────────────────────
exports.voidSale = async (req, res) => {
  let connection;
  try {
    const { id } = req.params;

    connection = await pool.getConnection();
    await connection.beginTransaction();

    const [sale] = await connection.query(
      'SELECT estado FROM ventas WHERE id = ?',
      [id]
    );

    if (sale.length === 0) {
      await connection.rollback();
      return res.status(404).json({ error: 'Venta no encontrada' });
    }

    if (sale[0].estado === 'Anulada') {
      await connection.rollback();
      return res.status(400).json({ error: 'La venta ya está anulada' });
    }

    // El trigger de stock solo actúa al ELIMINAR, así que aquí devolvemos las
    // unidades manualmente antes de marcar la venta como anulada.
    await connection.query(
      `UPDATE productos p
       INNER JOIN detalle_venta dv ON dv.producto_id = p.id
       SET p.stock = p.stock + dv.cantidad,
           p.fecha_actualizacion = CURRENT_TIMESTAMP
       WHERE dv.venta_id = ?`,
      [id]
    );

    await connection.query('UPDATE ventas SET estado = ? WHERE id = ?', [
      'Anulada',
      id,
    ]);

    await connection.commit();

    res.json({ success: true, message: 'Venta anulada correctamente' });
  } catch (error) {
    if (connection) await connection.rollback();
    console.error('Error anulando venta:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    if (connection) connection.release();
  }
};

