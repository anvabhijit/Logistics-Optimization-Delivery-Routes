-- result: duplicate_orders
SELECT Order_ID, COUNT(*) AS Record_Count FROM raw_orders
GROUP BY Order_ID HAVING COUNT(*)>1 ORDER BY Order_ID;

-- result: duplicate_shipments
SELECT Shipment_ID, COUNT(*) AS Record_Count FROM raw_shipments
GROUP BY Shipment_ID HAVING COUNT(*)>1 ORDER BY Shipment_ID;

-- result: rejected_orders
SELECT Order_ID, QC_Status FROM order_audit WHERE QC_Status<>'Valid' ORDER BY Order_ID;

-- result: rejected_shipments
SELECT Shipment_ID, QC_Status FROM shipment_audit WHERE QC_Status<>'Valid' ORDER BY Shipment_ID;

-- result: cleaning_summary
SELECT 'Order rows' AS Metric, COUNT(*) AS Record_Count FROM raw_orders
UNION ALL SELECT 'Clean orders', COUNT(*) FROM clean_orders
UNION ALL SELECT 'Shipment rows', COUNT(*) FROM raw_shipments
UNION ALL SELECT 'Clean shipments', COUNT(*) FROM clean_shipments
UNION ALL SELECT 'Route-mean imputed recorded delays', COALESCE(SUM(Is_Imputed),0) FROM recorded_delay_audit;

-- result: imputation_audit
SELECT Shipment_ID, Route_ID, Recorded_Delay_Hours, ROUND(Filled_Recorded_Delay_Hours,2) AS Filled_Recorded_Delay_Hours
FROM recorded_delay_audit WHERE Is_Imputed=1 ORDER BY Shipment_ID;

-- result: date_preview
SELECT m.Shipment_ID, o.Order_Date, m.Pickup_Date, m.Delivery_Date, m.Pickup_Day
FROM shipment_metrics m JOIN clean_orders o ON o.Order_ID=m.Order_ID
ORDER BY m.Shipment_ID LIMIT 10;
