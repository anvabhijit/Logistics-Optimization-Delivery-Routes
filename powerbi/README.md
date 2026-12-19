# Reconstruct the synthetic Power BI dashboard

The original PBIX contains an embedded model whose source data cannot be verified, so it is not redistributed. The public repository instead supplies reproducible CSVs and the following rebuild instructions. Power BI Desktop was not available to validate the interactive report.

1. Open Power BI Desktop and use **Get data → Text/CSV** to load `data/demo_exports/powerbi_shipments.csv`. Rename the query/table to **Shipments**.
2. Import `data/demo_exports/warehouse_daily_utilization.csv`. Rename it **WarehouseDaily**.
3. Set Pickup_Day to Date, On_Time to Whole Number (preserve blanks), transit/delay to Decimal Number, capacity/counts to Whole Number, and IDs to Text. Apply changes. Do not replace missing delay/on-time with zero.
4. Create the measures below one at a time, using the indicated table names.

```dax
Total Shipments = COUNTROWS(Shipments)

Delivered Shipments =
CALCULATE(COUNTROWS(Shipments), Shipments[Delivery_Status] = "Delivered")

On-Time Shipments =
CALCULATE(COUNTROWS(Shipments), Shipments[On_Time] == 1)

Delayed Shipments =
CALCULATE(COUNTROWS(Shipments), Shipments[On_Time] == 0)

On-Time Rate = DIVIDE([On-Time Shipments], [Delivered Shipments])

Delay Rate = DIVIDE([Delayed Shipments], [Delivered Shipments])

Average Delay Hours = AVERAGE(Shipments[Calculated_Delay_Hours])

Warehouse Utilization =
DIVIDE(SUM(WarehouseDaily[Shipments_Handled]), SUM(WarehouseDaily[Capacity_per_day]))
```

The strict equality operator in the count measures prevents a blank On_Time value from being counted as zero. Format On-Time Rate, Delay Rate and Warehouse Utilization as percentages; Average Delay Hours as a decimal number. The measure ratios follow the SQL definitions (DAX syntax supplied, not runtime-tested).

## Suggested visual layout

- KPI cards: Total Shipments, Delivered Shipments, On-Time Rate, Average Delay Hours.
- Route chart: Route_ID on the axis and Delay Rate as value; sort descending.
- Status chart: Delivery_Status by Total Shipments.
- Agent chart: Agent_ID by On-Time Rate, with delivered count alongside.
- Warehouse chart: WarehouseDaily[Warehouse_ID] by Warehouse Utilization.
- Date line chart: WarehouseDaily[Pickup_Day] by Warehouse Utilization; use a warehouse slicer for that table.

The two tables have different grains. Do not join them row-to-row. A basic version can keep them separate and use table-specific filters. If synchronized warehouse and date slicers are needed, build separate conformed date and warehouse dimension tables and single-direction one-to-many relationships to both facts; use fields from those dimensions in the slicers. Avoid a direct many-to-many fact-table relationship.

Unfiltered totals should be 720 shipments, 656 delivered, 493 on time, 163 late, 75.15% on-time rate and 3.04 hours average delay. Warehouse utilization over all 30 days is 75% across the four warehouses (720 dispatches / 960 capacity). All data is synthetic and the visual must be labeled accordingly.
