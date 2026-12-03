-- =============================================================================
-- BASE DE DATOS: Casa del Fotoestudio - Sistema Punto de Venta (POS)
-- Compatible con: MySQL 5.7+ / MySQL 8.0+
-- Herramienta recomendada: MySQL Workbench
-- =============================================================================

CREATE DATABASE IF NOT EXISTS casa_fotoestudio_pos
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE casa_fotoestudio_pos;

-- =============================================================================
-- TABLA: usuarios
-- =============================================================================
CREATE TABLE usuarios (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    rol ENUM('Administrador', 'Vendedor', 'Cajera', 'Supervisor') NOT NULL DEFAULT 'Vendedor',
    codigo CHAR(4) NOT NULL UNIQUE,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_usuarios_rol (rol),
    INDEX idx_usuarios_activo (activo)
) ENGINE=InnoDB COMMENT='Usuarios del sistema con roles y código de empleado';

-- =============================================================================
-- TABLA: categorias_producto
-- =============================================================================
CREATE TABLE categorias_producto (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion VARCHAR(200) NULL,
    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB COMMENT='Categorías de productos';

-- =============================================================================
-- TABLA: productos
-- =============================================================================
CREATE TABLE productos (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    sku VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    categoria_id INT UNSIGNED NULL,
    descripcion TEXT NULL,
    precio DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    stock INT NOT NULL DEFAULT 0,
    stock_minimo INT NOT NULL DEFAULT 0,
    imagen VARCHAR(255) NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (categoria_id) REFERENCES categorias_producto(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_productos_sku (sku),
    INDEX idx_productos_categoria (categoria_id),
    INDEX idx_productos_activo (activo),
    INDEX idx_productos_stock (stock)
) ENGINE=InnoDB COMMENT='Catálogo de productos con stock y precios';

-- =============================================================================
-- TABLA: ventas
-- =============================================================================
CREATE TABLE ventas (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    numero_venta VARCHAR(20) NOT NULL UNIQUE,
    fecha_venta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    vendedor_id INT UNSIGNED NOT NULL,
    vendedor_nombre VARCHAR(100) NOT NULL,
    cliente VARCHAR(100) NULL,
    subtotal DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    impuesto DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    total DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    estado ENUM('Completada', 'Pendiente', 'Anulada') NOT NULL DEFAULT 'Completada',
    metodo_pago ENUM('Efectivo', 'Tarjeta', 'Transferencia', 'QR', 'Mixto') NULL,
    observaciones TEXT NULL,
    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (vendedor_id) REFERENCES usuarios(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_ventas_numero (numero_venta),
    INDEX idx_ventas_fecha (fecha_venta),
    INDEX idx_ventas_vendedor (vendedor_id),
    INDEX idx_ventas_estado (estado),
    INDEX idx_ventas_cliente (cliente)
) ENGINE=InnoDB COMMENT='Cabecera de ventas realizadas';

-- =============================================================================
-- TABLA: detalle_venta
-- =============================================================================
CREATE TABLE detalle_venta (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    venta_id INT UNSIGNED NOT NULL,
    producto_id INT UNSIGNED NOT NULL,
    producto_nombre VARCHAR(150) NOT NULL,
    producto_sku VARCHAR(30) NOT NULL,
    cantidad INT NOT NULL DEFAULT 1,
    precio_unitario DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    subtotal DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    tipo_producto VARCHAR(50) NULL,
    extras JSON NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (venta_id) REFERENCES ventas(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES productos(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_detalle_venta_venta (venta_id),
    INDEX idx_detalle_venta_producto (producto_id)
) ENGINE=InnoDB COMMENT='Detalle de productos en cada venta';

-- =============================================================================
-- TABLA: cuadres_caja
-- =============================================================================
CREATE TABLE cuadres_caja (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_cuadre DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    usuario_id INT UNSIGNED NOT NULL,
    usuario_nombre VARCHAR(100) NOT NULL,
    usuario_rol VARCHAR(50) NOT NULL,
    codigo_empleado CHAR(4) NOT NULL,
    total_monedas DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    total_billetes DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    total_efectivo DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    observaciones TEXT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_cuadres_fecha (fecha_cuadre),
    INDEX idx_cuadres_usuario (usuario_id),
    INDEX idx_cuadres_codigo (codigo_empleado)
) ENGINE=InnoDB COMMENT='Historial de cuadres de caja';

-- =============================================================================
-- TABLA: detalle_monedas_cuadre
-- =============================================================================
CREATE TABLE detalle_monedas_cuadre (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    cuadre_id INT UNSIGNED NOT NULL,
    denominacion DECIMAL(10, 2) NOT NULL,
    cantidad INT NOT NULL DEFAULT 0,
    subtotal DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (id),
    FOREIGN KEY (cuadre_id) REFERENCES cuadres_caja(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_detalle_monedas_cuadre (cuadre_id)
) ENGINE=InnoDB COMMENT='Detalle de monedas contadas por cuadre';

-- =============================================================================
-- TABLA: detalle_billetes_cuadre
-- =============================================================================
CREATE TABLE detalle_billetes_cuadre (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    cuadre_id INT UNSIGNED NOT NULL,
    denominacion DECIMAL(10, 2) NOT NULL,
    cantidad INT NOT NULL DEFAULT 0,
    subtotal DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (id),
    FOREIGN KEY (cuadre_id) REFERENCES cuadres_caja(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_detalle_billetes_cuadre (cuadre_id)
) ENGINE=InnoDB COMMENT='Detalle de billetes contados por cuadre';

-- =============================================================================
-- TABLA: asistencias
-- =============================================================================
CREATE TABLE asistencias (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_id INT UNSIGNED NOT NULL,
    usuario_nombre VARCHAR(100) NOT NULL,
    usuario_rol VARCHAR(50) NOT NULL,
    codigo_empleado CHAR(4) NOT NULL,
    fecha_entrada DATETIME NOT NULL,
    fecha_salida DATETIME NULL,
    generado_hoy DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_asistencias_usuario (usuario_id),
    INDEX idx_asistencias_fecha_entrada (fecha_entrada),
    INDEX idx_asistencias_activo (activo)
) ENGINE=InnoDB COMMENT='Registro de entrada/salida de empleados';

-- =============================================================================
-- TRIGGER: trg_ventas_after_insert (descuenta stock automáticamente)
-- =============================================================================
DELIMITER //

CREATE TRIGGER trg_ventas_after_insert
AFTER INSERT ON detalle_venta
FOR EACH ROW
BEGIN
    UPDATE productos
    SET stock = stock - NEW.cantidad,
        fecha_actualizacion = CURRENT_TIMESTAMP
    WHERE id = NEW.producto_id
      AND stock >= NEW.cantidad;
END //

-- =============================================================================
-- TRIGGER: trg_ventas_before_delete (devuelve stock al eliminar venta)
-- =============================================================================
CREATE TRIGGER trg_ventas_before_delete
BEFORE DELETE ON ventas
FOR EACH ROW
BEGIN
    UPDATE productos p
    INNER JOIN detalle_venta dv ON p.id = dv.producto_id
    SET p.stock = p.stock + dv.cantidad,
        p.fecha_actualizacion = CURRENT_TIMESTAMP
    WHERE dv.venta_id = OLD.id;
END //

DELIMITER ;

-- =============================================================================
-- VISTA: v_ventas_resumen
-- =============================================================================
CREATE VIEW v_ventas_resumen AS
SELECT
    v.id,
    v.numero_venta,
    v.fecha_venta,
    v.vendedor_nombre,
    v.cliente,
    v.subtotal,
    v.impuesto,
    v.total,
    v.estado,
    v.metodo_pago,
    COUNT(dv.id) AS total_productos,
    SUM(dv.cantidad) AS total_cantidad
FROM ventas v
LEFT JOIN detalle_venta dv ON v.id = dv.venta_id
GROUP BY v.id;

-- =============================================================================
-- VISTA: v_productos_stock_bajo
-- =============================================================================
CREATE VIEW v_productos_stock_bajo AS
SELECT
    p.id,
    p.sku,
    p.nombre,
    c.nombre AS categoria,
    p.stock,
    p.stock_minimo,
    p.precio,
    CASE
        WHEN p.stock = 0 THEN 'Agotado'
        WHEN p.stock <= p.stock_minimo THEN 'Stock bajo'
        ELSE 'Disponible'
    END AS estado_stock
FROM productos p
LEFT JOIN categorias_producto c ON p.categoria_id = c.id
WHERE p.stock <= p.stock_minimo
ORDER BY p.stock ASC;

-- =============================================================================
-- VISTA: v_cuadres_historial
-- =============================================================================
CREATE VIEW v_cuadres_historial AS
SELECT
    c.id,
    c.fecha_cuadre,
    c.usuario_nombre,
    c.usuario_rol,
    c.codigo_empleado,
    c.total_monedas,
    c.total_billetes,
    c.total_efectivo,
    c.observaciones
FROM cuadres_caja c
ORDER BY c.fecha_cuadre DESC;

-- =============================================================================
-- DATOS INICIALES (SEED DATA)
-- =============================================================================

-- Categorías de producto
INSERT INTO categorias_producto (nombre, descripcion) VALUES
('Papelería', 'Productos de papelería general'),
('Útiles', 'Útiles escolares y de oficina'),
('Impresiones', 'Servicios de impresión'),
('Fotocopias', 'Servicios de fotocopiado');

-- Usuarios del sistema
INSERT INTO usuarios (usuario, password, nombre, rol, codigo) VALUES
('admin', '1234', 'Javier Arancibia', 'Administrador', '1001'),
('jperez', '1234', 'Juan Pérez', 'Vendedor', '1002'),
('mrodriguez', '1234', 'María Rodríguez', 'Cajera', '1003');

-- Productos de ejemplo
INSERT INTO productos (sku, nombre, categoria_id, descripcion, precio, stock, stock_minimo, imagen) VALUES
('AFZ-M847', 'Anillados', 1, 'Anillado de documentos', 10.00, 595, 100, 'anillados.png'),
('AFZ-M622', 'Colores Faber-Castell', 2, 'Caja de colores Faber-Castell', 25.00, 761, 100, 'colores.png'),
('AFZ-M655', 'Impresión Carta', 3, 'Impresión hoja carta', 0.35, 765, 100, 'impresiones.png'),
('AFZ-M653', 'Impresión Oficio', 3, 'Impresión hoja oficio', 0.50, 0, 100, 'impresiones.png'),
('AFZ-M699', 'Empastado', 1, 'Empastado de documentos', 25.00, 65, 100, 'anillados.png'),
('AFZ-M633', 'Fotocopias', 4, 'Fotocopia blanco y negro', 0.20, 575, 100, 'impresiones.png'),
('AFZ-M901', 'Colores Caja 24', 2, 'Caja de 24 colores', 63.47, 120, 150, 'colores.png'),
('AFZ-M812', 'Anillado Oficio', 1, 'Anillado hoja oficio', 38.47, 340, 100, 'anillados.png');

-- =============================================================================
-- ÍNDICES ADICIONALES PARA RENDIMIENTO
-- =============================================================================

CREATE INDEX idx_ventas_total_fecha ON ventas(fecha_venta, total);
CREATE INDEX idx_detalle_venta_subtotal ON detalle_venta(subtotal);
CREATE INDEX idx_productos_nombre ON productos(nombre);
CREATE INDEX idx_usuarios_nombre ON usuarios(nombre);

-- =============================================================================
-- COMENTARIOS FINALES
-- =============================================================================
-- Para aplicar este script en MySQL Workbench:
-- 1. Abrir MySQL Workbench
-- 2. Conectar a su servidor MySQL
-- 3. Archivo > Ejecutar archivo SQL... y seleccionar este archivo
-- 4. O copiar y pegar el contenido en una pestaña de SQL y ejecutar (Ctrl+Shift+Enter)
--
-- Notas importantes:
-- - Las contraseñas se almacenan en texto plano solo para desarrollo.
--   En producción, use bcrypt o argon2 para hashear las contraseñas.
-- - El trigger trg_ventas_after_insert descuenta stock automáticamente.
-- - El trigger trg_ventas_before_delete devuelve stock al eliminar ventas.
-- - Todas las tablas usan motor InnoDB para soporte de transacciones y claves foráneas.
-- =============================================================================
