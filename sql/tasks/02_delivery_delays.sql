-- Actual transit is not the same as delay. Delay is elapsed hours above the
-- route schedule, floored at zero. Undelivered shipments have no completion KPI.
-- result: shipment_delay_detail
SELECT Shipment_ID, Route_ID, Pickup_Date, Delivery_Date, Transit_Hours, Expected_Hours,
       Calculated_Delay_Hours, On_Time
FROM shipment_metrics WHERE On_Time IS NOT NULL ORDER BY Shipment_ID;

-- result: top_delayed_routes
SELECT Route_ID, COUNT(*) AS Delivered_Shipments, ROUND(AVG(Calculated_Delay_Hours),2) AS Avg_Delay_Hours
FROM shipment_metrics WHERE On_Time IS NOT NULL
GROUP BY Route_ID ORDER BY Avg_Delay_Hours DESC, Route_ID LIMIT 10;

-- result: warehouse_delay_rank
SELECT Shipment_ID, Warehouse_ID, Calculated_Delay_Hours,
       RANK() OVER (PARTITION BY Warehouse_ID ORDER BY Calculated_Delay_Hours DESC) AS Delay_Rank
FROM shipment_metrics WHERE On_Time IS NOT NULL ORDER BY Warehouse_ID, Delay_Rank, Shipment_ID;

-- result: service_level_delays
SELECT Delivery_Type, COUNT(*) AS Delivered_Shipments,
       ROUND(AVG(Calculated_Delay_Hours),2) AS Avg_Delay_Hours
FROM shipment_metrics WHERE On_Time IS NOT NULL GROUP BY Delivery_Type ORDER BY Delivery_Type;
