const { pool } = require('../config/db');

exports.getAllEmployees = async (req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT id, usuario, nombre, rol, codigo, activo, fecha_creacion FROM usuarios ORDER BY nombre'
    );
    res.json({ employees: rows });
  } catch (error) {
    console.error('Error obteniendo empleados:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.getActiveEmployees = async (req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT id, usuario, nombre, rol, codigo FROM usuarios WHERE activo = 1 ORDER BY nombre'
    );
    res.json({ employees: rows });
  } catch (error) {
    console.error('Error obteniendo empleados activos:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.getEmployeeByCode = async (req, res) => {
  try {
    const { codigo } = req.params;

    const [rows] = await pool.query(
      'SELECT id, usuario, nombre, rol, codigo, activo FROM usuarios WHERE codigo = ? AND activo = 1',
      [codigo]
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Empleado no encontrado o inactivo' });
    }

    res.json({ employee: rows[0] });
  } catch (error) {
    console.error('Error obteniendo empleado por código:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.createEmployee = async (req, res) => {
  try {
    const { usuario, password, nombre, rol, codigo } = req.body;

    if (!usuario || !password || !nombre || !rol || !codigo) {
      return res.status(400).json({ error: 'Todos los campos son requeridos' });
    }

    // Verificar si el usuario ya existe
    const [existing] = await pool.query('SELECT id FROM usuarios WHERE usuario = ?', [usuario]);
    if (existing.length > 0) {
      return res.status(409).json({ error: 'El usuario ya existe' });
    }

    // Verificar si el código ya existe
    const [existingCode] = await pool.query('SELECT id FROM usuarios WHERE codigo = ?', [codigo]);
    if (existingCode.length > 0) {
      return res.status(409).json({ error: 'El código de empleado ya existe' });
    }

    const [result] = await pool.query(
      'INSERT INTO usuarios (usuario, password, nombre, rol, codigo) VALUES (?, ?, ?, ?, ?)',
      [usuario, password, nombre, rol, codigo]
    );

    res.status(201).json({
      success: true,
      employee: {
        id: result.insertId,
        usuario,
        nombre,
        rol,
        codigo,
        activo: 1,
      },
    });
  } catch (error) {
    console.error('Error creando empleado:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.updateEmployee = async (req, res) => {
  try {
    const { id } = req.params;
    const { usuario, password, nombre, rol, codigo, activo } = req.body;

    const updates = [];
    const values = [];

    if (usuario) { updates.push('usuario = ?'); values.push(usuario); }
    if (password) { updates.push('password = ?'); values.push(password); }
    if (nombre) { updates.push('nombre = ?'); values.push(nombre); }
    if (rol) { updates.push('rol = ?'); values.push(rol); }
    if (codigo) { updates.push('codigo = ?'); values.push(codigo); }
    if (activo !== undefined) { updates.push('activo = ?'); values.push(activo); }

    if (updates.length === 0) {
      return res.status(400).json({ error: 'No hay campos para actualizar' });
    }

    values.push(id);
    const query = `UPDATE usuarios SET ${updates.join(', ')} WHERE id = ?`;

    await pool.query(query, values);

    res.json({ success: true, message: 'Empleado actualizado correctamente' });
  } catch (error) {
    console.error('Error actualizando empleado:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

exports.deleteEmployee = async (req, res) => {
  try {
    const { id } = req.params;

    await pool.query('UPDATE usuarios SET activo = 0 WHERE id = ?', [id]);

    res.json({ success: true, message: 'Empleado desactivado correctamente' });
  } catch (error) {
    console.error('Error desactivando empleado:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};