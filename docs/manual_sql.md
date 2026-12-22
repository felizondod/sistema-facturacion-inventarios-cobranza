# Manual de Referencia: SQL y PostgreSQL (Módulo 3)

Guía de consulta rápida para el **Sistema Web de Facturación, Inventarios y Cobranza**.

## 1. DDL — Estructura y restricciones
* **`CREATE TABLE`**: Crea una tabla, sus columnas, tipos y reglas de integridad.
  * Sintaxis: `CREATE TABLE tabla (col TIPO RESTRICCION, ...);`
* **`ALTER TABLE`**: Modifica una tabla existente sin recrearla.
  * Sintaxis: `ALTER TABLE tabla ADD COLUMN col TIPO RESTRICCION;`
* **`DROP TABLE`**: Elimina la tabla y sus datos (usar con precaución).
  * Sintaxis: `DROP TABLE IF EXISTS tabla;`
* **Restricciones clave**:
  * `PRIMARY KEY`: Identificador único de la fila (`id`).
  * `FOREIGN KEY` / `REFERENCES`: Exige que el registro padre exista (`cliente_id`, `factura_id`, `producto_id`).
  * `NOT NULL`: Impide valores vacíos.
  * `UNIQUE`: Evita duplicados (`codigo`, `sku`, `folio`, `referencia_idempotencia`).
  * `CHECK`: Valida condiciones de dominio (`precio_unitario >= 0`, `cantidad > 0`, `stock_reservado <= stock_fisico`).
  * `DEFAULT`: Valor inicial automático (`TRUE`, `0.00`, `CURRENT_TIMESTAMP`).

## 2. DML — Lectura y escritura
* **`SELECT` / `FROM` / `WHERE` / `ORDER BY`**: Consulta y filtra registros.
  * Sintaxis: `SELECT col1, col2 FROM tabla WHERE condicion ORDER BY col1;`
* **`INSERT INTO`**: Inserta filas nuevas.
  * Sintaxis: `INSERT INTO tabla (col1, col2) VALUES (val1, val2);`
* **`UPDATE`**: Actualiza filas existentes. Revisa siempre el `WHERE`.
  * Sintaxis: `UPDATE tabla SET col1 = valor WHERE condicion;`
* **`DELETE`**: Borra filas físicamente (en maestros o documentos contables se prefiere `activo = FALSE` o cancelar).
  * Sintaxis: `DELETE FROM tabla WHERE condicion;`

## 3. Cruces, agregaciones y límites
* **`INNER JOIN` / `LEFT JOIN`**: Combina tablas por llave; `LEFT JOIN` conserva filas sin coincidencia en la tabla derecha.
  * Sintaxis: `SELECT a.id, b.nombre FROM a LEFT JOIN b ON b.a_id = a.id;`
* **`GROUP BY` + `COUNT` / `SUM` / `COALESCE`**: Resume por grupo; `COALESCE(x, 0)` reemplaza `NULL`.
  * Sintaxis: `SELECT cliente_id, COALESCE(SUM(total), 0) AS total_facturado FROM facturas GROUP BY cliente_id;`
* **`LIMIT`**: Limita el número de filas devueltas.

## 4. TCL — Transacciones
* **`BEGIN` / `COMMIT` / `ROLLBACK`**: Ejecuta un bloque de cambios de forma atómica.
  * Sintaxis: `BEGIN; ... COMMIT;` (o `ROLLBACK;` si falla).

## 5. Reglas de sintaxis rápidas
* Cierra cada sentencia con `;`.
* Usa comillas simples (`'texto'`) para cadenas y fechas.
* Compara nulos con `IS NULL` / `IS NOT NULL` (nunca `= NULL`).
* Usa `NUMERIC(12, 2)` para dinero (nunca flotantes).