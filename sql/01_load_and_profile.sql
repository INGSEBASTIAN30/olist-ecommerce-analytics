-- ============================================================================
-- 01_load_and_profile.sql
-- Objetivo: Cargar (o referenciar) las 9 tablas CSV de Olist y obtener el
--           perfilado inicial: conteo de filas y rango de fechas.
-- Motor sugerido: DuckDB (ejemplo abajo) o PostgreSQL (COPY / import DBeaver).
-- ============================================================================

-- Ejemplo rápido para DuckDB (ajusta la ruta si ejecutas fuera de la raíz):
-- SELECT COUNT(*) AS total_orders FROM read_csv_auto('data/olist_orders_dataset.csv');

-- TODO (Semana 1 - Sábado):
-- 1. Carga o crea vistas para las 9 tablas CSV ubicadas en data/.
-- 2. Verifica conteo de filas de cada tabla.
-- 3. Consulta MIN(order_purchase_timestamp) y MAX(order_purchase_timestamp).
-- 4. Revisa la distribución de order_status (COUNT y % por estado).
