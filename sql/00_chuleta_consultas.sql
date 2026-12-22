-- Chuleta rapida de consultas - Modulo 3 (PostgreSQL)
-- Alineada con el borrador inicial de sql/01_schema_etapa1.sql

-- 1. Stock disponible por producto activo
SELECT
    sku,
    descripcion,
    stock_fisico,
    stock_reservado,
    (stock_fisico - stock_reservado) AS stock_disponible
FROM productos
WHERE activo = TRUE
ORDER BY sku;

-- 2. Facturas con datos del cliente
SELECT
    f.folio,
    c.codigo AS cliente_codigo,
    c.nombre AS cliente_nombre,
    f.subtotal,
    f.iva,
    f.total,
    f.estado
FROM facturas f
INNER JOIN clientes c ON c.id = f.cliente_id
ORDER BY f.id DESC;

-- 3. Resumen de facturacion y pagos por cliente (incluye sin facturas)
SELECT
    c.codigo,
    c.nombre,
    c.limite_credito,
    c.saldo_actual,
    COUNT(f.id) AS num_facturas,
    COALESCE(SUM(f.total), 0.00) AS total_facturado
FROM clientes c
LEFT JOIN facturas f ON f.cliente_id = c.id
GROUP BY c.id, c.codigo, c.nombre, c.limite_credito, c.saldo_actual
ORDER BY c.codigo;

-- 4. Verificacion previa antes de un UPDATE
SELECT id, sku, stock_fisico, stock_reservado
FROM productos
WHERE sku = 'SKU-104';

-- 5. Plantilla transaccional de reserva de inventario
BEGIN;
UPDATE productos
SET stock_reservado = stock_reservado + 1
WHERE sku = 'SKU-104'
  AND activo = TRUE
  AND (stock_fisico - stock_reservado) >= 1;
-- Validar filas afectadas y luego ejecutar COMMIT; o ROLLBACK;
COMMIT;