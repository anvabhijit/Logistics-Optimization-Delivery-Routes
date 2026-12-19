-- One snapshot per shipment; no event-history table, so latest event inference
-- is not possible. Preserve all three supplied statuses rather than guessing.
-- result: shipment_status_snapshot
SELECT Shipment_ID,Order_ID,Route_ID,Delivery_Date,Delivery_Status
FROM shipment_metrics ORDER BY Shipment_ID;

-- result: route_status_mix
SELECT Route_ID,COUNT(*) AS Total_Shipments,
       SUM(CASE WHEN Delivery_Status='Delivered' THEN 1 ELSE 0 END) AS Delivered,
       SUM(CASE WHEN Delivery_Status='In Transit' THEN 1 ELSE 0 END) AS In_Transit,
       SUM(CASE WHEN Delivery_Status='Returned' THEN 1 ELSE 0 END) AS Returned
FROM shipment_metrics GROUP BY Route_ID ORDER BY Route_ID;

-- result: majority_unfinished_routes
SELECT Route_ID,COUNT(*) AS Total_Shipments,
       SUM(CASE WHEN Delivery_Status IN ('In Transit','Returned') THEN 1 ELSE 0 END) AS Not_Delivered,
       ROUND(100.0*SUM(CASE WHEN Delivery_Status IN ('In Transit','Returned') THEN 1 ELSE 0 END)/COUNT(*),2) AS Not_Delivered_Pct
FROM shipment_metrics GROUP BY Route_ID
HAVING 1.0*SUM(CASE WHEN Delivery_Status IN ('In Transit','Returned') THEN 1 ELSE 0 END)/COUNT(*)>0.5
ORDER BY Not_Delivered_Pct DESC,Route_ID;

-- result: delay_reasons
SELECT Delay_Reason,COUNT(*) AS Delayed_Shipments FROM shipment_metrics
WHERE On_Time=0 AND Delay_Reason IS NOT NULL AND TRIM(Delay_Reason)<>''
GROUP BY Delay_Reason ORDER BY Delayed_Shipments DESC,Delay_Reason;

-- result: severe_delay_orders
SELECT Shipment_ID,Order_ID,Route_ID,Calculated_Delay_Hours,Pickup_Date,Delivery_Date
FROM shipment_metrics WHERE Calculated_Delay_Hours>120 ORDER BY Calculated_Delay_Hours DESC,Shipment_ID;
