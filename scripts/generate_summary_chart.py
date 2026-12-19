"""Generate the README preview using the published synthetic SQL exports."""
from pathlib import Path
import csv
import matplotlib.pyplot as plt

ROOT=Path(__file__).resolve().parents[1]
def read(name):
    with (ROOT/"data"/"demo_exports"/f"{name}.csv").open(encoding="utf-8",newline="") as f:
        return list(csv.DictReader(f))
kpi=read("overall_delivery_kpi")[0]
routes=sorted(read("route_performance"),key=lambda r:float(r["Delay_Pct"]),reverse=True)
warehouses=sorted(read("warehouse_period_utilization"),key=lambda r:float(r["Utilization_Pct"]),reverse=True)
agents=read("agent_performance")
plt.rcParams.update({"font.family":"DejaVu Sans","font.size":11,"axes.labelcolor":"#34485c","xtick.color":"#34485c","ytick.color":"#34485c","axes.titlecolor":"#172d42"})
fig=plt.figure(figsize=(14,9),facecolor="#f2f5f8")
fig.text(.055,.938,"Logistics performance overview",fontsize=27,fontweight="bold",color="#172d42")
fig.text(.055,.905,"SYNTHETIC DATA  ·  November 2025 pickup cohort  ·  Not actual carrier performance",fontsize=12,color="#526c80")
metrics=[(kpi["Total_Shipments"],"Clean shipments"),(kpi["Delivered_Shipments"],"Delivered shipments"),(f"{float(kpi['On_Time_Pct']):.2f}%","On-time deliveries"),(f"{float(kpi['Avg_Delay_Hours']):.2f} h","Mean delivery delay")]
for col,(val,label) in enumerate(metrics):
    x=.055+.235*col
    fig.text(x,.827,str(val),fontsize=27,fontweight="bold",color="#146c78")
    fig.text(x,.795,label,fontsize=11,color="#526c80")
gs=fig.add_gridspec(2,2,left=.19,right=.95,bottom=.13,top=.735,hspace=.55,wspace=.55)
def style(ax,title,xlabel):
    ax.set_facecolor("white")
    for s in ("top","right","left"): ax.spines[s].set_visible(False)
    ax.spines["bottom"].set_color("#b8c5cf")
    ax.tick_params(axis="y",length=0)
    ax.set_title(title,loc="left",fontweight="bold",fontsize=13,pad=13)
    ax.set_xlabel(xlabel)
    ax.grid(axis="x",color="#e0e7ee",lw=.8)
    ax.set_axisbelow(True)
a=fig.add_subplot(gs[:,0])
style(a,"Delayed deliveries by route","Share of completed deliveries (%)")
labels=[f"{r['Route_ID']}  {r['Source_City']} → {r['Destination_City']}" for r in routes]
v=[float(r["Delay_Pct"]) for r in routes]
a.barh(labels,v,color=["#bf7545" if x>20 else "#438a96" for x in v],height=.63)
a.invert_yaxis(); a.axvline(20,color="#65798a",linestyle="--",lw=1.3); a.set_xlim(0,58)
for i,x in enumerate(v):
    label_x=21.2 if 16<=x<20 else x+1.4
    a.text(label_x,i,f"{x:.1f}%",va="center",fontsize=10)
a.text(21,7.42,"20% investigation threshold",color="#526c80",fontsize=9)
b=fig.add_subplot(gs[0,1])
style(b,"Warehouse utilization","30-day dispatch count / capacity (%)")
wv=[float(r["Utilization_Pct"]) for r in warehouses]
b.barh([r["Warehouse_ID"] for r in warehouses],wv,color="#346a95",height=.58)
b.invert_yaxis();b.set_xlim(0,118);b.axvline(100,color="#65798a",linestyle="--",lw=1.3)
for i,x in enumerate(wv):
    if x>=90: b.text(x-1.6,i,f"{x:.1f}%",va="center",ha="right",color="white",fontsize=10)
    else: b.text(x+1.2,i,f"{x:.1f}%",va="center",fontsize=10)
c=fig.add_subplot(gs[1,1])
style(c,"Shipment completion","Number of shipments")
counts=[int(kpi["On_Time_Shipments"]),int(kpi["Delayed_Shipments"]),int(kpi["Total_Shipments"])-int(kpi["Delivered_Shipments"])]
c.barh(["On time","Delivered late","Not delivered"],counts,color=["#438a96","#bf7545","#91a3b2"],height=.58)
c.invert_yaxis();c.set_xlim(0,560)
for i,x in enumerate(counts):c.text(x+9,i,str(x),va="center",fontsize=10)
fig.text(.055,.035,"On-time and average delay exclude in-transit and returned shipments. Route delay is relative to expected transit, not raw elapsed time.",fontsize=10,color="#526c80")
fig.savefig(ROOT/"assets"/"demo_logistics_dashboard.png",dpi=150,facecolor=fig.get_facecolor())
plt.close(fig)
