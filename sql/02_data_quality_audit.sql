-- ============================================================================
-- 02_data_quality_audit.sql
-- Objetivo: Auditoría de calidad de datos sobre el CSV real de Olist
--           (duplicados por grano, fechas imposibles, fletes/pagos en 0,
--           valores atípicos y consistencia entre price + freight vs payment).
-- Ejecución desde la raíz del proyecto:
--   Get-Content -Raw -Encoding UTF8 sql\02_data_quality_audit.sql | duckdb
-- ============================================================================

CREATE OR REPLACE VIEW olist_raw AS
SELECT *
FROM read_csv_auto(
    'data/Brazilian E-Commerce Public Dataset by Olist.csv',
    quote = '"',
    escape = '"'
);

-- 1. Duplicados en order_unique_id (mismo ítem repetido por pagos divididos)
SELECT
    COUNT(*) AS filas_con_order_unique_repetido,
    COUNT(DISTINCT order_id) AS pedidos_afectados
FROM (
    SELECT
        order_id,
        order_unique_id,
        COUNT(*) OVER (PARTITION BY order_unique_id) AS repeticiones
    FROM olist_raw
) t
WHERE repeticiones > 1;

-- 2. Desglose por tipo de pago (para explicar por qué se repiten filas)
SELECT
    payment_type,
    COUNT(*) AS filas,
    COUNT(DISTINCT order_id) AS pedidos,
    ROUND(AVG(payment_installments), 2) AS cuotas_promedio
FROM olist_raw
GROUP BY payment_type
ORDER BY filas DESC;

-- 3. Anomalías lógicas en fechas logísticas
SELECT
    SUM(CASE WHEN order_approved_at < order_purchase_timestamp THEN 1 ELSE 0 END) AS aprobado_antes_compra,
    SUM(CASE WHEN order_delivered_carrier_date < order_approved_at THEN 1 ELSE 0 END) AS enviado_antes_aprobacion,
    SUM(CASE WHEN order_delivered_customer_date < order_delivered_carrier_date THEN 1 ELSE 0 END) AS entregado_antes_envio,
    SUM(CASE WHEN order_delivered_customer_date < order_purchase_timestamp THEN 1 ELSE 0 END) AS entregado_antes_compra,
    SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS filas_entrega_tardia
FROM olist_raw;

-- 4. Pedidos con payment_value <= 0 o price <= 0 o freight_value < 0
SELECT
    order_id,
    order_item_id,
    payment_sequential,
    payment_type,
    price,
    freight_value,
    payment_value,
    order_status
FROM olist_raw
WHERE payment_value <= 0 OR price <= 0 OR freight_value < 0
ORDER BY payment_value ASC;

-- 5. Riesgo de inflación por JOIN: suma ingenua vs. suma al grano correcto (ítem)
WITH items_unicos AS (
    SELECT
        order_id,
        order_item_id,
        ANY_VALUE(price) AS price,
        ANY_VALUE(freight_value) AS freight_value
    FROM olist_raw
    GROUP BY order_id, order_item_id
),
pagos_unicos AS (
    SELECT
        order_id,
        payment_sequential,
        ANY_VALUE(payment_value) AS payment_value
    FROM olist_raw
    GROUP BY order_id, payment_sequential
)
SELECT
    ROUND((SELECT SUM(price + freight_value) FROM olist_raw), 2) AS gmv_ingenuo_inflado,
    ROUND((SELECT SUM(price + freight_value) FROM items_unicos), 2) AS gmv_real_por_item,
    ROUND((SELECT SUM(payment_value) FROM pagos_unicos), 2) AS total_pagado_real,
    ROUND(
        (SELECT SUM(price + freight_value) FROM olist_raw)
        - (SELECT SUM(price + freight_value) FROM items_unicos),
        2
    ) AS sobreestimacion_si_no_deduplicas;

-- 6. Filas con seller_city que contienen comas (origen del bug de línea 104864)
SELECT
    seller_city,
    seller_state,
    COUNT(*) AS filas
FROM olist_raw
WHERE seller_city LIKE '%,%'
GROUP BY seller_city, seller_state
ORDER BY filas DESC
LIMIT 10;
