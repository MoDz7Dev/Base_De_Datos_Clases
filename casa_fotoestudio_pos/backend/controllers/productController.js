const { pool } = require('../config/db');

exports.getAllProducts = async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT p.id, p.sku, p.nombre, c.nombre AS categoria, p.descripcion,
             p.precio, p.stock, p.stock_minimo, p.imagen, p.activo,
             p.fecha_creacion, p.fecha_actualizacion
      FROM productos p
      LEFT JOIN categorias_producto c ON p.categoria_id = c.id
      ORDER BY p.nombre
    `);
    res.json({ products: rows });
  } catch (error) {
    console.error('Error obteniendo productos:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.getProductById = async (req, res) => {
  try {
    const { id } = req.params;

    const [rows] = await pool.query(`
      SELECT p.id, p.sku, p.nombre, c.nombre AS categoria, p.descripcion,
             p.precio, p.stock, p.stock_minimo, p.imagen, p.activo
      FROM productos p
      LEFT JOIN categorias_producto c ON p.categoria_id = c.id
      WHERE p.id = ?
    `, [id]);

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Producto no encontrado' });
    }

    res.json({ product: rows[0] });
  } catch (error) {
    console.error('Error obteniendo producto:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.getLowStockProducts = async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT p.id, p.sku, p.nombre, c.nombre AS categoria, p.stock, p.stock_minimo, p.precio,
             CASE
               WHEN p.stock = 0 THEN 'Agotado'
               WHEN p.stock <= p.stock_minimo THEN 'Stock bajo'
               ELSE 'Disponible'
             END AS estado_stock
      FROM productos p
      LEFT JOIN categorias_producto c ON p.categoria_id = c.id
      WHERE p.stock <= p.stock_minimo
      ORDER BY p.stock ASC
    `);
    res.json({ products: rows });
  } catch (error) {
    console.error('Error obteniendo productos con stock bajo:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.createProduct = async (req, res) => {
  try {
    const { sku, nombre, categoria_id, descripcion, precio, stock, stock_minimo, imagen } = req.body;

    if (!sku || !nombre || precio === undefined) {
      return res.status(400).json({ error: 'SKU, nombre y precio son requeridos' });
    }

    const [result] = await pool.query(
      `INSERT INTO productos (sku, nombre, categoria_id, descripcion, precio, stock, stock_minimo, imagen)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [sku, nombre, categoria_id || null, descripcion || null, precio, stock || 0, stock_minimo || 0, imagen || null]
    );

    res.status(201).json({
      success: true,
      product: {
        id: result.insertId,
        sku, nombre, categoria_id, descripcion, precio, stock, stock_minimo, imagen,
      },
    });
  } catch (error) {
    console.error('Error creando producto:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.updateProduct = async (req, res) => {
  try {
    const { id } = req.params;
    const { sku, nombre, categoria_id, descripcion, precio, stock, stock_minimo, imagen, activo } = req.body;

    const updates = [];
    const values = [];

    if (sku !== undefined) { updates.push('sku = ?'); values.push(sku); }
    if (nombre !== undefined) { updates.push('nombre = ?'); values.push(nombre); }
    if (categoria_id !== undefined) { updates.push('categoria_id = ?'); values.push(categoria_id); }
    if (descripcion !== undefined) { updates.push('descripcion = ?'); values.push(descripcion); }
    if (precio !== undefined) { updates.push('precio = ?'); values.push(precio); }
    if (stock !== undefined) { updates.push('stock = ?'); values.push(stock); }
    if (stock_minimo !== undefined) { updates.push('stock_minimo = ?'); values.push(stock_minimo); }
    if (imagen !== undefined) { updates.push('imagen = ?'); values.push(imagen); }
    if (activo !== undefined) { updates.push('activo = ?'); values.push(activo); }

    if (updates.length === 0) {
      return res.status(400).json({ error: 'No hay campos para actualizar' });
    }

    values.push(id);
    const query = `UPDATE productos SET ${updates.join(', ')} WHERE id = ?`;

    await pool.query(query, values);

    res.json({ success: true, message: 'Producto actualizado correctamente' });
  } catch (error) {
    console.error('Error actualizando producto:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.deleteProduct = async (req, res) => {
  try {
    const { id } = req.params;
    await pool.query('UPDATE productos SET activo = 0 WHERE id = ?', [id]);
    res.json({ success: true, message: 'Producto desactivado correctamente' });
  } catch (error) {
    console.error('Error desactivando producto:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.adjustStock = async (req, res) => {
  try {
    const { id } = req.params;
    const { quantity, reason } = req.body;

    if (quantity === undefined || quantity === null || quantity === '') {
      return res.status(400).json({ error: 'Cantidad es requerida' });
    }

    const cantidad = Number(quantity);
    if (!Number.isFinite(cantidad) || !Number.isInteger(cantidad) || cantidad === 0) {
      return res
        .status(400)
        .json({ error: 'La cantidad debe ser un número entero distinto de cero' });
    }

    const [producto] = await pool.query(
      'SELECT id, nombre, stock FROM productos WHERE id = ?',
      [id]
    );

    if (producto.length === 0) {
      return res.status(404).json({ error: 'Producto no encontrado' });
    }

    const stockAnterior = Number(producto[0].stock);
    const nuevoStock = stockAnterior + cantidad;

    if (nuevoStock < 0) {
      return res.status(400).json({ error: 'Stock insuficiente' });
    }

    await pool.query(
      `UPDATE productos
       SET stock = ?, fecha_actualizacion = CURRENT_TIMESTAMP
       WHERE id = ?`,
      [nuevoStock, id]
    );

    console.log(
      `[stock] ${producto[0].nombre}: ${stockAnterior} -> ${nuevoStock} ` +
        `(${cantidad > 0 ? '+' : ''}${cantidad}) ${reason ? `· ${reason}` : ''}`
    );

    res.json({
      success: true,
      message:
        cantidad > 0
          ? `Se agregaron ${cantidad} unidades a ${producto[0].nombre}`
          : `Se quitaron ${Math.abs(cantidad)} unidades a ${producto[0].nombre}`,
      stockAnterior,
      newStock: nuevoStock,
      product: {
        id: Number(id),
        nombre: producto[0].nombre,
        stock: nuevoStock,
      },
    });
  } catch (error) {
    console.error('Error ajustando stock:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};
