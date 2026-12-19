-- Raw facts are retained; the earliest ingest wins per logical ID.
-- The clean views exclude invalid references and impossible timeline/status combinations.
-- This deterministic first-record policy is for the demo, not an authoritative conflict-resolution rule.
CREATE VIEW order_candidates AS
SELECT Ingest_ID, Order_ID, Customer_ID, Order_Date, Route_ID, Warehouse_ID, Order_Amount, Delivery_Type, Payment_Mode
FROM (
    SELECT o.*, ROW_NUMBER() OVER (PARTITION BY Order_ID ORDER BY Ingest_ID) AS rn
    FROM raw_orders o
) ranked WHERE rn=1;

CREATE VIEW order_audit AS
SELECT o.*, CASE
    WHEN r.Route_ID IS NULL THEN 'Unknown route'
    WHEN w.Warehouse_ID IS NULL THEN 'Unknown warehouse'
    WHEN o.Order_Amount < 0 THEN 'Negative order amount'
    ELSE 'Valid' END AS QC_Status
FROM order_candidates o
LEFT JOIN routes r ON r.Route_ID=o.Route_ID
LEFT JOIN warehouses w ON w.Warehouse_ID=o.Warehouse_ID;

CREATE VIEW clean_orders AS
SELECT Ingest_ID, Order_ID, Customer_ID, Order_Date, Route_ID, Warehouse_ID, Order_Amount, Delivery_Type, Payment_Mode
FROM order_audit WHERE QC_Status='Valid';

CREATE VIEW shipment_candidates AS
SELECT Ingest_ID, Shipment_ID, Order_ID, Agent_ID, Route_ID, Warehouse_ID, Pickup_Date,
       Delivery_Date, Delivery_Status, Delay_Hours, Delay_Reason
FROM (
    SELECT s.*, ROW_NUMBER() OVER (PARTITION BY Shipment_ID ORDER BY Ingest_ID) AS rn
    FROM raw_shipments s
) ranked WHERE rn=1;

CREATE VIEW shipment_audit AS
SELECT s.*, CASE
    WHEN o.Order_ID IS NULL THEN 'Unknown or invalid order'
    WHEN r.Route_ID IS NULL THEN 'Unknown route'
    WHEN w.Warehouse_ID IS NULL THEN 'Unknown warehouse'
    WHEN a.Agent_ID IS NULL THEN 'Unknown agent'
    WHEN s.Route_ID <> o.Route_ID OR s.Warehouse_ID <> o.Warehouse_ID THEN 'Order route/warehouse mismatch'
    WHEN s.Pickup_Date < o.Order_Date THEN 'Pickup before order'
    WHEN s.Delivery_Date < s.Pickup_Date THEN 'Delivery before pickup'
    WHEN s.Delivery_Status NOT IN ('Delivered','In Transit','Returned') THEN 'Unknown status'
    WHEN s.Delivery_Status='Delivered' AND s.Delivery_Date IS NULL THEN 'Missing delivered timestamp'
    WHEN s.Delivery_Status<>'Delivered' AND s.Delivery_Date IS NOT NULL THEN 'Unexpected delivered timestamp'
    ELSE 'Valid' END AS QC_Status
FROM shipment_candidates s
LEFT JOIN clean_orders o ON o.Order_ID=s.Order_ID
LEFT JOIN routes r ON r.Route_ID=s.Route_ID
LEFT JOIN warehouses w ON w.Warehouse_ID=s.Warehouse_ID
LEFT JOIN delivery_agents a ON a.Agent_ID=s.Agent_ID;

CREATE VIEW clean_shipments AS
SELECT Ingest_ID, Shipment_ID, Order_ID, Agent_ID, Route_ID, Warehouse_ID, Pickup_Date,
       Delivery_Date, Delivery_Status, Delay_Hours, Delay_Reason
FROM shipment_audit WHERE QC_Status='Valid';

-- Optional imputation for reporting historical recorded delays, not for the primary on-time KPI.
-- Only completed deliveries with nonnegative recorded delay contribute to route means.
CREATE VIEW route_recorded_delay AS
SELECT Route_ID, AVG(Delay_Hours) AS Route_Mean_Recorded_Delay
FROM clean_shipments WHERE Delivery_Status='Delivered' AND Delay_Hours >= 0 GROUP BY Route_ID;

CREATE VIEW recorded_delay_audit AS
SELECT s.Shipment_ID, s.Route_ID, s.Delivery_Status, s.Delay_Hours AS Recorded_Delay_Hours,
    CASE WHEN s.Delivery_Status='Delivered'
         THEN COALESCE(CASE WHEN s.Delay_Hours>=0 THEN s.Delay_Hours END, d.Route_Mean_Recorded_Delay) END
         AS Filled_Recorded_Delay_Hours,
    CASE WHEN s.Delivery_Status='Delivered' AND (s.Delay_Hours IS NULL OR s.Delay_Hours<0)
                   AND d.Route_Mean_Recorded_Delay IS NOT NULL THEN 1 ELSE 0 END AS Is_Imputed
FROM clean_shipments s LEFT JOIN route_recorded_delay d ON d.Route_ID=s.Route_ID;
