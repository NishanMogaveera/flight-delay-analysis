CREATE OR REPLACE VIEW v_daily AS
SELECT d.*,a.airport_name, a.city, a.state, a.airport_type,
       (d.weather_delay_minutes + d.nas_delay_minutes +
        d.carrier_delay_minutes + d.late_aircraft_delay_minutes) AS total_delay_minutes
FROM daily_airport_stats d
LEFT JOIN airports a ON d.airport = a.iata_code;

SELECT * FROM v_daily;


# Headline KPIs

SELECT SUM(departures_scheduled) AS total_departures,SUm(cancelled) AS total_cancelled,
SUM(diverted) AS total_diverted,ROUND(SUM(cancelled)/SUM(departures_scheduled)*100,2) AS cancel_pct,
ROUND(SUM(dep_del15_rate*departures_scheduled)/SUM(departures_scheduled)*100,2) AS dep_delay_pct,
ROUND(SUM(arr_del15_rate*departures_scheduled)/SUM(departures_scheduled)*100,2) AS arr_delay_pct,SUM(total_delay_minutes) AS total_delay_minutes
FROM v_daily;


# Airport Analysis
SELECT airport,airport_name,state,SUM(departures_scheduled) AS total_departures,
ROUND(SUM(dep_del15_rate*departures_scheduled)/SUM(departures_scheduled)*100,2) AS dep_delay_pct,
ROUND(SUM(cancelled)/SUM(departures_scheduled)*100,2) AS cancel_pct
FROM v_daily
GROUP BY airport,airport_name,state
HAVING total_departures > 10000
ORDER BY dep_delay_pct DESC
LIMIT 15;


# Delay minutes per departure by airport type
SELECT airport_type,
       COUNT(DISTINCT airport) AS airports,
       ROUND(SUM(total_delay_minutes) / SUM(departures_scheduled), 2) AS delay_min_per_departure
FROM v_daily
GROUP BY airport_type;


# Monthly Trend
SELECT DATE_FORMAT(flight_date,'%Y-%m') AS ym,SUM(departures_scheduled) AS departures,
ROUND(SUM(arr_del15_rate * departures_scheduled)/SUM(departures_scheduled)*100,2) AS arr_delay_pct
FROM v_daily
GROUP BY ym
ORDER BY ym;

# Day of Week
SELECT DAYNAME(flight_date) AS weekday,
       ROUND(SUM(arr_del15_rate * departures_scheduled) / SUM(departures_scheduled) * 100, 2) AS arr_delay_pct,
       ROUND(SUM(cancelled) / SUM(departures_scheduled) * 100, 2) AS cancel_pct
FROM v_daily
GROUP BY weekday, DAYOFWEEK(flight_date)
ORDER BY DAYOFWEEK(flight_date);

# Month over Month change
WITH m AS (
SELECT DATE_FORMAT(flight_date,'%Y-%m') AS ym,SUM(total_delay_minutes) AS delay_min
FROM v_daily 
GROUP BY ym)
SELECT ym,delay_min,delay_min - LAG(delay_min) OVER (ORDER BY ym) AS change_vs_prev_month
FROM m;


# Share of total delay minutes by cause
SELECT ROUND(SUM(weather_delay_minutes)/SUM(total_delay_minutes)*100,2) AS weather_delay_pct,
ROUND(SUM(nas_delay_minutes)/SUM(total_delay_minutes)*100,2) AS nas_delay_pct,
ROUND(SUM(carrier_delay_minutes)/SUM(total_delay_minutes)*100,2) AS carrier_delay_pct,
ROUND(SUM(late_aircraft_delay_minutes)/SUM(total_delay_minutes)*100,2) AS late_aircraft_delay_pct
FROM v_daily;


# Dominant cause per airport
WITH c AS (
  SELECT airport,
         SUM(weather_delay_minutes) AS weather,
         SUM(nas_delay_minutes) AS nas,
         SUM(carrier_delay_minutes) AS carrier,
         SUM(late_aircraft_delay_minutes) AS late_aircraft
  FROM v_daily 
  GROUP BY airport
)
SELECT airport,
       CASE GREATEST(weather, nas, carrier, late_aircraft)
            WHEN weather THEN 'Weather'
            WHEN nas THEN 'NAS'
            WHEN carrier THEN 'Carrier'
            ELSE 'Late aircraft' END AS top_cause
FROM c
ORDER BY airport;

# Cause mix by season
SELECT QUARTER(flight_date) AS qtr,
SUM(weather_delay_minutes) AS weather,SUM(nas_delay_minutes) AS NAS,
SUM(carrier_delay_minutes) AS carrier,SUM(late_aircraft_delay_minutes) AS late_aircraft
FROM v_daily
GROUP BY qtr
ORDER BY qtr;


# Airline Dashboard
SELECT airline,flights,on_time_arrival_rate,cancel_rate,
RANK() OVER (ORDER BY on_time_arrival_rate DESC) AS on_time_rank,
RANK() OVER (ORDER BY cancel_rate) AS reliability_rank
FROM airlines
WHERE flights>1000
ORDER BY on_time_rank;


# Worst 10 airport-days
SELECT flight_date,airport,total_delay_minutes,cancelled
FROM v_daily
ORDER BY total_delay_minutes DESC
LIMIT 10;