-- queries/analysis.sql
.headers on
.mode column

-- 1) Missions per year
SELECT 
    strftime('%Y', launch_date) AS year,
    COUNT(*) AS mission_count
FROM missions
WHERE launch_date IS NOT NULL
GROUP BY year
ORDER BY year;

-- 2) Most active space agencies
SELECT 
    agency,
    COUNT(*) AS total_missions
FROM missions
WHERE agency IS NOT NULL
GROUP BY agency
ORDER BY total_missions DESC
LIMIT 10;

-- 3) Average rocket cost by destination
SELECT 
    destination,
    ROUND(AVG(rocket_cost_musd), 2) AS avg_cost_musd,
    COUNT(*) AS missions_count
FROM missions
WHERE rocket_cost_musd IS NOT NULL
GROUP BY destination
ORDER BY avg_cost_musd DESC;

-- 4) Mission success rate by country
SELECT 
    country,
    SUM(CASE WHEN LOWER(mission_status) LIKE '%success%' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS success_rate,
    COUNT(*) AS total_missions
FROM missions
WHERE country IS NOT NULL
GROUP BY country
ORDER BY success_rate DESC
LIMIT 20;

-- 5) Longest gap between launches per agency
WITH ordered AS (
    SELECT 
        agency,
        launch_date,
        LAG(launch_date) OVER (PARTITION BY agency ORDER BY launch_date) AS prev_launch
    FROM missions
    WHERE launch_date IS NOT NULL
)
SELECT 
    agency,
    MAX(julianday(launch_date) - julianday(prev_launch)) AS max_gap_days
FROM ordered
WHERE prev_launch IS NOT NULL
GROUP BY agency
ORDER BY max_gap_days DESC
LIMIT 20;
