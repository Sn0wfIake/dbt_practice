# Cafetal: proyecto dbt de 0 a pro

Cafetal es una tienda (inventada) de café por suscripción. Tú modelas sus datos con **Snowflake + dbt Cloud + Git**.
Aquí solo hay datos, semillas, una consulta heredada y los enunciados. El código lo escribes tú.

## Datos

| Tabla (CAFETAL.RAW) | Contenido |
|---|---|
| CUSTOMERS | clientes: email, país, plan (free / monthly / annual), updated_at |
| PRODUCTS | catálogo, precios en céntimos |
| ORDERS | pedidos: placed, shipped, delivered, returned, cancelled |
| ORDER_ITEMS | líneas de pedido |
| PAYMENTS | intentos de pago: success o failed, importe en céntimos |

Semillas en `seeds/`: países, categorías y métodos de pago.
Los datos traen problemas a propósito. Encuéntralos con tests, no leyendo los scripts de carga.

## Reglas de negocio

1. Un cliente por `customer_id`: la fila con `updated_at` más reciente.
2. Los clientes con email `@cafetal.test` son de pruebas y se excluyen.
3. Ingreso = pagos `success` de pedidos que no estén `cancelled` ni `returned`.
4. Los emails van en minúsculas y sin espacios; los países, en mayúsculas.
5. Los pedidos cuyo cliente no existe no cuentan en los informes, pero un test debe avisar.

---

## Nivel 0 · Preparación
- [ ] En Snowsight: ejecuta `snowflake/01_setup.sql` y después `snowflake/02_load_day1.sql`.
- [ ] En dbt Cloud: crea un proyecto, conéctalo a Snowflake (database `CAFETAL`, warehouse `CAFETAL_WH`, schema de desarrollo `DEV`) y a este repositorio.
- [ ] Elige una versión **v1** de dbt en el entorno (no v2 / Fusion): el examen es de 1.11.
- [ ] En Studio IDE: crea una rama, pulsa *Initialize dbt project* (o escribe tú `dbt_project.yml`) y borra `models/example`.

## Nivel 1 · Sources
- [ ] Declara las 5 tablas como sources en YAML.
- [ ] Añade `loaded_at_field: _loaded_at` y freshness (warn 1 día, error 7 días) y ejecuta `dbt source freshness`. Una tabla debe avisar: ¿cuál?
- [ ] Ejecuta `dbt ls --select source:*`.

## Nivel 2 · Seeds
- [ ] `dbt seed`. Fuerza `is_offline` a boolean con `column_types`.
- [ ] Documenta las semillas y ponles tests. ¿Cuándo necesitas `--full-refresh`?

## Nivel 3 · Staging
- [ ] Un modelo `stg_` por source, como vista, usando `source()`. Solo renombrar, castear, limpiar y deduplicar.
- [ ] Crea una macro `cents_to_eur(columna)` y úsala.
- [ ] Configura materialización y schema por carpeta en `dbt_project.yml`.

## Nivel 4 · Intermediate y marts
- [ ] Un intermediate (prueba `ephemeral`) que sume los pagos por pedido.
- [ ] `dim_customers`, `dim_products`, `fct_orders`, `fct_order_items`.
- [ ] Mira el DAG, usa `dbt compile` y `dbt show`, y explica cada materialización elegida.
- [ ] Documenta con doc blocks y genera la documentación.

## Nivel 5 · Tests
- [ ] Genéricos: `unique`, `not_null`, `relationships`, `accepted_values`.
- [ ] El test de huérfanos con `severity: warn` (y prueba `error_if` / `warn_if`).
- [ ] Un test singular: ningún pedido enviado o entregado sin pago correcto. Ejecútalo antes y después del día 2 y explica la diferencia.
- [ ] Un test genérico propio: `is_positive`.
- [ ] Un unit test de la regla de ingresos (pago fallido y luego correcto; pedido devuelto).
- [ ] Prueba `store_failures` y `dbt build`: ¿qué pasa aguas abajo si falla un test?

## Nivel 6 · Snapshots e incrementales
- [ ] **Antes del día 2:** snapshot en YAML de clientes (estrategia `timestamp`) y ejecútalo.
- [ ] Haz `fct_orders` incremental con `unique_key` y estrategia `merge`.
- [ ] Ejecuta `snowflake/03_load_day2.sql` (una sola vez), después `dbt snapshot` y `dbt build`.
- [ ] ¿Entraron los pedidos atrasados y los cambios de estado? Si no, revisa tu filtro `is_incremental()`.
- [ ] Prueba `on_schema_change`, `--full-refresh` y la estrategia `delete+insert`.
- [ ] Extra: un modelo diario `microbatch` (`event_time`, `begin`, `batch_size`, `lookback`).

## Nivel 7 · Jinja y paquetes
- [ ] Instala `dbt_utils`, `codegen` y `audit_helper` (`packages.yml`, `dbt deps`).
- [ ] Usa `generate_surrogate_key` y `date_spine`.
- [ ] Un modelo con los importes por método de pago en columnas, con un bucle Jinja.
- [ ] Genera YAML con `codegen.generate_model_yaml`.

## Nivel 8 · Refactor
`legacy/customer_value_report.sql` funciona pero es ilegible. Crea antes las semillas.
- [ ] Guárdalo primero como modelo tal cual (tu línea base).
- [ ] Sustituye tablas fijas por `source()` / `ref()`.
- [ ] Pásalo a CTEs y luego a staging, intermediate y mart (`mart_customer_value`).
- [ ] Demuestra con `audit_helper.compare_relations` que el resultado es idéntico.
- [ ] Haz un commit por paso y abre un Pull Request.

## Nivel 9 · Governance
- [ ] Contrato en `dim_customers` con constraints. ¿Cuáles hace cumplir Snowflake?
- [ ] Versiona `fct_orders` (v2 cambia una columna), con `latest_version` y `deprecation_date`.
- [ ] Grupos y `access`: provoca un error con un modelo `private`.
- [ ] `grants` de `select` a un rol.

## Nivel 10 · Producción
- [ ] Un exposure para el dashboard de clientes y `dbt build --select +exposure:*`.
- [ ] Entorno de producción y un job con `dbt build` y `dbt source freshness`.
- [ ] Un job de CI en los Pull Requests con `state:modified+` y deferral.
- [ ] Rompe un modelo, mira el fallo y recupéralo con `dbt retry`.
- [ ] Prueba `dbt clone`, `--empty` y `--sample`.
- [ ] Extra: un modelo Python y un hook `on-run-end`.

Compara tus cifras con [COMPROBACIONES.md](COMPROBACIONES.md).
