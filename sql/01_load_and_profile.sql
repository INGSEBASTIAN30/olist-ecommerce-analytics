-- ============================================================================
-- 01_load_and_profile.sql
-- Objetivo: Crear vista reproducible del archivo CSV de Olist en DuckDB y
--           ejecutar el perfilado inicial (volumen, granularidad, estados,
--           nulos críticos y rangos numéricos).
-- Ejecución desde la raíz del proyecto:
--   Get-Content -Raw sql/01_load_and_profile.sql | duckdb
--   (o abriendo el archivo en DBeaver con conexión DuckDB)
--
-- Nota técnica real:
--   Se declaran explícitamente quote='"' y escape='"' porque la línea 104864
--   contiene "rio de janeiro, rio de janeiro, brasil" y la auto-detección
--   sobre las primeras 20 480 filas no detecta comillas.
-- ============================================================================

CREATE OR REPLACE VIEW olist_raw AS
SELECT *
FROM read_csv_auto(
    'data/Brazilian E-Commerce Public Dataset by Olist.csv',
    quote = '"',
    escape = '"'
);

-- 1. Volumen general, rango de fechas y granularidad (filas vs. pedidos vs. clientes)
SELECT
    COUNT(*) AS filas_totales,
    COUNT(DISTINCT order_id) AS pedidos_unicos,
    COUNT(DISTINCT customer_id) AS customer_ids_unicos,
    COUNT(DISTINCT customer_unique_id) AS clientes_reales_unicos,
    COUNT(DISTINCT product_id) AS productos_unicos,
    COUNT(DISTINCT seller_id) AS vendedores_unicos,
    MIN(order_purchase_timestamp) AS primera_compra,
    MAX(order_purchase_timestamp) AS ultima_compra
FROM olist_raw;

-- 2. Distribución de order_status (siempre contando DISTINCT order_id, no filas)
SELECT
    order_status,
    COUNT(DISTINCT order_id) AS pedidos,
    ROUND(
        100.0 * COUNT(DISTINCT order_id) / SUM(COUNT(DISTINCT order_id)) OVER (),
        2
    ) AS pct_pedidos
FROM olist_raw
GROUP BY order_status
ORDER BY pedidos DESC;

-- 3. Auditoría rápida de valores nulos en columnas críticas
SELECT
    COUNT(*) AS total_filas,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS nulos_order_id,
    SUM(CASE WHEN customer_unique_id IS NULL THEN 1 ELSE 0 END) AS nulos_customer_unique,
    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS nulos_categoria,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS nulos_price,
    SUM(CASE WHEN freight_value IS NULL THEN 1 ELSE 0 END) AS nulos_freight,
    SUM(CASE WHEN payment_value IS NULL THEN 1 ELSE 0 END) AS nulos_payment,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS nulos_fecha_entrega
FROM olist_raw;

-- 4. Verificación de clave candidata / grano real de cada fila
SELECT
    COUNT(*) AS filas_totales,
    COUNT(DISTINCT order_unique_id) AS order_unique_ids,
    COUNT(DISTINCT CONCAT(order_id, '-', order_item_id)) AS pares_order_item,
    COUNT(DISTINCT CONCAT(order_id, '-', order_item_id, '-', payment_sequential)) AS trios_order_item_pago
FROM olist_raw;

-- 5. Perfilado numérico básico (mínimo, mediana, promedio, p90, máximo)
SELECT
    'price' AS metrica,
    MIN(price) AS minimo,
    MEDIAN(price) AS mediana,
    ROUND(AVG(price), 2) AS promedio,
    QUANTILE_CONT(price, 0.90) AS p90,
    MAX(price) AS maximo,
    SUM(CASE WHEN price <= 0 THEN 1 ELSE 0 END) AS menor_o_igual_cero
FROM olist_raw
UNION ALL
SELECT
    'freight_value',
    MIN(freight_value),
    MEDIAN(freight_value),
    ROUND(AVG(freight_value), 2),
    QUANTILE_CONT(freight_value, 0.90),
    MAX(freight_value),
    SUM(CASE WHEN freight_value <= 0 THEN 1 ELSE 0 END)
FROM olist_raw
UNION ALL
SELECT
    'payment_value',
    MIN(payment_value),
    MEDIAN(payment_value),
    ROUND(AVG(payment_value), 2),
    QUANTILE_CONT(payment_value, 0.90),
    MAX(payment_value),
    SUM(CASE WHEN payment_value <= 0 THEN 1 ELSE 0 END)
FROM olist_raw;
