# 🗄️ INF-312 | Base de Datos I

> **Universidad Autónoma "Gabriel René Moreno"**  
> **Facultad de Ingeniería en Ciencias de la Computación y Telecomunicaciones**  
> Quinto Semestre · 6 horas semanales (4HT + 2HP) · 5 créditos  
> Pre-requisito: INF-220

| | |
|---|---|
| **Estudiante** | Arancibia Añez Raúl Javier |
| **Registro** | 223041556 |
| **Materia** | Base de Datos I — INF-312 |
| **Docente** | Ing. Msc. Juan Carlos Peinado Pereira |
| **Repositorio del curso** | [profjcp/inf312-base-de-datos](https://github.com/profjcp/inf312-base-de-datos) |
| **Repositorio personal** | [MoDz7Dev/Base_De_Datos_Clases](https://github.com/MoDz7Dev/Base_De_Datos_Clases) |

---

## 🎯 Objetivo General

Modelar bases de datos utilizando una metodología determinada asociada a un
paradigma para la solución de problemas reales.

---

## 📂 Contenido del Repositorio

| Unidad | Tema | Horas | Evidencia en este repositorio |
|--------|------|-------|-------------------------------|
| [Unidad I](https://github.com/profjcp/inf312-base-de-datos/tree/main/unidad1) | Introducción a los Sistemas de Bases de Datos | 12 hs | Glosario y delimitación del caso *Casa del Fotoestudio* |
| [Unidad II](https://github.com/profjcp/inf312-base-de-datos/tree/main/unidad2) | Diseño Conceptual bajo Modelo Orientado a Objetos | 20 hs | Diagrama conceptual del POS (actores, entidades y relaciones) |
| [Unidad III](https://github.com/profjcp/inf312-base-de-datos/tree/main/unidad3) | Modelo Relacional | 18 hs | [`base_datos.sql`](./casa_fotoestudio_pos/base_datos.sql) · [Tarea 1](./Tareas/Tarea1_Consultas_SQL/) |
| [Unidad IV](https://github.com/profjcp/inf312-base-de-datos/tree/main/unidad4) | Lenguaje Estructurado de Consulta (SQL) | 20 hs | DDL + DML + triggers + vistas del proyecto y [Tarea 1](./Tareas/Tarea1_Consultas_SQL/) |
| [Unidad V](https://github.com/profjcp/inf312-base-de-datos/tree/main/unidad5) | Normalización y Dependencias Funcionales | 14 hs | Normalización del esquema (3FN / FNBC) documentada en la [Tarea 1](./Tareas/Tarea1_Consultas_SQL/) |
| [Proyecto Final](https://github.com/profjcp/inf312-base-de-datos/tree/main/proyecto) | Diseño e implementación de BD caso real | — | [`casa_fotoestudio_pos/`](./casa_fotoestudio_pos/) |

---

## 🏪 Proyecto Final: Casa del Fotoestudio — Sistema Punto de Venta

Aplicación para la gestión comercial de una fotocopiadora y papelería: ventas,
inventario, caja, personal y asistencias, con una base de datos relacional como
núcleo del sistema.

| Capa | Tecnología | Rol |
|------|-----------|-----|
| Interfaz | **Flutter** (Dart) | Pantallas de ventas, inventario, caja e historial |
| API REST | **Node.js + Express** | Lógica de negocio y acceso a datos (`mysql2`) |
| Base de Datos | **MySQL 8** (InnoDB) | Persistencia relacional, triggers y vistas |
| Scripts / Prácticas | **Python 3** + `sqlite3` | Prácticas y controles de la materia (Tarea 1) |

### 🗃️ Modelo de datos implementado

| Tabla | Descripción |
|-------|-------------|
| `usuarios` | Empleados con rol (Administrador, Vendedor, Cajera, Supervisor) y código |
| `categorias_producto` | Clasificación del catálogo |
| `productos` | Catálogo con SKU, precio, stock y stock mínimo |
| `ventas` | Cabecera de venta (cliente, totales, estado, método de pago) |
| `detalle_venta` | Líneas de la venta (producto, cantidad, precio, subtotal) |
| `cuadres_caja` | Cierre de caja por turno (monedas, billetes, total) |
| `detalle_monedas_cuadre` | Conteo de monedas del cuadre |
| `detalle_billetes_cuadre` | Conteo de billetes del cuadre |
| `asistencias` | Entrada/salida del personal y total generado |

Objetos programables incluidos en el script:

- **Triggers**: `trg_ventas_after_insert` (descuenta stock al vender) y
  `trg_ventas_before_delete` (devuelve el stock al eliminar la venta).
- **Vistas**: `v_ventas_resumen`, `v_productos_stock_bajo`, `v_cuadres_historial`.
- **Índices** sobre fechas, claves foráneas y campos de búsqueda frecuente.

---

## 🗂️ Estructura general

```
Base_De_Datos_Clases/
├── README.md                        # Este archivo
├── codigo_base_referencial.py       # Código base entregado en clases
├── casa_fotoestudio_pos/            # Proyecto final (POS)
│   ├── lib/                         # App Flutter (screens, stores, theme, router)
│   ├── backend/                     # API REST Node.js + Express
│   │   ├── config/db.js             # Pool de conexiones MySQL
│   │   ├── controllers/             # auth, productos, ventas, empleados, caja, asistencia
│   │   ├── routes/                  # Endpoints /api/*
│   │   ├── middleware/              # Autenticación y errores
│   │   └── server.js                # Arranque del servidor (puerto 5000)
│   ├── assets/                      # Imágenes de productos
│   └── base_datos.sql               # Script DDL + DML + triggers + vistas (MySQL 8)
└── Tareas/                          # Prácticas de la materia
    └── Tarea1_Consultas_SQL/        # Modelo relacional + 15 consultas SQL (SQLite)
        ├── README.md
        ├── tarea1_ddl.sql
        ├── tarea1_consultas.sql
        └── tarea1_runner.py
```

---

## 📝 Tareas

| Tarea | Tema | Unidades | Entregables | Estado |
|-------|------|----------|-------------|--------|
| [Tarea 1](./Tareas/Tarea1_Consultas_SQL/) | Modelo relacional y consultas SQL del caso *Casa del Fotoestudio* | III y IV | `tarea1_ddl.sql`, `tarea1_consultas.sql`, `tarea1_runner.py` | 🟢 Completa |

> La Tarea 1 es autocontenida: crea su propia base de datos en SQLite y se
> ejecuta con `python tarea1_runner.py` (21 sentencias, 0 errores).

---

## ⚙️ Requisitos

### Para el proyecto (MySQL + API + App)

```bash
# Opción A: MySQL 8 (servidor local o MySQL Workbench)
mysql --version

# Opción B: MariaDB
mariadb --version

# Backend
node --version   # Node.js 18 o superior
npm --version

# Aplicación Flutter
flutter --version
```

### Para las prácticas SQL (Tarea 1)

```bash
python --version   # Python 3.8 o superior (sqlite3 incluido)
python -c "import sqlite3; print('SQLite', sqlite3.sqlite_version)"
```

> 💡 Las prácticas de la materia están escritas para **SQLite** (sin instalación
> adicional) e incluyen notas de compatibilidad con MySQL y PostgreSQL.

### Herramientas de diagramado recomendadas

| Herramienta | Uso | Acceso |
|-------------|-----|--------|
| [dbdiagram.io](https://dbdiagram.io) | Diagramas ER desde SQL o DBML | Gratuito, web |
| [draw.io / diagrams.net](https://app.diagrams.net) | Diagramas UML y ER manuales | Gratuito, web |
| [DBeaver](https://dbeaver.io) | Cliente SQL + diagramas desde BD real | Gratuito, instalable |
| MySQL Workbench | Scripts, ER y administración de MySQL | Gratuito, instalable |

---

## ▶️ Ejecución del proyecto

```bash
# 1) Crear la base de datos (MySQL Workbench: File > Open SQL Script)
mysql -u root -p < casa_fotoestudio_pos/base_datos.sql

# 2) Levantar la API REST (http://localhost:5000/api)
cd casa_fotoestudio_pos/backend
npm install
npm start

# 3) Ejecutar la aplicación Flutter
cd casa_fotoestudio_pos
flutter pub get
flutter run -d chrome
```

La conexión a MySQL se configura en `backend/.env`
(`DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`, `PORT`).

---

## 🗺️ Mapa del Curso

```
Unidad I                    Unidad II
¿Qué es una BD?     ──▶    Modelado Conceptual
(SGBD, arquitectura,        (Diagrama de Clases UML,
actores, ventajas)          Asociación, Herencia, Mapeo)
        │
        ▼
Unidad III                  Unidad IV
Modelo Relacional   ──▶    SQL Práctico
(Tablas, claves,            (DDL, DML, DCL,
álgebra relacional)         Consultas, Vistas)
        │
        ▼
Unidad V
Normalización
(1FN → 2FN → 3FN → FNBC → 4FN → 5FN)
        │
        ▼
Proyecto Final
(Caso real: Casa del Fotoestudio → conceptual → relacional → SQL)
```

---

## 🧭 Ruta de Aprendizaje (15 semanas)

| Semana | Enfoque | Evidencia de avance |
|--------|---------|---------------------|
| 1 | Unidad I: conceptos base de BD y SGBD | Resumen conceptual + glosario corto |
| 2 | Unidad I: arquitectura ANSI/SPARC y actores | Mini cuestionario (10 preguntas) |
| 3 | Unidad II: clases, objetos, atributos, asociaciones | Diagrama UML inicial del POS |
| 4 | Unidad II: herencia, agregación, composición | Diagrama UML corregido con multiplicidades |
| 5 | Unidad II: mapeo OO a relacional (base) | Esquema relacional preliminar |
| 6 | Unidad III: dominios, claves, integridad | Lista de restricciones del esquema |
| 7 | Unidad III: álgebra relacional (operaciones básicas) | 8 consultas expresadas en álgebra + SQL |
| 8 | Unidad III: álgebra avanzada y diseño de consultas | Práctica evaluada de consultas complejas |
| 9 | Unidad IV: DDL y diseño físico básico | Script DDL funcional (`base_datos.sql`) |
| 10 | Unidad IV: DML y transacciones | Script de carga de datos + pruebas ACID |
| 11 | Unidad IV: JOINs, subconsultas, CTE | Banco de consultas resueltas (Tarea 1, Q1–Q10) |
| 12 | Unidad IV: vistas y SQL con Python | Vistas del proyecto + `tarea1_runner.py` |
| 13 | Unidad V: dependencias funcionales y 1FN-2FN | Normalización documentada parcial |
| 14 | Unidad V: 3FN, FNBC y casos límite | Normalización final y justificación |
| 15 | Proyecto: integración y defensa | Entrega final + demo de consultas |

---

## 🧩 Metodología de Estudio por Unidad

En cada unidad se sigue este ciclo:

1. Teoría mínima necesaria: leer ideas clave y mapa conceptual.
2. Caso guiado: resolver un ejemplo completo paso a paso.
3. Práctica escalonada: ejercicios por nivel (básico, medio, reto).
4. Autoevaluación: checklist y preguntas de control.
5. Hito de proyecto: aplicar lo aprendido al caso *Casa del Fotoestudio*.

---

## 🎚️ Niveles de dominio

| Nivel | Descripción | Evidencia |
|-------|-------------|-----------|
| Nivel 1 | Reconoce conceptos y terminología | Responde preguntas teóricas con precisión |
| Nivel 2 | Aplica técnicas en ejercicios dirigidos | Resuelve prácticas con apoyo de guía |
| Nivel 3 | Resuelve casos nuevos de forma autónoma | Entrega consultas/modelos sin plantilla |
| Nivel 4 | Diseña soluciones completas con justificación | Integra diseño, implementación y validación |

Objetivo del curso: llegar como mínimo a **Nivel 3** en todas las unidades y
**Nivel 4** en el proyecto final.

---

## ✅ Checklist semanal de autoestudio

- Leí y resumí la teoría clave de la semana.
- Resolví al menos un ejercicio de cada nivel.
- Verifiqué resultados con SQL ejecutable.
- Registré los errores cometidos y cómo corregirlos.
- Actualicé el avance del proyecto con el hito semanal.

---

## 📝 Banco de Evaluación y Rúbricas

| Recurso | Archivo |
|---------|---------|
| Evaluación Unidad I | [unidad1/evaluacion.md](https://github.com/profjcp/inf312-base-de-datos/blob/main/unidad1/evaluacion.md) |
| Evaluación Unidad II | [unidad2/evaluacion.md](https://github.com/profjcp/inf312-base-de-datos/blob/main/unidad2/evaluacion.md) |
| Evaluación Unidad III | [unidad3/evaluacion.md](https://github.com/profjcp/inf312-base-de-datos/blob/main/unidad3/evaluacion.md) |
| Evaluación Unidad IV | [unidad4/evaluacion.md](https://github.com/profjcp/inf312-base-de-datos/blob/main/unidad4/evaluacion.md) |
| Evaluación Unidad V | [unidad5/evaluacion.md](https://github.com/profjcp/inf312-base-de-datos/blob/main/unidad5/evaluacion.md) |
| Rúbrica de defensa de proyecto | [proyecto/rubrica_defensa.md](https://github.com/profjcp/inf312-base-de-datos/blob/main/proyecto/rubrica_defensa.md) |
| Rúbrica de la Tarea 1 | [Tareas/Tarea1_Consultas_SQL/README.md](./Tareas/Tarea1_Consultas_SQL/README.md) |

---

## 🧱 Integración progresiva con el Proyecto

| Unidad | Aporte al proyecto *Casa del Fotoestudio* |
|--------|-------------------------------------------|
| Unidad I | Delimitación del problema, actores, alcance y reglas de negocio |
| Unidad II | Diagrama conceptual UML con clases y relaciones del POS |
| Unidad III | Esquema relacional con PK/FK y restricciones (`base_datos.sql`) |
| Unidad IV | Script SQL (DDL + DML), consultas, triggers y vistas |
| Unidad V | Normalización y mejoras de consistencia del esquema |

Esta integración evita dejar todo para el final y convierte el proyecto en una
evidencia acumulativa.

---

## 📊 Sistema de Evaluación

| Ítem | Descripción | Porcentaje | Unidades |
|------|-------------|-----------|----------|
| 1 | Primer Examen Parcial | 20% | I, II |
| 2 | Segundo Examen Parcial | 20% | III, IV |
| 3 | Proyecto Final | 20% | Aplicación |
| 4 | Examen Final | 40% | Todas |

---

## 📚 Bibliografía

**Básica:**
- Elmasri & Navathe — *Fundamentos de Sistemas de Bases de Datos*, Addison Wesley, 3ª Ed. 2002
- Booch, Rumbaugh & Jacobson — *El Lenguaje Unificado de Modelamiento*, Addison Wesley, 1999

**Complementaria:**
- Date, C.J. — *Introducción a los Sistemas de Bases de Datos*, Addison Wesley, 6ª Ed. 1999
- Silberschatz, Korth & Sudarshan — *Fundamentos de Bases de Datos*, MacGrawHill, 4ª Ed. 2002

---

## 👨‍🏫 Docente

**Ing. Msc. Juan Carlos Peinado Pereira**  
🔗 [github.com/profjcp](https://github.com/profjcp)  
🏛️ UAGRM — Facultad de Ingeniería en Ciencias de la Computación y Telecomunicaciones

---

> **Autor:** Arancibia Añez Raúl Javier · **Registro:** 223041556  
> **Materia:** Base de Datos I — INF-312  
> 💡 ¿Encontraste un error o tienes una mejora? Abre un **Issue** en el repositorio.
