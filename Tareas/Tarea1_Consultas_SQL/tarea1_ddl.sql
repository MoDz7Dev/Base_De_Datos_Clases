-- =============================================================================
-- INF-312 | BASE DE DATOS I  —  TAREA 1
-- Caso de estudio: Casa del Fotoestudio (Sistema Punto de Venta)
-- Motor: SQLite 3 (espejo reducido del esquema MySQL del proyecto)
-- Autor: Arancibia Añez Raúl Javier — Registro: 223041556
-- =============================================================================
-- Este script corresponde a las UNIDADES III y IV del curso:
--   * Modelo relacional (dominios, PK, FK, integridad referencial)
--   * DDL (CREATE TABLE / CREATE VIEW) + DML (INSERT de datos de prueba)
-- El esquema es el mismo del proyecto final (casa_fotoestudio_pos/base_datos.sql),
-- pero reducido a 5 tablas y adaptado a SQLite para poder ejecutarse sin instalar
-- ningún servidor de bases de datos.
-- =============================================================================

PRAGMA foreign_keys = ON;

DROP VIEW  IF EXISTS v_ventas_resumen;
DROP TABLE IF EXISTS detalle_venta;
DROP TABLE IF EXISTS ventas;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS categorias_producto;
DROP TABLE IF EXISTS usuarios;

-- -----------------------------------------------------------------------------
-- TABLA: usuarios  (actores del sistema con roles y código de empleado)
-- -----------------------------------------------------------------------------
CREATE TABLE usuarios (
    id         INTEGER      PRIMARY KEY AUTOINCREMENT,
    usuario    VARCHAR(50)  NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,
    nombre     VARCHAR(100) NOT NULL,
    rol        VARCHAR(20)  NOT NULL DEFAULT 'Vendedor'
                            CHECK (rol IN ('Administrador', 'Vendedor', 'Cajera', 'Supervisor')),
    codigo     CHAR(4)      NOT NULL UNIQUE,
    activo     INTEGER      NOT NULL DEFAULT 1 CHECK (activo IN (0, 1))
);

-- -----------------------------------------------------------------------------
-- TABLA: categorias_producto
-- -----------------------------------------------------------------------------
CREATE TABLE categorias_producto (
    id          INTEGER      PRIMARY KEY AUTOINCREMENT,
    nombre      VARCHAR(50)  NOT NULL UNIQUE,
    descripcion VARCHAR(200) NULL
);

-- -----------------------------------------------------------------------------
-- TABLA: productos  (catálogo con precio y control de stock)
-- -----------------------------------------------------------------------------
CREATE TABLE productos (
    id           INTEGER       PRIMARY KEY AUTOINCREMENT,
    sku          VARCHAR(30)   NOT NULL UNIQUE,
    nombre       VARCHAR(150)  NOT NULL,
    categoria_id INTEGER       NULL,
    precio       DECIMAL(10,2) NOT NULL DEFAULT 0.00
                                 CHECK (precio >= 0),
    stock        INTEGER       NOT NULL DEFAULT 0
                                 CHECK (stock >= 0),
    stock_minimo INTEGER       NOT NULL DEFAULT 0
                                 CHECK (stock_minimo >= 0),
    activo       INTEGER       NOT NULL DEFAULT 1 CHECK (activo IN (0, 1)),
    FOREIGN KEY (categoria_id) REFERENCES categorias_producto(id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- -----------------------------------------------------------------------------
-- TABLA: ventas  (cabecera de la venta)
-- -----------------------------------------------------------------------------
CREATE TABLE ventas (
    id           INTEGER       PRIMARY KEY AUTOINCREMENT,
    numero_venta VARCHAR(20)   NOT NULL UNIQUE,
    fecha_venta  DATETIME      NOT NULL DEFAULT (datetime('now', 'localtime')),
    vendedor_id  INTEGER       NOT NULL,
    cliente      VARCHAR(100)  NULL,
    subtotal     DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (subtotal >= 0),
    impuesto     DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (impuesto >= 0),
    total        DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (total  >= 0),
    estado       VARCHAR(15)   NOT NULL DEFAULT 'Completada'
                               CHECK (estado IN ('Completada', 'Pendiente', 'Anulada')),
    metodo_pago  VARCHAR(15)   NULL
                               CHECK (metodo_pago IN ('Efectivo', 'Tarjeta', 'Transferencia', 'QR', 'Mixto')),
    FOREIGN KEY (vendedor_id) REFERENCES usuarios(id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- -----------------------------------------------------------------------------
-- TABLA: detalle_venta  (líneas de la venta: relación N:M resuelta)
-- -----------------------------------------------------------------------------
CREATE TABLE detalle_venta (
    id              INTEGER       PRIMARY KEY AUTOINCREMENT,
    venta_id        INTEGER       NOT NULL,
    producto_id     INTEGER       NOT NULL,
    cantidad        INTEGER       NOT NULL DEFAULT 1 CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (precio_unitario >= 0),
    subtotal        DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (subtotal >= 0),
    FOREIGN KEY (venta_id)    REFERENCES ventas(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES productos(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    UNIQUE (venta_id, producto_id)
);

-- =============================================================================
-- DATOS DE PRUEBA (DML)
-- =============================================================================

INSERT INTO categorias_producto (nombre, descripcion) VALUES
    ('Papelería',   'Productos de papelería general'),
    ('Útiles',      'Útiles escolares y de oficina'),
    ('Impresiones', 'Servicios de impresión'),
    ('Fotocopias',  'Servicios de fotocopiado');

INSERT INTO usuarios (usuario, password, nombre, rol, codigo, activo) VALUES
    ('admin',      '1234', 'Javier Arancibia', 'Administrador', '1001', 1),
    ('jperez',     '1234', 'Juan Pérez',       'Vendedor',      '1002', 1),
    ('mrodriguez', '1234', 'María Rodríguez',  'Cajera',        '1003', 1),
    ('ltorrez',    '1234', 'Luis Torrez',      'Vendedor',      '1004', 0);

INSERT INTO productos (sku, nombre, categoria_id, precio, stock, stock_minimo, activo) VALUES
    ('AFZ-M847', 'Anillados',             1, 10.00, 595, 100, 1),
    ('AFZ-M622', 'Colores Faber-Castell', 2, 25.00, 761, 100, 1),
    ('AFZ-M655', 'Impresión Carta',       3,  0.35, 765, 100, 1),
    ('AFZ-M653', 'Impresión Oficio',      3,  0.50,   0, 100, 1),
    ('AFZ-M699', 'Empastado',             1, 25.00,  65, 100, 1),
    ('AFZ-M633', 'Fotocopias',            4,  0.20, 575, 100, 1),
    ('AFZ-M901', 'Colores Caja 24',       2, 63.47, 120, 150, 1),
    ('AFZ-M812', 'Anillado Oficio',       1, 38.47, 340, 100, 1),
    ('AFZ-M700', 'Cuaderno Espiral',      1, 12.00, 200,  50, 1);

INSERT INTO ventas (numero_venta, fecha_venta, vendedor_id, cliente, subtotal, impuesto, total, estado, metodo_pago) VALUES
    ('V-0001', '2026-11-02 09:15:00', 2, 'Colegio San José',    85.00, 11.05,  96.05, 'Completada',  'Efectivo'),
    ('V-0002', '2026-11-03 11:40:00', 3, 'Universidad UAGRM',  136.94, 17.80, 154.74, 'Completada',  'Tarjeta'),
    ('V-0003', '2026-11-05 16:05:00', 2, NULL,                  88.47, 11.50,  99.97, 'Completada',  'QR'),
    ('V-0004', '2026-11-08 10:20:00', 1, 'Empresa Lumen SRL',  215.00, 27.95, 242.95, 'Completada',  'Transferencia'),
    ('V-0005', '2026-11-10 15:30:00', 3, 'Familia Rojas',       20.00,  2.60,  22.60, 'Completada',  'Efectivo'),
    ('V-0006', '2026-11-12 08:50:00', 1, 'Taller Gráfico Sur', 163.47, 21.25, 184.72, 'Pendiente',   'Mixto');

INSERT INTO detalle_venta (venta_id, producto_id, cantidad, precio_unitario, subtotal) VALUES
    (1, 1,   5, 10.00,  50.00),
    (1, 3, 100,  0.35,  35.00),
    (2, 7,   2, 63.47, 126.94),
    (2, 6,  50,  0.20,  10.00),
    (3, 5,   1, 25.00,  25.00),
    (3, 8,   1, 38.47,  38.47),
    (3, 2,   1, 25.00,  25.00),
    (4, 3, 500,  0.35, 175.00),
    (4, 6, 200,  0.20,  40.00),
    (5, 1,   2, 10.00,  20.00),
    (6, 7,   1, 63.47,  63.47),
    (6, 2,   4, 25.00, 100.00);
