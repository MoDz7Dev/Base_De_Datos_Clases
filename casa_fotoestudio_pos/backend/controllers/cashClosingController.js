const { pool } = require('../config/db');

exports.createCashClosing = async (req, res) => {
  let connection;
  try {
    const {
      usuario_id,
      usuario_nombre,
      usuario_rol,
      codigo_empleado,
      total_monedas,
      total_billetes,
      observaciones,
      monedas_detalle,
      billetes_detalle,
    } = req.body;

    if (!usuario_id || !usuario_nombre || !codigo_empleado) {
      return res.status(400).json({ error: 'Datos del cuadre incompletos' });
    }

    const total_efectivo = (parseFloat(total_monedas || 0) + parseFloat(total_billetes || 0)).toFixed(2);

    connection = await pool.getConnection();
    await connection.beginTransaction();

    // Insertar cabecera del cuadre
    const [result] = await connection.query(
      `INSERT INTO cuadres_caja (usuario_id, usuario_nombre, usuario_rol, codigo_empleado, total_monedas, total_billetes, total_efectivo, observaciones)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [usuario_id, usuario_nombre, usuario_rol, codigo_empleado, total_monedas || 0, total_billetes || 0, total_efectivo, observaciones || null]
    );

    const cuadreId = result.insertId;

    // Insertar detalle de monedas
    if (monedas_detalle && Array.isArray(monedas_detalle)) {
      for (const m of monedas_detalle) {
        await connection.query(
          `INSERT INTO detalle_monedas_cuadre (cuadre_id, denominacion, cantidad, subtotal)
           VALUES (?, ?, ?, ?)`,
          [cuadreId, m.denominacion, m.cantidad, m.subtotal]
        );
      }
    }

    // Insertar detalle de billetes
    if (billetes_detalle && Array.isArray(billetes_detalle)) {
      for (const b of billetes_detalle) {
        await connection.query(
          `INSERT INTO detalle_billetes_cuadre (cuadre_id, denominacion, cantidad, subtotal)
           VALUES (?, ?, ?, ?)`,
          [cuadreId, b.denominacion, b.cantidad, b.subtotal]
        );
      }
    }

    await connection.commit();

    res.status(201).json({
      success: true,
      cuadre: {
        id: cuadreId,
        fecha_cuadre: new Date().toISOString(),
        usuario_nombre,
        total_efectivo,
      },
    });
  } catch (error) {
    if (connection) await connection.rollback();
    console.error('Error creando cuadre de caja:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    if (connection) connection.release();
  }
};

exports.getAllCashClosings = async (req, res) => {
  try {
    const { limit = 50, offset = 0 } = req.query;

    const [rows] = await pool.query(
      `SELECT * FROM cuadres_caja ORDER BY fecha_cuadre DESC LIMIT ? OFFSET ?`,
      [parseInt(limit), parseInt(offset)]
    );

    res.json({ cuadres: rows });
  } catch (error) {
    console.error('Error obteniendo cuadres de caja:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.getCashClosingById = async (req, res) => {
  try {
    const { id } = req.params;

    const [cuadre] = await pool.query('SELECT * FROM cuadres_caja WHERE id = ?', [id]);
    if (cuadre.length === 0) {
      return res.status(404).json({ error: 'Cuadre no encontrado' });
    }

    const [monedas] = await pool.query('SELECT * FROM detalle_monedas_cuadre WHERE cuadre_id = ?', [id]);
    const [billetes] = await pool.query('SELECT * FROM detalle_billetes_cuadre WHERE cuadre_id = ?', [id]);

    res.json({
      cuadre: cuadre[0],
      monedas,
      billetes,
    });
  } catch (error) {
    console.error('Error obteniendo cuadre:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};