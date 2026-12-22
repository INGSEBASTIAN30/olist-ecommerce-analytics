-- ============================================================================
-- 00_postgres_create_and_load.sql
-- Objetivo: Crear la tabla public.olist_raw en PostgreSQL 17 con tipos exactos
--           y cargar el CSV de Olist (53.58 MB, 113 390 filas) usando \copy.
--
-- Cómo ejecutarlo desde PowerShell (dentro de la raíz del proyecto):
--   & "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres -d olist -f sql\00_postgres_create_and_load.sql
--
-- (Te pedirá tu contraseña del usuario postgres).
-- ============================================================================

DROP TABLE IF EXISTS public.olist_raw;

CREATE TABLE public.olist_raw (
    row_index                     INTEGER,
    order_id                      TEXT,
    order_item_id                 INTEGER,
    customer_id                   TEXT,
    customer_unique_id            TEXT,
    customer_zip_code_prefix      TEXT,
    customer_city                 TEXT,
    customer_state                TEXT,
    product_id                    TEXT,
    product_category_name         TEXT,
    product_name_lenght           NUMERIC,
    product_description_lenght    NUMERIC,
    product_photos_qty            NUMERIC,
    product_weight_g              NUMERIC,
    product_length_cm             NUMERIC,
    product_height_cm             NUMERIC,
    product_width_cm              NUMERIC,
    seller_id                     TEXT,
    seller_city                   TEXT,
    seller_state                  TEXT,
    seller_zip_code_prefix        TEXT,
    payment_type                  TEXT,
    payment_sequential            INTEGER,
    payment_installments          INTEGER,
    price                         NUMERIC(12, 2),
    freight_value                 NUMERIC(12, 2),
    payment_value                 NUMERIC(12, 2),
    shipping_limit_date           TIMESTAMP,
    order_purchase_timestamp      TIMESTAMP,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    day_of_purchase               TEXT,
    month_of_purchase             TEXT,
    year_of_purchase              INTEGER,
    "month/year_of_purchase"      TEXT,
    order_status                  TEXT,
    order_unique_id               TEXT
);

\copy public.olist_raw FROM 'C:/Users/ingse/.gemini/antigravity/scratch/olist-ecommerce-analytics/data/Brazilian E-Commerce Public Dataset by Olist.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', QUOTE '"', ESCAPE '"', ENCODING 'UTF8');

-- Verificación inmediata (debe coincidir con DuckDB: 113390 / 95128 / 92081)
SELECT
    COUNT(*) AS filas_totales,
    COUNT(DISTINCT order_id) AS pedidos_unicos,
    COUNT(DISTINCT customer_unique_id) AS clientes_reales
FROM public.olist_raw;
