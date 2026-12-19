# Synthetic demo data

The original source tables are unavailable. No real employees, customer names, addresses, feedback or transactions are included. The data generator uses a fixed seed, simulated route durations and deliberately chosen delay probabilities. City labels are illustrative and the distances and capacities are fictional example values.

The generated SQL seed populates 8 routes, 4 warehouses, 12 synthetic delivery-agent IDs, 30 calendar days, 722 raw order rows and 723 raw shipment rows. The cleaning workflow yields 720 orders and 720 shipments. There is one duplicate order, one duplicate shipment, an invalid order route, an orphan shipment, an impossible delivery timestamp, and some missing recorded delay values.

## Table grain and schema

| Table | Grain | Key columns |
|---|---|---|
| routes | One route | Route_ID, Source_City, Source_Country, Destination_City, Destination_Country, Distance_KM, Avg_Transit_Time_Hours |
| warehouses | One warehouse | Warehouse_ID, City, Country, Capacity_per_day |
| delivery_agents | One synthetic agent | Agent_ID, Zone, Zone_Country, Experience_Years, Avg_Rating |
| calendar_days | One date | Day; 30 November pickup dates |
| raw_orders | One ingested record, including duplicates | Ingest_ID, Order_ID, Customer_ID, Order_Date, Route_ID, Warehouse_ID, Order_Amount, Delivery_Type, Payment_Mode |
| raw_shipments | One ingested shipment snapshot, including invalid rows | Ingest_ID, Shipment_ID, Order_ID, Agent_ID, Route_ID, Warehouse_ID, Pickup_Date, Delivery_Date, Delivery_Status, Delay_Hours, Delay_Reason |

Original name/feedback fields were intentionally omitted. Facts are staged with ingestion keys so the audit can find duplicate business IDs and invalid links rather than silently rejecting them on initial load. Deduplication retains the earliest ingested row and records duplicate groups. Exclusions are visible in the audit views. The demo uses normalized ISO timestamps on import and a fixed observation calendar; a new source requires schema, timestamp and observation-period validation.

## Published CSVs

Eight selected result CSVs are in `demo_exports/`; the runner exports all 34 named result queries into ignored `results/`. The Power BI shipment export has one row per valid shipment with completion metrics null for non-delivered shipments. The warehouse utilization export has one row per warehouse per day including zero dispatch days, so its capacity is additive over the date window.

All numbers are demonstrations only. Do not commit private operational data, reports or dashboard caches.
