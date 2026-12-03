const { pool } = require('../config/db');

exports.clockIn = async (req, res) => {
  let connection;
  try {
    const { usuario_id, usuario_nombre, usuario_rol, codigo_empleado } = req.body;

    if (!usuario_id || !usuario_nombre || !codigo_empleado) {
      return res.status(400).json({ error: 'Datos de empleado incompletos' });
    }

    connection = await pool.getConnection();
    await connection.beginTransaction();

    // Verificar si ya hay una asistencia activa para este usuario
    const [active] = await connection.query(
      'SELECT id FROM asistencias WHERE usuario_id = ? AND activo = 1',
      [usuario_id]
    );

    if (active.length > 0) {
      await connection.rollback();
      return res.status(400).json({ error: 'El empleado ya tiene una entrada activa' });
    }

    const [result] = await connection.query(
      `INSERT INTO asistencias (usuario_id, usuario_nombre, usuario_rol, codigo_empleado, fecha_entrada, activo)
       VALUES (?, ?, ?, ?, NOW(), 1)`,
      [usuario_id, usuario_nombre, usuario_rol, codigo_empleado]
    );

    await connection.commit();

    res.status(201).json({
      success: true,
      attendance: {
        id: result.insertId,
        fecha_entrada: new Date().toISOString(),
        activo: true,
      },
    });
  } catch (error) {
    if (connection) await connection.rollback();
    console.error('Error marcando entrada:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    if (connection) connection.release();
  }
};

exports.clockOut = async (req, res) => {
  let connection;
  try {
    const { usuario_id } = req.body;

    if (!usuario_id) {
      return res.status(400).json({ error: 'ID de usuario requerido' });
    }

    connection = await pool.getConnection();
    await connection.beginTransaction();

    const [active] = await connection.query(
      'SELECT id FROM asistencias WHERE usuario_id = ? AND activo = 1',
      [usuario_id]
    );

    if (active.length === 0) {
      await connection.rollback();
      return res.status(404).json({ error: 'No hay entrada activa para este empleado' });
    }

    await connection.query(
      'UPDATE asistencias SET fecha_salida = NOW(), activo = 0 WHERE usuario_id = ? AND activo = 1',
      [usuario_id]
    );

    await connection.commit();

    res.json({ success: true, message: 'Salida registrada correctamente' });
  } catch (error) {
    if (connection) await connection.rollback();
    console.error('Error marcando salida:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  } finally {
    if (connection) connection.release();
  }
};

exports.getActiveAttendance = async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT id, usuario_id, usuario_nombre, usuario_rol, codigo_empleado,
              fecha_entrada, generado_hoy, activo
       FROM asistencias
       WHERE activo = 1
       ORDER BY fecha_entrada DESC`
    );

    res.json({ attendance: rows });
  } catch (error) {
    console.error('Error obteniendo asistencia activa:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.getAttendanceHistory = async (req, res) => {
  try {
    const { limit = 50, offset = 0 } = req.query;

    const [rows] = await pool.query(
      `SELECT * FROM asistencias ORDER BY fecha_entrada DESC LIMIT ? OFFSET ?`,
      [parseInt(limit), parseInt(offset)]
    );

    res.json({ attendance: rows });
  } catch (error) {
    console.error('Error obteniendo historial de asistencia:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.updateSalesGenerated = async (req, res) => {
  try {
    const { usuario_id, monto } = req.body;

    if (!usuario_id || monto === undefined) {
      return res.status(400).json({ error: 'Usuario y monto son requeridos' });
    }

    await pool.query(
      'UPDATE asistencias SET generado_hoy = generado_hoy + ? WHERE usuario_id = ? AND activo = 1',
      [monto, usuario_id]
    );

    res.json({ success: true });
  } catch (error) {
    console.error('Error actualizando ventas generadas:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};