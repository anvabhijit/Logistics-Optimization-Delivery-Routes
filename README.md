# Logistics Optimization for Delivery Routes

SQL-powered logistics performance analytics for delivery routes, warehouse capacity, service reliability, and delivery agent performance. Based on an original Internshala coursework project using a FedEx-themed logistics brief. This is an independent educational portfolio project, not a FedEx system or verified carrier analysis.

> **Data provenance:** The original five source tables were not included in the coursework ZIP. This repository contains a reproducible fictional shipment dataset (seed 42), covering 30 pickup days in November 2025. All findings and visuals describe simulated data, not real carrier operations.

![Synthetic logistics dashboard](assets/demo_logistics_dashboard.png)

## Objectives

- Clean and validate relational shipment and order data.
- Measure delivery delay relative to the expected route transit time.
- Identify high-delay routes and prioritize route/hub combinations for investigation.
- Compare warehouse utilization, delivery-agent performance, and service types.
- Export reporting-ready tables for Power BI.

## SQL workflow

The project uses joins, aggregation, conditional logic, common table expressions, subqueries and window functions.

| Task | SQL script | Focus |
|---|---|---|
| 1 | [Data quality](sql/tasks/01_data_quality.sql) | Duplicate records, invalid references and dates, missing recorded delay audit |
| 2 | [Delivery delays](sql/tasks/02_delivery_delays.sql) | Actual transit versus expected time, route ranking, service-level comparison |
| 3 | [Route optimization](sql/tasks/03_route_optimization.sql) | Transit efficiency, high delay rates, hub pairs |
| 4 | [Warehouse performance](sql/tasks/04_warehouse_performance.sql) | Delay comparison, CTEs, window rankings |
| 5 | [Agent performance](sql/tasks/05_agent_performance.sql) | Per-route rankings, below-target agents and cohort comparison |
| 6 | [Shipment tracking](sql/tasks/06_shipment_tracking.sql) | Status snapshots, reason counts and exceptional delays |
| 7 | [KPI reporting](sql/tasks/07_kpi_reporting.sql) | Source-country delays, on-time percentage, daily and period capacity, BI exports |

## Demo findings

| KPI | Synthetic result |
|---|---:|
| Raw shipment rows | 723 |
| Valid shipments | 720 |
| Completed deliveries | 656 |
| On-time deliveries | 493 |
| Delayed completed deliveries | 163 |
| In transit / returned | 45 / 19 |
| On-time rate among completed deliveries | 75.15% |
| Mean positive-or-zero delay across completed deliveries | 3.04 hours |
| Routes with more than 20% delayed deliveries | 4 |
| Highest period utilization | W002 — 94.76% |

See the [analysis report](reports/demo_analysis.md) for the measured demo results, suggested investigations and limitations.

## Run locally

### Option 1 — SQLite (tested, no additional package needed)

With Python 3.10+ installed, open PowerShell in the repository root:

```powershell
python scripts/generate_demo_data.py
python scripts/run_demo.py
python -m unittest discover -s tests -v
```

The runner creates a fresh in-memory SQLite database, executes all 34 named result queries across the seven tasks, and writes CSV outputs under `data/results/`. The original SQL logic was written for MySQL; this portable runner makes the same analyses reproducible without a database server.

To recreate the static dashboard preview from the committed synthetic exports:

```powershell
python -m pip install -r requirements.txt
python scripts/generate_summary_chart.py
```

### Option 2 — MySQL 8 (dialect supplied, server execution not tested)

The original coursework used MySQL. In a MySQL 8.0.16+ client with permission to create a database, run these scripts in order using the SQL editor, or launch the interactive client from the repository root and use:

```sql
SOURCE sql/mysql/00_schema.sql;
SOURCE sql/01_demo_data.sql;
SOURCE sql/02_cleaning.sql;
SOURCE sql/mysql/03_metrics.sql;
SOURCE sql/tasks/01_data_quality.sql;
SOURCE sql/tasks/02_delivery_delays.sql;
SOURCE sql/tasks/03_route_optimization.sql;
SOURCE sql/tasks/04_warehouse_performance.sql;
SOURCE sql/tasks/05_agent_performance.sql;
SOURCE sql/tasks/06_shipment_tracking.sql;
SOURCE sql/tasks/07_kpi_reporting.sql;
```

The schema creates a new database named `logistics_portfolio_demo`. Use a fresh database and do not execute against a production database. The SQLite schema does not create a server database; the two dialects use different timestamp-difference functions. No MySQL service was available for execution validation.

### Power BI

Import the clean synthetic [shipment-level export](data/demo_exports/powerbi_shipments.csv) and [warehouse-day export](data/demo_exports/warehouse_daily_utilization.csv) into Power BI Desktop. The [Power BI guide](powerbi/README.md) includes DAX measures, column types and visual suggestions. The screenshot above is generated from verified SQL exports, not a Power BI screenshot. The interactive report must be rebuilt locally; Power BI and DAX were not runtime-tested here.

## KPI definitions

| Metric | Definition |
|---|---|
| Actual transit | Delivered timestamp minus pickup timestamp, in fractional hours |
| Calculated delay | Max(actual transit − expected route transit, 0), for completed deliveries |
| On-time delivery % | Completed deliveries at or before expected transit / completed deliveries × 100 |
| Route delay % | Completed deliveries exceeding expected transit / completed deliveries × 100 |
| Distance-to-time ratio | Route distance / actual average completed transit, in km/h; a descriptive proxy |
| Warehouse utilization | Pickup dispatches / capacity for the equivalent day or observation period × 100 |

Missing recorded delay values are imputed using the mean recorded delay for that route in a separate audit view. Calculated delay and on-time metrics use valid timestamps and route expectations, not the imputation. Non-delivered shipments retain their status but have null completion metrics. The shipment table captures one status snapshot, not a sequence of tracking events.

## Original coursework and revised implementation

The [archived original SQL](archive/original_coursework_sql.txt) is included for historical comparison only. The executable scripts correct the original distinction between transit and delay, the agent rating field, country-level aggregation, denominator selection and daily/period capacity mismatches. They also preserve returned shipments and retain raw records for a transparent cleaning audit. All synthetic timestamps use ISO date-time format; heterogeneous original timestamp formats could not be tested.

The original Power BI PBIX and presentation are kept in the user's private source archive, rather than publishing an embedded dataset, screenshots, historical findings and an external submission video link that cannot be verified. The original assignment PDF is not distributed.

## Project structure

```text
sql/
  mysql/            MySQL schema and timestamp metric view
  sqlite/           SQLite schema and timestamp metric view
  01_demo_data.sql  Reproducible synthetic seed
  02_cleaning.sql   Deduplication and audit views
  tasks/            Seven analysis SQL scripts
scripts/            Seed generator, SQL runner and chart generator
data/demo_exports/  Selected synthetic reporting CSVs
assets/             Static dashboard preview
powerbi/            Import guide and DAX measures
reports/            Demo findings and investigation recommendations
archive/            Historical original SQL (not executable)
tests/              Five workflow and KPI consistency tests
```

**Validation:** All 34 named SQL result queries executed successfully with SQLite, all five automated tests passed and the published CSVs were checked against regenerated results.

## Limitations

This project identifies performance bottlenecks for investigation; it does not implement a routing solver, GPS navigation, predictive delay model or validated cost savings. Distance and transit data are simulated, transport modes are not separated, and route averages may mask service-level differences. Agent comparisons are descriptive and affected by route/service mix and sample size. Do not draw operational conclusions about real companies or workers from the demonstration.
