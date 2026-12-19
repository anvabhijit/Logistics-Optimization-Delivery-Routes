# Logistics analysis report — synthetic demonstration

## Data quality

The simulated 30-day pickup cohort includes 722 raw order records and 723 raw shipment records. Deduplication removes one repeat from each raw fact table. One order with an unknown route, one shipment without a valid order and one shipment with delivery before pickup are excluded from the clean views. The raw rows remain available for auditing. 54 missing recorded delivery delays are filled from their route-level observed means in a separate audit view; the main KPI uses actual delivered timestamps instead.

## Delivery and route performance

Of 720 valid shipments, 656 are delivered, 45 remain in transit and 19 are returned. Of the 656 completed deliveries, 493 meet expected transit and 163 exceed it: 75.15% on time, 24.85% late, and 3.04 hours mean delay including zero-delay shipments.

| Route | Completed | Delayed (%) | Mean delay (hours) |
|---|---:|---:|---:|
| R004 Mumbai–Dubai | 101 | 47.52% | 5.23 |
| R006 Dubai–London | 57 | 40.35% | 5.75 |
| R003 Mumbai–Delhi | 71 | 30.99% | 3.97 |
| R008 Singapore–Sydney | 129 | 24.03% | 2.78 |

These four routes exceed the illustrative 20% investigation threshold. R004 has the highest delay rate; R006 has the highest average delay. They illustrate different performance measures, and neither establishes the cause. Investigate service-level mix, handling stages and simulated reasons before considering schedule or hub changes. Distance-to-time ratio describes elapsed travel plus handling; it is not a speed or routing optimization objective on its own.

## Warehouse performance

| Warehouse | 30-day dispatches | 30-day capacity | Utilization | On-time completed deliveries |
|---|---:|---:|---:|---:|
| W002 | 199 | 210 | 94.76% | 59.30% |
| W004 | 213 | 270 | 78.89% | 78.22% |
| W001 | 157 | 240 | 65.42% | 87.92% |
| W003 | 151 | 240 | 62.92% | 76.69% |

W002 is a demonstration candidate for workload review because its dispatch utilization is comparatively high and on-time rate is low. This is not evidence that utilization causes lateness; review individual daily peaks, shipment mix and staffing before any operational decision.

## Delivery agents and tracking

Ten of twelve simulated agents have an on-time rate below the illustrative 85% threshold. The five highest ranked agents average 84.84% on time versus 65.50% for the five lowest. Their mean ratings are 3.77 versus 3.96 and mean experience 7.2 versus 6.4 years. The results do not establish a causal role for ratings or staff experience. Inspect sample sizes and route mix before considering training or workload changes. No route has a majority of unfinished or returned shipments. One simulated delivery (S0001) exceeds expected transit by 132 hours, providing a test case for the severe-delay query.

## Recommendations for a real implementation

- Obtain authorized shipment event histories, reliable schedules by service type, hub capacity and transport-mode information.
- Investigate outliers and delay reasons jointly, checking incomplete observations and exposure differences.
- Compare feasible alternative hub/route plans with cost, service constraints and actual network geometry.
- Track changes using validated KPIs before claiming improvement.

These are potential analytical next steps, not demonstrated operational savings. The dataset and all results are synthetic. The original presentation's historical conclusions and predicted percentage improvements were not reproduced because its source data is unavailable.
