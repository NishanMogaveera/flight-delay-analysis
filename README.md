# U.S. Airport Performance & Flight Delay Analysis ✈️

An end-to-end data analysis project that uses **MySQL** and **Power BI** to find where, when and why U.S. flights run late.
<img width="1165" height="447" alt="dashboard" src="https://github.com/user-attachments/assets/387cd09f-95b5-4353-a8e3-a7d748b45c25" />

## Problem Statement

Flight delays cost airlines, airports and passengers time and money. This project answers four questions:

1. Which airports have the worst delay performance?
2. When do delays happen (month and weekday)?
3. What causes delay minutes: weather, air traffic system (NAS), airline (carrier) or late-arriving aircraft?
4. What should airlines and airports do about it?

## Key Findings

| Metric | Value |
|---|---|
| Total departures | ~12M |
| Arrival delay rate (15+ min) | 23.14% |
| Cancellation rate | 1.76% |
| Total delay time | ~3.20M hours |
| Average departure delay | 14.8 min |

- **Most delay is operational, not weather.** Late-aircraft delays (39.6%) and carrier delays (32.7%) together make up about **72%** of all delay minutes. Weather causes only **6.4%**, and NAS (air traffic system) delays cause about 21%.
- **The worst airports per departure** are ASE, SBN, FWA, BTV, JAC, SFB, CID, TYS, SHV and HPN, measured as delay minutes per departure for airports with at least [10,000] departures.

## Dataset

Three tables, loaded into MySQL from CSV files:

| Table | Description |
|---|---|
| `airlines` | Airline code, name, flights, on-time arrival rate, cancel rate, first and last flight dates |
| `airports` | IATA/ICAO codes, name, city, state, coordinates, elevation, airport type, departures and arrivals |
| `daily_airport_stats` | One row per airport per day: scheduled departures, cancellations, diversions, delay rates, and delay minutes by cause |

- **Source:** https://www.kaggle.com/datasets/samuelpombourcq/us-flight-delays-and-cancellations-2025-2026

### Limitations
- The data is **aggregated by airport and day**, so flight-level, route-level and delay-propagation analysis isn't possible.
- There is no **security delay** column, so total delay minutes are slightly understated.

## Tools

- **MySQL**: data checks, cleaning, views and analysis (joins, CTEs, window functions)
- **Power BI**: DAX measures and interactive dashboard

## Methodology

1. **Data checks:** date range, duplicates, NULLs, unmatched airport codes and the scale of the rate columns.
2. **Clean view (`v_daily`):** converts the date column, joins airport details and adds `total_delay_minutes`.
3. **Volume-weighted rates:** delay and cancellation rates are weighted by `departures_scheduled`. A simple average of daily rates would give a quiet day at a small airport the same weight as a busy day at a major hub.
4. **Fair airport ranking:** airports are ranked by delay minutes **per departure**, with a minimum volume filter of [10,000] departures to avoid small-sample noise.
5. **Cause analysis:** delay minutes are split into weather, NAS, carrier and late aircraft, by overall share, airport, month and season.
6. **Dashboard:** DAX measures feed the KPI cards, with slicers for date, airport type and state.

## Dashboard

**KPI cards:** Total Departures, Total Delay Hours, Arrival Delay Rate, Cancellation Rate, Average Departure Delay

**Visuals:**
1. Monthly delay trend (Line Chart)
2. Delay causes by month (100% stacked column)
3. Delay cause breakdown (Donut)
4. Airport delay hotspots (Bubble map)
5. Weekday vs. month delay rate (Heatmap)
6. Top 10 worst airports (Bar chart)

**Slicers:** Flight date, airport type, state

## Recommendations

- **Target the biggest causes first.** With late-aircraft and carrier delays making up about 72% of delay minutes, airlines should focus on turnaround times, schedule buffers and early-day disruption, since delays cascade through the day.
- **Don't over-invest in weather fixes.** Weather explains a small share of delay minutes overall.
- **Review the worst-performing airports individually**, since their delay causes may differ from the national mix.

## Author

**Nishan Mogaveera**
[www.linkedin.com/in/nishan-mogaveera-b6082b362] · [mogaveeranishan@gmail.com] · 
