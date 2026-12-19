-- result: warehouse_performance
SELECT Warehouse_ID, COUNT(*) AS Total_Shipments, COUNT(On_Time) AS Delivered_Shipments,
       SUM(CASE WHEN On_Time=0 THEN 1 ELSE 0 END) AS Delayed_Shipments,
       SUM(CASE WHEN On_Time=1 THEN 1 ELSE 0 END) AS On_Time_Shipments,
       ROUND(AVG(Calculated_Delay_Hours),2) AS Avg_Delay_Hours,
       ROUND(100.0*AVG(On_Time),2) AS On_Time_Pct
FROM shipment_metrics GROUP BY Warehouse_ID ORDER BY Warehouse_ID;

-- result: top_delayed_warehouses
SELECT Warehouse_ID,COUNT(*) AS Delivered_Shipments,
       ROUND(AVG(Calculated_Delay_Hours),2) AS Avg_Delay_Hours
FROM shipment_metrics WHERE On_Time IS NOT NULL
GROUP BY Warehouse_ID ORDER BY Avg_Delay_Hours DESC,Warehouse_ID LIMIT 3;

-- result: above_global_delay
WITH global_avg AS (
  SELECT AVG(Calculated_Delay_Hours) AS Global_Avg FROM shipment_metrics
), warehouse_avg AS (
  SELECT Warehouse_ID,AVG(Calculated_Delay_Hours) AS Warehouse_Avg
  FROM shipment_metrics WHERE On_Time IS NOT NULL GROUP BY Warehouse_ID
)
SELECT Warehouse_ID,ROUND(Warehouse_Avg,2) AS Warehouse_Avg,ROUND(Global_Avg,2) AS Global_Avg
FROM warehouse_avg CROSS JOIN global_avg WHERE Warehouse_Avg>Global_Avg
ORDER BY Warehouse_Avg DESC,Warehouse_ID;

-- result: warehouse_ranking
WITH performance AS (
  SELECT Warehouse_ID,COUNT(*) AS Delivered_Shipments,AVG(On_Time) AS Rate
  FROM shipment_metrics WHERE On_Time IS NOT NULL GROUP BY Warehouse_ID
)
SELECT Warehouse_ID,Delivered_Shipments,ROUND(100.0*Rate,2) AS On_Time_Pct,
       RANK() OVER (ORDER BY Rate DESC) AS Performance_Rank
FROM performance ORDER BY Performance_Rank,Warehouse_ID;
