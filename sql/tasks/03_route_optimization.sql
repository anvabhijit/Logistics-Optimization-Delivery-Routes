-- Aggregate actual transit, delay and on-time performance. Rate denominator is
-- completed deliveries only. Distance / elapsed time is a descriptive km/h proxy.
-- result: route_performance
SELECT Route_ID, Source_City, Destination_City, Distance_KM, COUNT(*) AS Delivered_Shipments,
       ROUND(AVG(Transit_Hours),2) AS Avg_Transit_Hours,
       ROUND(AVG(Calculated_Delay_Hours),2) AS Avg_Delay_Hours,
       ROUND(Distance_KM/NULLIF(AVG(Transit_Hours),0),2) AS Distance_Time_KMH,
       ROUND(100.0*SUM(1-On_Time)/NULLIF(COUNT(*),0),2) AS Delay_Pct
FROM shipment_metrics WHERE On_Time IS NOT NULL
GROUP BY Route_ID,Source_City,Destination_City,Distance_KM ORDER BY Route_ID;

-- result: lowest_distance_time
SELECT Route_ID, COUNT(*) AS Delivered_Shipments,
       ROUND(MAX(Distance_KM)/NULLIF(AVG(Transit_Hours),0),2) AS Distance_Time_KMH
FROM shipment_metrics WHERE On_Time IS NOT NULL
GROUP BY Route_ID ORDER BY Distance_Time_KMH, Route_ID LIMIT 3;

-- result: high_delay_routes
SELECT Route_ID, COUNT(*) AS Delivered_Shipments, SUM(1-On_Time) AS Delayed_Shipments,
       ROUND(100.0*SUM(1-On_Time)/COUNT(*),2) AS Delay_Pct
FROM shipment_metrics WHERE On_Time IS NOT NULL GROUP BY Route_ID
HAVING 100.0*SUM(1-On_Time)/COUNT(*)>20 ORDER BY Delay_Pct DESC,Route_ID;

-- result: high_delay_hub_pairs
SELECT Route_ID, Warehouse_ID, COUNT(*) AS Delivered_Shipments,
       ROUND(AVG(Calculated_Delay_Hours),2) AS Avg_Delay_Hours,
       ROUND(100.0*SUM(1-On_Time)/COUNT(*),2) AS Delay_Pct
FROM shipment_metrics WHERE On_Time IS NOT NULL GROUP BY Route_ID,Warehouse_ID
HAVING COUNT(*)>=10 AND 100.0*SUM(1-On_Time)/COUNT(*)>20 ORDER BY Delay_Pct DESC,Route_ID,Warehouse_ID;
