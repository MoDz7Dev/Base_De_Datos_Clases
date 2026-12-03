# 📝 Tarea 1 — Modelo relacional y consultas SQL

> **INF-312 | Base de Datos I** · Caso de estudio: **Casa del Fotoestudio (POS)**

| | |
|---|---|
| **Estudiante** | Arancibia Añez Raúl Javier |
| **Registro** | 223041556 |
| **Unidades** | Unidad III (Modelo Relacional) y Unidad IV (SQL) |
| **Modalidad** | Individual |
| **Motor de base de datos** | SQLite 3 (sin instalación) · compatible con MySQL 8 |

---

## 🎯 Objetivo

Diseñar el modelo relacional de un caso real (**Casa del Fotoestudio**, sistema
punto de venta) y resolver consultas SQL de dificultad creciente que cubran
DDL, DML, JOINs, subconsultas, CTE, funciones de ventana, vistas y control de
integridad.

## 🧩 Caso de estudio

El esquema reproduce la base del proyecto final (`casa_fotoestudio_pos/base_datos.sql`)
reducido a las cinco tablas esenciales del proceso de venta:

| Tabla | Rol | Claves |
|---|---|---|
| `usuarios` | Actores del sistema (roles y código de empleado) | PK `id` · UQ `usuario`, `codigo` |
| `categorias_producto` | Clasificación del catálogo | PK `id` · UQ `nombre` |
| `productos` | Catálogo con precio y control de stock | PK `id` · FK `categoria_id` |
| `ventas` | Cabecera de la venta (vendedor, totales, estado) | PK `id` · FK `vendedor_id` |
| `detalle_venta` | Líneas de la venta (N:M resuelta) | PK `id` · FK `venta_id`, `producto_id` |

Reglas de negocio aplicadas con `CHECK` y `FOREIGN KEY`:

- Un producto pertenece a una categoría (`ON DELETE SET NULL`).
- Una venta siempre tiene un vendedor registrado (`ON DELETE RESTRICT`).
- Una línea de venta no sobrevive si se elimina su venta (`ON DELETE CASCADE`).
- `cantidad > 0`, `precio >= 0`, `stock >= 0`, roles y estados restringidos a un dominio.

## 📦 Entregables

| Archivo | Contenido |
|---|---|
| [`tarea1_ddl.sql`](./tarea1_ddl.sql) | DDL del modelo relacional + DML con datos de prueba |
| [`tarea1_consultas.sql`](./tarea1_consultas.sql) | 15 sentencias SQL resueltas (Q1 a Q15) con su enunciado |
| [`tarea1_runner.py`](./tarea1_runner.py) | Ejecutor: crea la BD, corre las consultas y muestra los resultados |

## ▶️ Cómo ejecutar

```bash
cd Tareas/Tarea1_Consultas_SQL
python tarea1_runner.py                # base de datos en memoria
python tarea1_runner.py --db tarea1.db # guarda la base de datos en disco
```

No requiere instalar nada más que Python 3.8 o superior (el módulo `sqlite3`
viene incluido). Salida esperada: **21 sentencias ejecutadas, 0 errores**.

## 📋 Enunciado resuelto

| Nº | Consulta | Concepto evaluado |
|---|---|---|
| Q1 | Catálogo activo ordenado por precio | `SELECT`, `WHERE`, `ORDER BY` |
| Q2 | Productos con stock bajo y su categoría | `LEFT JOIN`, `COALESCE`, `CASE` |
| Q3 | Total, ticket promedio y nº de ventas por vendedor | `JOIN`, `GROUP BY`, `HAVING` |
| Q4 | Top 3 de productos más vendidos | `GROUP BY`, `ORDER BY`, `LIMIT` |
| Q5 | Ventas con cantidad de ítems y unidades | `LEFT JOIN` + agregados |
| Q6 | Productos que nunca se vendieron | `NOT EXISTS` |
| Q7 | Ventas sobre el promedio general | subconsulta escalar |
| Q8 | Venta de mayor monto por vendedor | subconsulta correlacionada |
| Q9 | Participación por método de pago | `WITH` (CTE) |
| Q10 | Ranking de vendedores | `RANK() OVER` |
| Q11 | Vista `v_ventas_resumen` | `CREATE VIEW` |
| Q12 | Registrar venta descontando stock | `BEGIN` / `COMMIT` + `UPDATE` |
| Q13 | Comprobación de la transacción | verificación DML |
| Q14 | Consistencia cabecera vs. detalle | control con `HAVING` (0 filas) |
| Q15 | Productos con stock negativo | control de integridad (0 filas) |

## ✅ Criterios de evaluación

| Criterio | Puntaje |
|---|---|
| Modelo relacional correcto (PK, FK, dominios e integridad) | 25 % |
| Consultas de selección, JOINs y agregación (Q1–Q5) | 20 % |
| Subconsultas, CTE y funciones de ventana (Q6–Q10) | 25 % |
| Vistas y DML transaccional (Q11–Q13) | 15 % |
| Controles de integridad y documentación (Q14–Q15) | 15 % |

## 🔎 Notas de diseño

- **SQLite** se usa porque es ejecutable sin servidor, igual que las prácticas
  del repositorio de la materia; el paso a **MySQL 8** solo requiere cambiar
  `INTEGER PRIMARY KEY AUTOINCREMENT` por `INT AUTO_INCREMENT PRIMARY KEY`,
  `CHECK` por `ENUM` donde corresponda y agregar `ENGINE=InnoDB`.
- La numeración de ventas (`numero_venta`) es única, por lo que la carga de
  datos de prueba es **idempotente**: cada ejecución parte de una base limpia.
- Q14 y Q15 no devuelven filas: **ese es el resultado correcto**, demuestran que
  la base quedó consistente después de la transacción de Q12.
