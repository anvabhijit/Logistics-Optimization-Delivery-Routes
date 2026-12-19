import sys
import sqlite3
import tempfile
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"scripts"))
from run_demo import setup,queries,run

class LogisticsTests(unittest.TestCase):
    def setUp(self):
        self.conn=sqlite3.connect(":memory:")
        setup(self.conn)
    def tearDown(self):
        self.conn.close()
    def rows(self,sql):
        return self.conn.execute(sql).fetchall()
    def test_cleaning(self):
        self.assertEqual(self.rows("SELECT COUNT(*) FROM raw_orders"),[(722,)])
        self.assertEqual(self.rows("SELECT COUNT(*) FROM clean_orders"),[(720,)])
        self.assertEqual(self.rows("SELECT COUNT(*) FROM raw_shipments"),[(723,)])
        self.assertEqual(self.rows("SELECT COUNT(*) FROM clean_shipments"),[(720,)])
        self.assertEqual(set(self.rows("SELECT QC_Status FROM shipment_audit WHERE QC_Status<>'Valid'")),
                         {("Unknown or invalid order",),("Delivery before pickup",)})
        self.assertEqual(self.rows("SELECT COUNT(*) FROM (SELECT Shipment_ID FROM clean_shipments GROUP BY Shipment_ID HAVING COUNT(*)>1)"),[(0,)])
    def test_delay_and_on_time(self):
        self.assertEqual(self.rows("SELECT COUNT(*),COUNT(On_Time),SUM(On_Time),SUM(1-On_Time) FROM shipment_metrics"),[(720,656,493,163)])
        self.assertEqual(self.rows("SELECT COUNT(*) FROM shipment_metrics WHERE Delivery_Status<>'Delivered' AND (Transit_Hours IS NOT NULL OR Calculated_Delay_Hours IS NOT NULL OR On_Time IS NOT NULL)"),[(0,)])
        self.assertEqual(self.rows("SELECT COUNT(*) FROM shipment_metrics WHERE Calculated_Delay_Hours<0 OR (On_Time=1 AND Transit_Hours>Expected_Hours) OR (On_Time=0 AND Transit_Hours<=Expected_Hours)"),[(0,)])
        self.assertGreater(self.rows("SELECT COUNT(*) FROM shipment_metrics WHERE Calculated_Delay_Hours=0.5")[0][0],0)
        self.assertEqual(self.rows("SELECT Calculated_Delay_Hours FROM shipment_metrics WHERE Shipment_ID='S0001'"),[(132.0,)])
    def test_imputation(self):
        self.assertEqual(self.rows("SELECT SUM(Is_Imputed) FROM recorded_delay_audit"),[(54,)])
        self.assertEqual(self.rows("SELECT COUNT(*) FROM recorded_delay_audit WHERE Is_Imputed=1 AND Filled_Recorded_Delay_Hours IS NULL"),[(0,)])
        self.assertEqual(self.rows("SELECT COUNT(*) FROM recorded_delay_audit WHERE Delivery_Status<>'Delivered' AND Filled_Recorded_Delay_Hours IS NOT NULL"),[(0,)])
    def test_status_and_capacity(self):
        self.assertEqual(dict(self.rows("SELECT Delivery_Status,COUNT(*) FROM shipment_metrics GROUP BY Delivery_Status")),
                         {"Delivered":656,"In Transit":45,"Returned":19})
        daily=self.rows(dict(queries())["warehouse_daily_utilization"])
        period=self.rows(dict(queries())["warehouse_period_utilization"])
        self.assertEqual(len(daily),120)
        self.assertEqual(sum(r[3] for r in daily),720)
        self.assertEqual(sum(r[2] for r in period),720)
        self.assertEqual(sum(r[3] for r in period),960)
        for _,_,handled,capacity,pct in period:
            self.assertAlmostEqual(pct,100*handled/capacity,places=2)
    def test_all_queries_and_exports(self):
        with tempfile.TemporaryDirectory() as td:
            counts=run(self.conn,Path(td))
            self.assertEqual(len(counts),34)
            self.assertEqual(counts["powerbi_shipments"],720)
            self.assertEqual(counts["majority_unfinished_routes"],0)
            for published in (ROOT/"data/demo_exports").glob("*.csv"):
                self.assertEqual(published.read_bytes(),(Path(td)/published.name).read_bytes(),published.name)

if __name__=="__main__":
    unittest.main()
