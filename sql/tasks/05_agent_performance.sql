-- result: agent_route_ranking
WITH performance AS (
  SELECT Agent_ID,Route_ID,COUNT(*) AS Delivered_Shipments,AVG(On_Time) AS Rate
  FROM shipment_metrics WHERE On_Time IS NOT NULL GROUP BY Agent_ID,Route_ID
)
SELECT Agent_ID,Route_ID,Delivered_Shipments,ROUND(100.0*Rate,2) AS On_Time_Pct,
       RANK() OVER (PARTITION BY Route_ID ORDER BY Rate DESC) AS Performance_Rank
FROM performance ORDER BY Route_ID,Performance_Rank,Agent_ID;

-- result: agent_performance
SELECT Agent_ID,COUNT(*) AS Delivered_Shipments,ROUND(100.0*AVG(On_Time),2) AS On_Time_Pct
FROM shipment_metrics WHERE On_Time IS NOT NULL
GROUP BY Agent_ID ORDER BY On_Time_Pct,Agent_ID;

-- result: agents_below_85
SELECT Agent_ID,COUNT(*) AS Delivered_Shipments,ROUND(100.0*AVG(On_Time),2) AS On_Time_Pct
FROM shipment_metrics WHERE On_Time IS NOT NULL GROUP BY Agent_ID
HAVING AVG(On_Time)<0.85 ORDER BY On_Time_Pct,Agent_ID;

-- result: top_bottom_agent_comparison
-- Deterministic tie-break makes the top and bottom groups reproducible.
-- If fewer than 10 eligible agents exist, cap the groups at half the population.
WITH perf AS (
  SELECT Agent_ID,COUNT(*) AS Delivered_Shipments,AVG(On_Time) AS Rate
  FROM shipment_metrics WHERE On_Time IS NOT NULL GROUP BY Agent_ID
), ranked AS (
  SELECT p.*, ROW_NUMBER() OVER (ORDER BY Rate DESC,Agent_ID) AS Best_Rank,
         ROW_NUMBER() OVER (ORDER BY Rate ASC,Agent_ID DESC) AS Worst_Rank,COUNT(*) OVER () AS Agent_Count
  FROM perf p
), cohorts AS (
  SELECT *,CASE WHEN Best_Rank<=5 AND Best_Rank<=Agent_Count/2.0 THEN 'Top group'
                WHEN Worst_Rank<=5 AND Worst_Rank<=Agent_Count/2.0 THEN 'Bottom group' END AS Cohort
  FROM ranked
)
SELECT c.Cohort,COUNT(*) AS Agents,ROUND(AVG(a.Avg_Rating),2) AS Mean_Rating,
       ROUND(AVG(a.Experience_Years),2) AS Mean_Experience_Years,
       ROUND(100.0*AVG(c.Rate),2) AS Mean_Agent_On_Time_Pct,
       SUM(c.Delivered_Shipments) AS Delivered_Shipments
FROM cohorts c JOIN delivery_agents a ON a.Agent_ID=c.Agent_ID
WHERE c.Cohort IS NOT NULL GROUP BY c.Cohort ORDER BY c.Cohort DESC;
