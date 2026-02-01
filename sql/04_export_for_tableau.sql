-- Export queries for Tableau
-- Run each query and export to CSV in data/processed/

-- Export 1: Hospital-level performance (main dataset)
\copy (SELECT * FROM hospital_performance) TO 'data/processed/hospital_performance.csv' WITH (FORMAT csv, HEADER true);

-- Export 2: State aggregation
\copy (SELECT state, COUNT(DISTINCT facility_id) AS hospital_count, ROUND(AVG(ed_time_general_mins), 1) AS avg_ed_time, ROUND(AVG(left_without_seen_pct), 2) AS avg_lwbs_rate, ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ed_time_general_mins)::numeric, 1) AS median_ed_time FROM hospital_performance WHERE ed_time_general_mins IS NOT NULL GROUP BY state ORDER BY avg_ed_time DESC) TO 'data/processed/state_aggregation.csv' WITH (FORMAT csv, HEADER true);

-- Export 3: ED Time vs LWBS correlation
\copy (SELECT CASE WHEN ed_time_general_mins < 120 THEN '1. < 2 hours' WHEN ed_time_general_mins BETWEEN 120 AND 180 THEN '2. 2-3 hours' WHEN ed_time_general_mins BETWEEN 180 AND 240 THEN '3. 3-4 hours' ELSE '4. > 4 hours' END AS ed_time_bucket, COUNT(*) AS hospital_count, ROUND(AVG(left_without_seen_pct), 2) AS avg_lwbs_rate FROM hospital_performance WHERE ed_time_general_mins IS NOT NULL AND left_without_seen_pct IS NOT NULL GROUP BY 1 ORDER BY 1) TO 'data/processed/ed_time_lwbs_correlation.csv' WITH (FORMAT csv, HEADER true);

-- Export 4: Performance by ownership
\copy (SELECT hospital_ownership, COUNT(*) AS hospital_count, ROUND(AVG(ed_time_general_mins), 1) AS avg_ed_time, ROUND(AVG(left_without_seen_pct), 2) AS avg_lwbs_rate FROM hospital_performance WHERE ed_time_general_mins IS NOT NULL GROUP BY hospital_ownership ORDER BY avg_ed_time DESC) TO 'data/processed/ownership_performance.csv' WITH (FORMAT csv, HEADER true);

-- Export 5: Psych vs General by state
\copy (SELECT state, ROUND(AVG(ed_time_general_mins), 1) AS avg_general_time, ROUND(AVG(ed_time_psych_mins), 1) AS avg_psych_time, ROUND(AVG(ed_time_psych_mins) - AVG(ed_time_general_mins), 1) AS psych_delta, COUNT(*) AS hospital_count FROM hospital_performance WHERE ed_time_general_mins IS NOT NULL AND ed_time_psych_mins IS NOT NULL GROUP BY state HAVING COUNT(*) >= 10 ORDER BY psych_delta DESC) TO 'data/processed/psych_vs_general.csv' WITH (FORMAT csv, HEADER true);

-- Export 6: Outliers (z-score > 2)
\copy (WITH stats AS (SELECT AVG(ed_time_general_mins) AS mean_ed_time, STDDEV(ed_time_general_mins) AS stddev_ed_time FROM hospital_performance WHERE ed_time_general_mins IS NOT NULL) SELECT h.facility_name, h.city, h.state, h.ed_time_general_mins, ROUND((h.ed_time_general_mins - s.mean_ed_time) / s.stddev_ed_time, 2) AS z_score FROM hospital_performance h CROSS JOIN stats s WHERE h.ed_time_general_mins IS NOT NULL AND ABS((h.ed_time_general_mins - s.mean_ed_time) / s.stddev_ed_time) > 2 ORDER BY z_score DESC) TO 'data/processed/outliers.csv' WITH (FORMAT csv, HEADER true);
