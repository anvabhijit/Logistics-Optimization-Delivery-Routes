-- MySQL 8: elapsed time in seconds divided by 3600 to retain fractional hours.
CREATE VIEW shipment_transit AS
SELECT s.*, o.Delivery_Type, r.Source_Country, r.Source_City, r.Destination_City,
   r.Distance_KM, r.Avg_Transit_Time_Hours AS Expected_Hours,
   CASE WHEN s.Delivery_Status='Delivered'
        THEN TIMESTAMPDIFF(SECOND,s.Pickup_Date,s.Delivery_Date)/3600.0 END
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
