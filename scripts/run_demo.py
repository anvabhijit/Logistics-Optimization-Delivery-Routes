"""Run the portfolio SQL workflow with Python's built-in SQLite; export named results."""
import argparse
import csv
import re
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TASKS = sorted((ROOT/"sql/tasks").glob("*.sql"))

def setup(conn):
    for f in ("sqlite/00_schema.sql","01_demo_data.sql","02_cleaning.sql","sqlite/03_metrics.sql"):
        conn.executescript((ROOT/"sql"/f).read_text(encoding="utf-8"))

def queries():
    for path in TASKS:
        parts = re.split(r"(?m)^-- result: ([a-z0-9_]+)\s*$", path.read_text(encoding="utf-8"))
        for i in range(1,len(parts),2):
            yield parts[i],parts[i+1].strip()

def run(conn, output):
    output.mkdir(parents=True,exist_ok=True)
    results={}
    for name,query in queries():
        cursor=conn.execute(query)
        columns=[d[0] for d in cursor.description]
        rows=cursor.fetchall()
        with (output/f"{name}.csv").open("w",newline="",encoding="utf-8") as f:
            writer=csv.writer(f)
            writer.writerow(columns); writer.writerows(rows)
        results[name]=len(rows)
    return results

if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--output",type=Path,default=ROOT/"data"/"results")
    args=p.parse_args()
    with sqlite3.connect(":memory:") as conn:
        setup(conn)
        for name,count in run(conn,args.output).items(): print(f"{name}: {count} rows")
    print("SQL workflow complete. Synthetic data only.")
