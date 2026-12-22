# Bitácora — Semana 1

## Logros
- [x] Entorno verificado (Git, VS Code, Python, Excel, winget)
- [x] DBeaver (`26.3.0`), PostgreSQL (`17.12`), DuckDB (`2.0.1`) y GitHub CLI (`2.108.0`) instalados
- [ ] Agregar `C:\Program Files\PostgreSQL\17\bin` al `PATH` (opcional, para usar `psql` desde cualquier terminal)
- [x] Primer commit y push al repositorio en GitHub (`INGSEBASTIAN30/olist-ecommerce-analytics`)
- [ ] Excel express (tablas dinámicas, `XLOOKUP`, Power Query)
- [ ] SQLBolt lecciones 1–12
- [x] Primer perfilado SQL con DuckDB ejecutado (`01_load_and_profile.sql`) sobre CSV pre-unido (falta opcional: bajar las 9 tablas oficiales para `order_reviews`)

## Errores que cometí y cómo los resolví
1. **Error de `gh repo create` ("not a git repository"):** estaba ejecutando los comandos en `C:\Users\ingse` en lugar de entrar con `cd` a la carpeta del proyecto.
2. **Error de conversión en DuckDB (línea 104864 — `"566.4"` no es `TIMESTAMP`):** la auto-detección sobre las primeras 20 480 filas no encontró comillas y fijó `quote = (empty)`. Al llegar a `"rio de janeiro, rio de janeiro, brasil"`, partió las comas internas y desplazó las columnas +2 posiciones. **Solución:** declarar explícitamente `quote = '"'` y `escape = '"'` en `read_csv_auto(...)`.
