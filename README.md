# Olist E-Commerce Analytics — Auditoría Comercial, Márgenes y Retención

Proyecto técnico end-to-end (Fase 1 del proceso de formación de **Analista de Datos → Ingeniero de Datos**).

## Problema de negocio
Un marketplace de e-commerce necesita diagnosticar:
1. Por qué cae la recompra de clientes después del primer pedido.
2. Qué categorías y vendedores concentran los ingresos vs. dónde se destruye experiencia por logística.
3. Cómo impactan los retrasos de entrega en las reseñas de los clientes.
4. Qué acciones concretas (priorizadas y cuantificadas) pueden mejorar retención y SLA logístico.

## Fuente de datos
- **Olist Brazilian E-Commerce Public Dataset** (Kaggle): ~100 000 pedidos reales (2016–2018) distribuidos en 9 tablas relacionales.
- Por buenas prácticas, **los archivos CSV crudos no se versionan en Git**. Descárgalos y colócalos en `data/` (ignorada por `.gitignore`).

## Stack tecnológico (Fase 1)
- **SQL:** DuckDB y/o PostgreSQL
- **Cliente SQL:** DBeaver Community
- **Control de versiones:** Git y GitHub (flujo por ramas + Pull Requests)

## Estructura del repositorio
```text
olist-ecommerce-analytics/
├── .gitignore
├── README.md
├── data/                            # CSV crudos locales (ignorados por Git)
├── docs/
│   ├── data_model.md                # Diagrama ER y grano de las 9 tablas
│   ├── data_quality_report.md       # Hallazgos de auditoría y decisiones de limpieza
│   └── mes1_executive_findings.md   # Resumen ejecutivo parcial (Mes 1)
├── sql/
│   ├── 01_load_and_profile.sql      # Carga y perfilado inicial
│   ├── 02_data_quality_audit.sql    # Nulos, duplicados, huérfanos y anomalías
│   ├── 03_kpi_overview.sql          # KPIs mensuales (GMV, pedidos, AOV, flete, SLA)
│   ├── 04_categories_and_logistics.sql
│   └── 05_pareto_and_growth.sql     # Crecimiento MoM y Pareto 80/20
└── notes/
    └── semana_01.md                 # Bitácora de aprendizaje y errores resueltos
```

## Diccionario inicial de KPIs
| KPI | Definición / Fórmula | Decisión de negocio que habilita |
| :--- | :--- | :--- |
| **GMV** | Suma del precio de ítems + flete (o solo ítems; documentar convención) | Dimensionar volumen bruto del marketplace |
| **Revenue Neto (Entregados)** | Valor pagado en pedidos con estado `delivered` | Evaluar ingresos efectivamente cumplidos |
| **AOV (Ticket Promedio)** | Revenue / número de pedidos entregados | Medir valor por compra (comparar con mediana) |
| **% Flete sobre Pedido** | `freight_value / price` | Detectar categorías donde el envío ahoga conversión |
| **Tasa de Entrega Tardía** | Pedidos entregados después de `order_estimated_delivery_date` / entregados | Priorizar mejoras logísticas y sellers críticos |
| **Tasa de Recompra** | Clientes únicos (`customer_unique_id`) con >= 2 pedidos / total clientes únicos | Medir retención real del marketplace |

## Cómo reproducir este proyecto
1. Clona el repositorio.
2. Descarga el dataset *Brazilian E-Commerce Public Dataset by Olist* y guarda los 9 CSV en `data/`.
3. Ejecuta los scripts de la carpeta `sql/` en orden numérico desde **DBeaver** (usando DuckDB o PostgreSQL).
