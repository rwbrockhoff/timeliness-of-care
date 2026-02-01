-- Create tables for CMS Hospital data

-- Hospital General Information
CREATE TABLE hospitals (
    facility_id VARCHAR(10) PRIMARY KEY,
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
    hospital_overall_rating_footnote TEXT
);

-- Timely and Effective Care measures
CREATE TABLE timeliness_measures (
    id SERIAL PRIMARY KEY,
    facility_id VARCHAR(10) REFERENCES hospitals(facility_id),
    condition VARCHAR(100),
    measure_id VARCHAR(50),
    measure_name VARCHAR(255),
    score VARCHAR(50),
    sample VARCHAR(50),
    footnote TEXT,
    start_date DATE,
    end_date DATE
);

-- Indexes for common queries
CREATE INDEX idx_timeliness_facility ON timeliness_measures(facility_id);
CREATE INDEX idx_timeliness_measure ON timeliness_measures(measure_id);
CREATE INDEX idx_hospitals_state ON hospitals(state);
