-- Analysis queries for Timeliness of Care project

-- Query 0: Data Availability Check
SELECT
  COUNT(*) AS total_hospitals,
  COUNT(CASE WHEN ed_time_general_mins IS NOT NULL THEN 1 END) AS has_general_ed,
  COUNT(CASE WHEN ed_time_psych_mins IS NOT NULL THEN 1 END) AS has_psych_ed,
  ROUND(100.0 * COUNT(CASE WHEN ed_time_psych_mins IS NOT NULL THEN 1 END) /
        NULLIF(COUNT(CASE WHEN ed_time_general_mins IS NOT NULL THEN 1 END), 0), 1) AS psych_pct_of_general
FROM hospital_performance;

-- Query 1: Hospital Performance Summary (creates base view)
CREATE OR REPLACE VIEW hospital_performance AS
SELECT
  h.facility_id,
  h.facility_name,
  h.city,
  h.state,
  h.hospital_type,
  h.hospital_ownership,
  MAX(CASE WHEN t.measure_id = 'OP_18a' AND t.score ~ '^[0-9.]+$' THEN t.score::numeric END) AS ed_time_all_mins,
  MAX(CASE WHEN t.measure_id = 'OP_18b' AND t.score ~ '^[0-9.]+$' THEN t.score::numeric END) AS ed_time_general_mins,
  MAX(CASE WHEN t.measure_id = 'OP_18c' AND t.score ~ '^[0-9.]+$' THEN t.score::numeric END) AS ed_time_psych_mins,
  MAX(CASE WHEN t.measure_id = 'OP_18d' AND t.score ~ '^[0-9.]+$' THEN t.score::numeric END) AS ed_time_transfer_mins,
  MAX(CASE WHEN t.measure_id = 'OP_22' AND t.score ~ '^[0-9.]+$' THEN t.score::numeric END) AS left_without_seen_pct,
  MAX(CASE WHEN t.measure_id = 'EDV' THEN t.score END) AS ed_volume
FROM hospitals h
JOIN timeliness_measures t ON h.facility_id = t.facility_id
WHERE t.measure_id IN ('OP_18a', 'OP_18b', 'OP_18c', 'OP_18d', 'OP_22', 'EDV')
GROUP BY h.facility_id, h.facility_name, h.city, h.state, h.hospital_type, h.hospital_ownership;

-- Query 2: State-Level Aggregation
SELECT
  state,
  COUNT(DISTINCT facility_id) AS hospital_count,
  ROUND(AVG(ed_time_general_mins), 1) AS avg_ed_time,
  ROUND(AVG(left_without_seen_pct), 2) AS avg_lwbs_rate,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ed_time_general_mins)::numeric, 1) AS median_ed_time
FROM hospital_performance
WHERE ed_time_general_mins IS NOT NULL
GROUP BY state
ORDER BY avg_ed_time DESC;

-- Query 3: Outlier Identification (hospitals > 2 std dev from mean)
WITH stats AS (
  SELECT
    AVG(ed_time_general_mins) AS mean_ed_time,
    STDDEV(ed_time_general_mins) AS stddev_ed_time
  FROM hospital_performance
  WHERE ed_time_general_mins IS NOT NULL
)
SELECT
  h.facility_name,
  h.city,
  h.state,
  h.ed_time_general_mins,
  ROUND((h.ed_time_general_mins - s.mean_ed_time) / s.stddev_ed_time, 2) AS z_score
FROM hospital_performance h
CROSS JOIN stats s
WHERE h.ed_time_general_mins IS NOT NULL
  AND ABS((h.ed_time_general_mins - s.mean_ed_time) / s.stddev_ed_time) > 2
ORDER BY z_score DESC;

-- Query 4: Correlation Analysis (ED Time vs LWBS)
SELECT
  CASE
    WHEN ed_time_general_mins < 120 THEN '1. < 2 hours'
    WHEN ed_time_general_mins BETWEEN 120 AND 180 THEN '2. 2-3 hours'
    WHEN ed_time_general_mins BETWEEN 180 AND 240 THEN '3. 3-4 hours'
    ELSE '4. > 4 hours'
  END AS ed_time_bucket,
  COUNT(*) AS hospital_count,
  ROUND(AVG(left_without_seen_pct), 2) AS avg_lwbs_rate
FROM hospital_performance
WHERE ed_time_general_mins IS NOT NULL AND left_without_seen_pct IS NOT NULL
GROUP BY 1
ORDER BY 1;

-- Query 5: Performance by Hospital Ownership
SELECT
  hospital_ownership,
  COUNT(*) AS hospital_count,
  ROUND(AVG(ed_time_general_mins), 1) AS avg_ed_time,
  ROUND(AVG(left_without_seen_pct), 2) AS avg_lwbs_rate
FROM hospital_performance
WHERE ed_time_general_mins IS NOT NULL
GROUP BY hospital_ownership
ORDER BY avg_ed_time DESC;

-- Query 6: Psychiatric vs General Patient Wait Times by State
SELECT
  state,
  ROUND(AVG(ed_time_general_mins), 1) AS avg_general_time,
  ROUND(AVG(ed_time_psych_mins), 1) AS avg_psych_time,
  ROUND(AVG(ed_time_psych_mins) - AVG(ed_time_general_mins), 1) AS psych_delta,
  COUNT(*) AS hospital_count
FROM hospital_performance
WHERE ed_time_general_mins IS NOT NULL
  AND ed_time_psych_mins IS NOT NULL
GROUP BY state
HAVING COUNT(*) >= 10
ORDER BY psych_delta DESC;
