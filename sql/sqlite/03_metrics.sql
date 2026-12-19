-- SQLite computes elapsed hours using epoch seconds, retaining fractional hours.
CREATE VIEW shipment_transit AS
SELECT s.*, o.Delivery_Type, r.Source_Country, r.Source_City, r.Destination_City,
   r.Distance_KM, r.Avg_Transit_Time_Hours AS Expected_Hours,
   CASE WHEN s.Delivery_Status='Delivered'
        THEN (CAST(strftime('%s',s.Delivery_Date) AS INTEGER)-CAST(strftime('%s',s.Pickup_Date) AS INTEGER))/3600.0 END
        AS Transit_Hours
FROM clean_shipments s
JOIN clean_orders o ON o.Order_ID=s.Order_ID
JOIN routes r ON r.Route_ID=s.Route_ID;

CREATE VIEW shipment_metrics AS
SELECT t.*,
   CASE WHEN Transit_Hours IS NOT NULL THEN
        CASE WHEN Transit_Hours>Expected_Hours THEN Transit_Hours-Expected_Hours ELSE 0 END END AS Calculated_Delay_Hours,
   CASE WHEN Transit_Hours IS NOT NULL THEN CASE WHEN Transit_Hours<=Expected_Hours THEN 1 ELSE 0 END END AS On_Time,
   DATE(Pickup_Date) AS Pickup_Day
FROM shipment_transit t;
