"""Ejecutor de la Tarea 1 — INF-312 Base de Datos I.

Crea la base de datos SQLite a partir de ``tarea1_ddl.sql``, ejecuta todas las
sentencias de ``tarea1_consultas.sql`` y muestra los resultados en consola.

Uso:
    python tarea1_runner.py                 # base de datos en memoria (no deja archivos)
    python tarea1_runner.py --db tarea1.db   # guarda la base de datos en disco

Autor: Arancibia Añez Raúl Javier — Registro: 223041556
"""

from __future__ import annotations

import argparse
import os
import sqlite3
import sys

# En consolas antiguas de Windows algún acento puede no ser representable:
# se mantiene la codificación de la consola, pero sin lanzar excepciones.
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(errors="replace")

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
ARCHIVO_DDL = os.path.join(BASE_DIR, "tarea1_ddl.sql")
ARCHIVO_CONSULTAS = os.path.join(BASE_DIR, "tarea1_consultas.sql")
ANCHO_MAXIMO = 42


def leer_archivo(ruta: str) -> str:
    """Devuelve el contenido de un archivo SQL en UTF-8."""
    with open(ruta, "r", encoding="utf-8") as archivo:
        return archivo.read()


def dividir_sentencias(script: str) -> list[tuple[str, str]]:
    """Separa un script SQL en sentencias ``(enunciado, sql)``.

    El enunciado es el último comentario ``Q<n>.`` que precede a la sentencia.
    """
    sentencias: list[tuple[str, str]] = []
    for bloque in script.split(";"):
        comentarios: list[str] = []
        codigo: list[str] = []
        for linea in bloque.strip().splitlines():
            limpia = linea.strip()
            if limpia.startswith("--"):
                texto = limpia.lstrip("-").strip()
                if texto:
                    comentarios.append(texto)
            elif limpia:
                codigo.append(linea.rstrip())
        if codigo:
            sentencias.append((_elegir_enunciado(comentarios), "\n".join(codigo)))
    return sentencias


def _elegir_enunciado(comentarios: list[str]) -> str:
    """Devuelve el comentario ``Q<n>.`` más cercano a la sentencia."""
    for texto in reversed(comentarios):
        if texto.startswith("Q") and texto[1:2].isdigit():
            return texto
    return comentarios[-1] if comentarios else ""


def recortar(valor: object) -> str:
    """Convierte un valor de SQLite en texto para la tabla de salida."""
    if valor is None:
        return "NULL"
    texto = str(valor)
    if len(texto) > ANCHO_MAXIMO:
        return texto[: ANCHO_MAXIMO - 3] + "..."
    return texto


def imprimir_tabla(columnas: list[str], filas: list[tuple]) -> None:
    """Imprime el resultado de una consulta en formato de tabla ASCII."""
    encabezados = [recortar(columna) for columna in columnas]
    filas_texto = [[recortar(valor) for valor in fila] for fila in filas]
    anchos = [len(encabezado) for encabezado in encabezados]
    for fila in filas_texto:
        for indice, celda in enumerate(fila):
            anchos[indice] = max(anchos[indice], len(celda))

    separador = "+".join("-" * (ancho + 2) for ancho in anchos)
    print("  +" + separador + "+")
    print("  | " + " | ".join(h.ljust(a) for h, a in zip(encabezados, anchos)) + " |")
    print("  +" + separador + "+")
    for fila in filas_texto:
        print("  | " + " | ".join(c.ljust(a) for c, a in zip(fila, anchos)) + " |")
    print("  +" + separador + "+")


def main() -> int:
    parser = argparse.ArgumentParser(description="Ejecuta la Tarea 1 (SQLite).")
    parser.add_argument(
        "--db",
        default=":memory:",
        help="Ruta del archivo .db a generar (por defecto: en memoria)",
    )
    argumentos = parser.parse_args()

    if not os.path.exists(ARCHIVO_DDL) or not os.path.exists(ARCHIVO_CONSULTAS):
        print("ERROR: no se encontraron tarea1_ddl.sql / tarea1_consultas.sql")
        return 1

    conexion = sqlite3.connect(argumentos.db, isolation_level=None)
    conexion.execute("PRAGMA foreign_keys = ON")
    cursor = conexion.cursor()

    print("=" * 78)
    print(" INF-312 | Base de Datos I - Tarea 1: Casa del Fotoestudio (SQLite)")
    print(f" Base de datos: {argumentos.db}   |   SQLite {sqlite3.sqlite_version}")
    print("=" * 78)

    # 1) Esquema + datos de prueba
    try:
        cursor.executescript(leer_archivo(ARCHIVO_DDL))
    except sqlite3.Error as error:
        print(f"ERROR al crear el esquema: {error}")
        conexion.close()
        return 1

    tablas = [fila[0] for fila in cursor.execute(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' ORDER BY name"
    )]
    print("\nTablas creadas:", ", ".join(tablas))
    for tabla in tablas:
        total = cursor.execute(f"SELECT COUNT(*) FROM {tabla}").fetchone()[0]
        print(f"  - {tabla:<20} {total:>3} filas")

    # 2) Consultas de la tarea
    errores = 0
    for numero, (enunciado, sql) in enumerate(dividir_sentencias(leer_archivo(ARCHIVO_CONSULTAS)), start=1):
        print("\n" + "-" * 78)
        print(f"[{numero:02d}] {enunciado or sql.splitlines()[0]}")
        print("-" * 78)
        try:
            cursor.execute(sql)
            if cursor.description:
                columnas = [descripcion[0] for descripcion in cursor.description]
                filas = cursor.fetchall()
                imprimir_tabla(columnas, filas)
                print(f"  {len(filas)} fila(s)")
            else:
                print(f"  OK ({cursor.rowcount} fila(s) afectada(s))")
        except sqlite3.Error as error:
            errores += 1
            print(f"  ERROR SQL: {error}")

    conexion.commit()
    conexion.close()

    print("\n" + "=" * 78)
    print(f" Ejecución finalizada: {numero} sentencias, {errores} error(es).")
    print("=" * 78)
    return 0 if errores == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
