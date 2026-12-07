-- VIEW 1: Overall Corridor Profitability & Dead-Mile Audit
CREATE OR REPLACE VIEW `nairobi-uber-fleet-audit.nairobi_fleet_dw.vw_fleet_route_profitability` AS
WITH clean_facts AS (
    SELECT
        TRIM(CAST(corridor_id AS STRING)) AS corridor_id,
        TRIM(CAST(origin_zone AS STRING)) AS origin_zone,
        TRIM(CAST(dropoff_zone AS STRING)) AS dropoff_zone,
        SAFE_CAST(REPLACE(CAST(paid_distance_km AS STRING), ',', '') AS FLOAT64) AS paid_distance_km,
        SAFE_CAST(REPLACE(CAST(dead_mile_km AS STRING), ',', '') AS FLOAT64) AS dead_mile_km,
        SAFE_CAST(REPLACE(CAST(gross_uber_fare_kes AS STRING), ',', '') AS FLOAT64) AS gross_uber_fare_kes,
        SAFE_CAST(REPLACE(CAST(outbound_fuel_kes AS STRING), ',', '') AS FLOAT64) AS outbound_fuel_kes,
        SAFE_CAST(REPLACE(CAST(dead_mile_fuel_kes AS STRING), ',', '') AS FLOAT64) AS dead_mile_fuel_kes,
        SAFE_CAST(REPLACE(CAST(net_trip_profit_kes AS STRING), ',', '') AS FLOAT64) AS net_trip_profit_kes,
        SAFE_CAST(REPLACE(CAST(net_kes_per_hour AS STRING), ',', '') AS FLOAT64) AS net_kes_per_hour
    FROM `nairobi-uber-fleet-audit.nairobi_fleet_dw.fact_shift_simulations`
),
corridor_metrics AS (
    SELECT 
        f.corridor_id,
        f.origin_zone,
        f.dropoff_zone,
        z.zone_archetype AS dropoff_archetype,
        SAFE_CAST(z.hotspot_density_score AS INT64) AS hotspot_density_score,
        SAFE_CAST(z.latitude AS FLOAT64) AS dest_lat,
        SAFE_CAST(z.longitude AS FLOAT64) AS dest_lon,
        ROUND(AVG(f.paid_distance_km), 2) AS avg_paid_km,
        ROUND(AVG(f.dead_mile_km), 2) AS avg_dead_mile_km,
        ROUND(AVG(f.gross_uber_fare_kes), 2) AS avg_gross_fare_kes,
        ROUND(AVG(f.outbound_fuel_kes + f.dead_mile_fuel_kes), 2) AS avg_total_fuel_kes,
        ROUND(AVG(f.net_trip_profit_kes), 2) AS avg_net_profit_kes,
        ROUND(AVG(f.net_kes_per_hour), 2) AS avg_net_kes_per_hour,
        ROUND(SAFE_DIVIDE(
            AVG(f.dead_mile_fuel_kes), 
            AVG(f.outbound_fuel_kes + f.dead_mile_fuel_kes)
        ) * 100, 1) AS dead_mile_fuel_pct
    FROM clean_facts f
    INNER JOIN `nairobi-uber-fleet-audit.nairobi_fleet_dw.dim_zones` z 
        ON f.dropoff_zone = TRIM(CAST(z.zone_name AS STRING))
    GROUP BY 
        f.corridor_id, f.origin_zone, f.dropoff_zone, 
        z.zone_archetype, z.hotspot_density_score, z.latitude, z.longitude
)
SELECT 
    *,
    RANK() OVER (ORDER BY avg_net_kes_per_hour DESC) AS profitability_rank,
    CASE 
        WHEN avg_net_kes_per_hour >= 550 THEN 'High-Yield Core'
        WHEN avg_dead_mile_km >= 7.0 OR avg_net_kes_per_hour < 400 THEN 'Dead-Mile Trap'
        ELSE 'Volume Filler'
    END AS shift_strategy_tier
FROM corridor_metrics;

-- VIEW 2: Shift-by-Shift Heatmap Matrix
CREATE OR REPLACE VIEW `nairobi-uber-fleet-audit.nairobi_fleet_dw.vw_shift_zone_matrix` AS
SELECT 
    TRIM(CAST(shift_window AS STRING)) AS shift_window,
    TRIM(CAST(origin_zone AS STRING)) AS origin_zone,
    TRIM(CAST(dropoff_zone AS STRING)) AS dropoff_zone,
    TRIM(CAST(corridor_id AS STRING)) AS corridor_id,
    ROUND(SAFE_DIVIDE(
        SAFE_CAST(REPLACE(CAST(traffic_duration_mins AS STRING), ',', '') AS FLOAT64), 
        SAFE_CAST(REPLACE(CAST(free_flow_mins AS STRING), ',', '') AS FLOAT64)
    ), 2) AS congestion_multiplier,
    SAFE_CAST(REPLACE(CAST(gross_uber_fare_kes AS STRING), ',', '') AS FLOAT64) AS gross_uber_fare_kes,
    SAFE_CAST(REPLACE(CAST(net_trip_profit_kes AS STRING), ',', '') AS FLOAT64) AS net_trip_profit_kes,
    SAFE_CAST(REPLACE(CAST(net_kes_per_hour AS STRING), ',', '') AS FLOAT64) AS net_kes_per_hour
FROM `nairobi-uber-fleet-audit.nairobi_fleet_dw.fact_shift_simulations`;
