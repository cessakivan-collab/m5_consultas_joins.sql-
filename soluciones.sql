-- ══════════════════════════════════════════
-- RetailChain — UNION y UNION ALL
-- ══════════════════════════════════════════

-- ── CONSULTA 1: UNION ────────────────────
-- Reporte de Catálogo Unificado
-- Pregunta de negocio: ¿Qué productos únicos comercializa
-- la empresa en toda su red de sucursales?
-- Operador: UNION (elimina filas completamente duplicadas)

SELECT id_producto, nombre_producto, categoria
FROM inventario_sucursal_norte

UNION

SELECT id_producto, nombre_producto, categoria
FROM inventario_sucursal_sur
ORDER BY id_producto;

/*  NOTA DE DISEÑO:
   En esta consulta omitimos la columna 'stock' para que los productos
   que se venden en ambas tiendas (como Monitor 4K, Teclado Mecánico y SSD)
   sean identificados como la MISA fila de catálogo y se consoliden sin duplicados.
*/


-- ── CONSULTA 2: UNION ALL ────────────────
-- Auditoría de Stock Total
-- Pregunta de negocio: ¿Cuántos registros físicos de stock
-- existen en total entre ambas sucursales?
-- Operador: UNION ALL (mantiene todos los registros incluyendo duplicados)

SELECT id_producto, nombre_producto, categoria, stock, 'Norte' AS sucursal
FROM inventario_sucursal_norte

UNION ALL

SELECT id_producto, nombre_producto, categoria, stock, 'Sur' AS sucursal
FROM inventario_sucursal_sur
ORDER BY id_producto;

/*  NOTA DE DISEÑO:
   Para la auditoría de stock físico incluimos el stock y una columna fija
   con el nombre de la sucursal. UNION ALL preserva las 14 filas totales.
*/


-- ── CONSULTA 3: COMPARACIÓN DE RESULTADOS ─
-- Ejecutá estas dos consultas para comparar cuántas filas
-- devuelve cada operador:

SELECT COUNT(*) AS filas_union FROM (
    SELECT id_producto, nombre_producto, categoria FROM inventario_sucursal_norte
    UNION
    SELECT id_producto, nombre_producto, categoria FROM inventario_sucursal_sur
) AS resultado_union;

SELECT COUNT(*) AS filas_union_all FROM (
    SELECT id_producto, nombre_producto, categoria, stock FROM inventario_sucursal_norte
    UNION ALL
    SELECT id_producto, nombre_producto, categoria, stock FROM inventario_sucursal_sur
) AS resultado_union_all;
