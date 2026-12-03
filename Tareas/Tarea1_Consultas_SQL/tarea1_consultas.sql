-- =============================================================================
-- INF-312 | BASE DE DATOS I  —  TAREA 1: CONSULTAS SQL
-- Caso de estudio: Casa del Fotoestudio (POS)
-- Motor: SQLite 3   ·   Esquema: tarea1_ddl.sql
-- Autor: Arancibia Añez Raúl Javier — Registro: 223041556
-- =============================================================================
-- Cada sentencia termina en punto y coma y lleva arriba el enunciado que resuelve.
-- El archivo se ejecuta automáticamente con:  python tarea1_runner.py
-- =============================================================================

-- =============================================================================
-- PARTE A — SELECCIÓN, FILTRADO Y ORDENAMIENTO  (Unidad III - Álgebra relacional)
-- =============================================================================

-- Q1. Catálogo de productos activos ordenado por precio descendente.
SELECT sku, nombre, precio, stock
FROM productos
WHERE activo = 1
ORDER BY precio DESC, nombre ASC;

-- Q2. Productos que necesitan reposición (stock <= stock mínimo), con el nombre
--     de su categoría y una clasificación del estado del stock.
SELECT p.sku,
       p.nombre,
       COALESCE(c.nombre, 'Sin categoría') AS categoria,
       p.stock,
       p.stock_minimo,
       CASE
           WHEN p.stock = 0                     THEN 'Agotado'
           WHEN p.stock <= p.stock_minimo       THEN 'Stock bajo'
           ELSE                                      'Disponible'
       END AS estado_stock
FROM productos p
LEFT JOIN categorias_producto c ON c.id = p.categoria_id
WHERE p.stock <= p.stock_minimo
ORDER BY p.stock ASC;

-- =============================================================================
-- PARTE B — AGREGACIÓN: GROUP BY, HAVING y JOINs
-- =============================================================================

-- Q3. Total vendido, número de ventas y ticket promedio por vendedor,
--     considerando solo ventas completadas y vendedores con más de Bs 100.
SELECT u.codigo,
       u.nombre,
       u.rol,
       COUNT(v.id)              AS num_ventas,
       ROUND(SUM(v.total), 2)   AS total_vendido,
       ROUND(AVG(v.total), 2)   AS ticket_promedio
FROM usuarios u
INNER JOIN ventas v ON v.vendedor_id = u.id
WHERE v.estado = 'Completada'
GROUP BY u.id, u.codigo, u.nombre, u.rol
HAVING SUM(v.total) > 100
ORDER BY total_vendido DESC;

-- Q4. Top 3 de productos más vendidos (unidades e ingreso generado).
SELECT p.sku,
       p.nombre,
       SUM(dv.cantidad)          AS unidades_vendidas,
       ROUND(SUM(dv.subtotal), 2) AS ingreso
FROM detalle_venta dv
INNER JOIN productos p ON p.id = dv.producto_id
INNER JOIN ventas v    ON v.id = dv.venta_id
WHERE v.estado = 'Completada'
GROUP BY p.id, p.sku, p.nombre
ORDER BY unidades_vendidas DESC
LIMIT 3;

-- Q5. Cada venta con su cantidad de ítems y unidades (LEFT JOIN incluye
--     ventas que todavía no tienen detalle registrado).
SELECT v.numero_venta,
       v.fecha_venta,
       COALESCE(v.cliente, 'Consumidor final') AS cliente,
       COUNT(dv.id)               AS items,
       COALESCE(SUM(dv.cantidad), 0) AS unidades,
       ROUND(v.total, 2)          AS total
FROM ventas v
LEFT JOIN detalle_venta dv ON dv.venta_id = v.id
GROUP BY v.id
ORDER BY v.fecha_venta;

-- =============================================================================
-- PARTE C — SUBCONSULTAS
-- =============================================================================

-- Q6. Productos que nunca se vendieron (subconsulta con NOT EXISTS).
SELECT p.sku, p.nombre, p.stock
FROM productos p
WHERE NOT EXISTS (
        SELECT 1
        FROM detalle_venta dv
        WHERE dv.producto_id = p.id
      )
ORDER BY p.nombre;

-- Q7. Ventas cuyo total supera el promedio general (subconsulta escalar).
SELECT numero_venta,
       COALESCE(cliente, 'Consumidor final') AS cliente,
       ROUND(total, 2) AS total
FROM ventas
WHERE total > (SELECT AVG(total) FROM ventas)
ORDER BY total DESC;

-- Q8. Venta de mayor monto de cada vendedor (subconsulta correlacionada).
SELECT u.nombre          AS vendedor,
       v.numero_venta,
       ROUND(v.total, 2) AS total
FROM ventas v
INNER JOIN usuarios u ON u.id = v.vendedor_id
WHERE v.total = (
        SELECT MAX(v2.total)
        FROM ventas v2
        WHERE v2.vendedor_id = v.vendedor_id
      )
ORDER BY total DESC;

-- =============================================================================
-- PARTE D — CTE (WITH) y FUNCIONES DE VENTANA
-- =============================================================================

-- Q9. Resumen por método de pago con su participación porcentual sobre el total.
WITH resumen AS (
    SELECT COALESCE(metodo_pago, 'Sin registrar') AS metodo,
           COUNT(*)                               AS num_ventas,
           SUM(total)                             AS monto
    FROM ventas
    WHERE estado = 'Completada'
    GROUP BY COALESCE(metodo_pago, 'Sin registrar')
)
SELECT metodo,
       num_ventas,
       ROUND(monto, 2) AS monto,
       ROUND(monto * 100.0 / (SELECT SUM(monto) FROM resumen), 2) AS porcentaje
FROM resumen
ORDER BY monto DESC;

-- Q10. Ranking de vendedores por monto vendido (RANK sobre agregado).
SELECT ranking, vendedor, total_vendido
FROM (
    SELECT RANK() OVER (ORDER BY SUM(v.total) DESC) AS ranking,
           u.nombre                                AS vendedor,
           ROUND(SUM(v.total), 2)                  AS total_vendido
    FROM usuarios u
    INNER JOIN ventas v ON v.vendedor_id = u.id
    GROUP BY u.id, u.nombre
)
ORDER BY ranking;

-- =============================================================================
-- PARTE E — VISTAS
-- =============================================================================

-- Q11. Vista con el resumen de ventas (cabecera + totales del detalle)
--      y consulta de comprobación sobre la vista.
CREATE VIEW v_ventas_resumen AS
SELECT v.id,
       v.numero_venta,
       v.fecha_venta,
       v.vendedor_id,
       COALESCE(v.cliente, 'Consumidor final') AS cliente,
       v.estado,
       v.metodo_pago,
       ROUND(v.subtotal, 2)          AS subtotal,
       ROUND(v.impuesto, 2)          AS impuesto,
       ROUND(v.total, 2)             AS total,
       COUNT(dv.id)                  AS total_items,
       COALESCE(SUM(dv.cantidad), 0) AS total_unidades
FROM ventas v
LEFT JOIN detalle_venta dv ON dv.venta_id = v.id
GROUP BY v.id;

SELECT numero_venta, cliente, estado, total, total_items, total_unidades
FROM v_ventas_resumen
ORDER BY total DESC;

-- =============================================================================
-- PARTE F — DML Y CONTROL DE INTEGRIDAD
-- =============================================================================

-- Q12. Transacción: registrar la venta V-0007 y descontar el stock vendido.
BEGIN;
INSERT INTO ventas (numero_venta, vendedor_id, cliente, subtotal, impuesto, total, estado, metodo_pago)
VALUES ('V-0007', 3, 'Cliente Mostrador', 70.00, 9.10, 79.10, 'Completada', 'Efectivo');
INSERT INTO detalle_venta (venta_id, producto_id, cantidad, precio_unitario, subtotal)
SELECT id, 1, 2, 10.00, 20.00 FROM ventas WHERE numero_venta = 'V-0007';
INSERT INTO detalle_venta (venta_id, producto_id, cantidad, precio_unitario, subtotal)
SELECT id, 2, 2, 25.00, 50.00 FROM ventas WHERE numero_venta = 'V-0007';
UPDATE productos SET stock = stock - 2 WHERE id IN (1, 2) AND stock >= 2;
COMMIT;

-- Q13. Comprobación de la transacción: venta registrada y stock descontado.
SELECT v.numero_venta,
       ROUND(v.total, 2) AS total,
       p.sku,
       p.stock
FROM ventas v
INNER JOIN detalle_venta dv ON dv.venta_id = v.id
INNER JOIN productos p      ON p.id = dv.producto_id
WHERE v.numero_venta = 'V-0007';

-- Q14. Control de consistencia: cabecera vs. detalle (debe devolver 0 filas).
SELECT v.numero_venta,
       ROUND(SUM(dv.subtotal), 2) AS suma_detalle,
       ROUND(v.subtotal, 2)       AS subtotal_cabecera
FROM ventas v
INNER JOIN detalle_venta dv ON dv.venta_id = v.id
GROUP BY v.id
HAVING ROUND(SUM(dv.subtotal), 2) <> ROUND(v.subtotal, 2);

-- Q15. Control de integridad: productos con stock negativo (debe devolver 0 filas).
SELECT sku, nombre, stock
FROM productos
WHERE stock < 0;
