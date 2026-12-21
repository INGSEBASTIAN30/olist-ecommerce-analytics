# Modelo de Datos y Granularidad — Olist

> Completa este documento durante la **Semana 2** después de perfilar las 9 tablas.

## Diagrama Entidad-Relación (borrador inicial)
```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : realiza
    ORDERS ||--|{ ORDER_ITEMS : contiene
    ORDERS ||--|{ ORDER_PAYMENTS : se_paga_con
    ORDERS ||--o{ ORDER_REVIEWS : recibe
    PRODUCTS ||--o{ ORDER_ITEMS : incluido_en
    SELLERS ||--o{ ORDER_ITEMS : vende
```

## Tabla de Granularidad (llenar con conteos reales)
| Tabla | Qué representa 1 fila (grano) | Clave Primaria (PK) | Filas | Notas / Trampas |
| :--- | :--- | :--- | :--- | :--- |
| `olist_customers_dataset` | 1 cliente asignado a un pedido | `customer_id` | Pendiente | `customer_unique_id` identifica a la persona real |
| `olist_orders_dataset` | 1 pedido | `order_id` | Pendiente | Revisar `order_status` |
| `olist_order_items_dataset` | 1 ítem dentro de un pedido | `(order_id, order_item_id)` | Pendiente | Relación 1-a-N con `orders` |
| `olist_order_payments_dataset` | 1 método/cuota de pago de un pedido | `(order_id, payment_sequential)` | Pendiente | Un pedido puede tener varios pagos |
| `olist_order_reviews_dataset` | 1 reseña | `review_id` | Pendiente | Verificar si un `review_id` se repite |
| `olist_products_dataset` | 1 producto del catálogo | `product_id` | Pendiente | Revisar categorías nulas |
| `olist_sellers_dataset` | 1 vendedor | `seller_id` | Pendiente | — |
| `olist_geolocation_dataset` | 1 punto geográfico por prefijo ZIP | No única | Pendiente | ¡Alta duplicación por `zip_code_prefix`! |
| `product_category_name_translation` | 1 categoría PT → EN | `product_category_name` | Pendiente | Revisar categorías faltantes |
