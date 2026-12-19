-- result: source_country_delay
SELECT Source_Country,COUNT(*) AS Delivered_Shipments,ROUND(AVG(Calculated_Delay_Hours),2) AS Avg_Delay_Hours
FROM shipment_metrics WHERE On_Time IS NOT NULL GROUP BY Source_Country ORDER BY Avg_Delay_Hours DESC,Source_Country;

-- result: overall_delivery_kpi
SELECT COUNT(*) AS Total_Shipments,COUNT(On_Time) AS Delivered_Shipments,
       SUM(CASE WHEN On_Time=1 THEN 1 ELSE 0 END) AS On_Time_Shipments,
       SUM(CASE WHEN On_Time=0 THEN 1 ELSE 0 END) AS Delayed_Shipments,
       ROUND(100.0*AVG(On_Time),2) AS On_Time_Pct,
       ROUND(AVG(Calculated_Delay_Hours),2) AS Avg_Delay_Hours
FROM shipment_metrics;

-- result: route_delay_kpi
SELECT Route_ID,COUNT(*) AS Delivered_Shipments,
       ROUND(AVG(Calculated_Delay_Hours),2) AS Avg_Delay_Hours
FROM shipment_metrics WHERE On_Time IS NOT NULL GROUP BY Route_ID ORDER BY Avg_Delay_Hours DESC,Route_ID;

-- result: warehouse_daily_utilization
-- Every warehouse/day in the fixed demo observation period, including zero pickups.
-- Counts dispatch pickups, not delivery completions. Above 100% is possible.
SELECT w.Warehouse_ID,c.Day AS Pickup_Day,w.Capacity_per_day,COUNT(s.Shipment_ID) AS Shipments_Handled,
       ROUND(100.0*COUNT(s.Shipment_ID)/NULLIF(w.Capacity_per_day,0),2) AS Utilization_Pct
FROM warehouses w CROSS JOIN calendar_days c
LEFT JOIN shipment_metrics s ON s.Warehouse_ID=w.Warehouse_ID AND s.Pickup_Day=c.Day
GROUP BY w.Warehouse_ID,c.Day,w.Capacity_per_day ORDER BY w.Warehouse_ID,c.Day;

-- result: warehouse_period_utilization
WITH daily AS (
  SELECT w.Warehouse_ID,c.Day AS Pickup_Day,w.Capacity_per_day,COUNT(s.Shipment_ID) AS Handled
  FROM warehouses w CROSS JOIN calendar_days c
  LEFT JOIN shipment_metrics s ON s.Warehouse_ID=w.Warehouse_ID AND s.Pickup_Day=c.Day
  GROUP BY w.Warehouse_ID,c.Day,w.Capacity_per_day
)
SELECT Warehouse_ID,COUNT(*) AS Observed_Days,SUM(Handled) AS Shipments_Handled,
       SUM(Capacity_per_day) AS Period_Capacity,ROUND(100.0*SUM(Handled)/NULLIF(SUM(Capacity_per_day),0),2) AS Utilization_Pct
FROM daily GROUP BY Warehouse_ID ORDER BY Utilization_Pct DESC,Warehouse_ID;

-- result: powerbi_shipments
-- A clean, denormalized shipment fact export, with null KPI fields for unfinished shipments.
SELECT Shipment_ID,Order_ID,Route_ID,Warehouse_ID,Agent_ID,Source_Country,Source_City,Destination_City,
       Delivery_Type,Pickup_Day,Delivery_Status,Transit_Hours,Expected_Hours,Calculated_Delay_Hours,On_Time,Delay_Reason
FROM shipment_metrics ORDER BY Shipment_ID;
