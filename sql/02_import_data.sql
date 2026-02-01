-- Import CMS data from CSV files

-- Step 1: Create staging table for hospitals (CSV has 38 columns, we only need 14)
CREATE TEMP TABLE hospitals_staging (
    facility_id VARCHAR(10),
    facility_name VARCHAR(255),
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(2),
    zip_code VARCHAR(10),
    county VARCHAR(100),
    telephone VARCHAR(20),
    hospital_type VARCHAR(100),
    hospital_ownership VARCHAR(100),
    emergency_services VARCHAR(5),
    birthing_friendly VARCHAR(50),
    hospital_overall_rating VARCHAR(20),
    hospital_overall_rating_footnote TEXT,
    col15 TEXT, col16 TEXT, col17 TEXT, col18 TEXT, col19 TEXT, col20 TEXT,
    col21 TEXT, col22 TEXT, col23 TEXT, col24 TEXT, col25 TEXT, col26 TEXT,
    col27 TEXT, col28 TEXT, col29 TEXT, col30 TEXT, col31 TEXT, col32 TEXT,
    col33 TEXT, col34 TEXT, col35 TEXT, col36 TEXT, col37 TEXT, col38 TEXT
);

\copy hospitals_staging FROM 'data/raw/Hospital_General_Information.csv' WITH (FORMAT csv, HEADER true, NULL '');

INSERT INTO hospitals (facility_id, facility_name, address, city, state, zip_code, county, telephone, hospital_type, hospital_ownership, emergency_services, birthing_friendly, hospital_overall_rating, hospital_overall_rating_footnote)
SELECT facility_id, facility_name, address, city, state, zip_code, county, telephone, hospital_type, hospital_ownership, emergency_services, birthing_friendly, hospital_overall_rating, hospital_overall_rating_footnote
FROM hospitals_staging;

-- Step 2: Create staging table for timeliness measures
CREATE TEMP TABLE timeliness_staging (
    facility_id VARCHAR(10),
    facility_name VARCHAR(255),
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(2),
    zip_code VARCHAR(10),
    county VARCHAR(100),
    telephone VARCHAR(20),
    condition VARCHAR(100),
    measure_id VARCHAR(50),
    measure_name VARCHAR(255),
    score VARCHAR(50),
    sample VARCHAR(50),
    footnote TEXT,
    start_date VARCHAR(20),
    end_date VARCHAR(20)
);

\copy timeliness_staging FROM 'data/raw/Timely_and_Effective_Care-Hospital.csv' WITH (FORMAT csv, HEADER true, NULL '');

-- Step 3: Insert into final table with date conversion
INSERT INTO timeliness_measures (facility_id, condition, measure_id, measure_name, score, sample, footnote, start_date, end_date)
SELECT
    facility_id,
    condition,
    measure_id,
    measure_name,
    score,
    sample,
    footnote,
    TO_DATE(start_date, 'MM/DD/YYYY'),
    TO_DATE(end_date, 'MM/DD/YYYY')
FROM timeliness_staging
WHERE facility_id IN (SELECT facility_id FROM hospitals);

-- Step 4: Verify import
SELECT 'Hospitals imported:' AS status, COUNT(*) AS count FROM hospitals
UNION ALL
SELECT 'Timeliness measures imported:', COUNT(*) FROM timeliness_measures;
