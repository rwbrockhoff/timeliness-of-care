# ED Timeliness of Care Analysis

Analysis of emergency department wait times and patient experience using CMS Hospital Compare data.

## Dashboard

[View on Tableau Public](https://public.tableau.com/views/TimelinessofCareAnalysis/ExecutiveSummary)

## Business Question

ED overcrowding leads to longer wait times and patients leaving without being seen. This project explores: **Where are hospitals failing CMS timeliness benchmarks, and what patterns emerge across geography and patient population?**

## Key Findings

- **148 minutes median ED wait time** nationally (~2.5 hours)
- **Geographic variation** — Northeast has longest waits (DC: 317 min), Midwest/Plains shortest (SD: 114 min)
- **LWBS correlates with wait time** — Hospitals over 4 hours average 4.7% LWBS vs 0.8% under 2 hours
- **Psychiatric patients wait longer** — 100-150 minutes longer than general ED patients nationally

## Data

**Source:** [CMS Hospital Compare](https://data.cms.gov/)

- Timely and Effective Care - Hospital dataset
- Hospital General Information dataset
- 4,052 hospitals across 50 states + DC
- Time period: Q3 2023 - Q2 2024

## Tools

- **PostgreSQL** - Data processing and analysis queries
- **Tableau** - Dashboard visualization

## Project Structure

- **sql/** - Database setup, data import, analysis queries, Tableau exports
- **dashboards/** - Tableau workbook and screenshots
- **case-study.md** - Full analysis writeup

## Limitations

- Different hospitals serve different patient populations
- Single year snapshot (no trend analysis)
- No staffing data available

See [case-study.md](case-study.md) for full methodology and findings.
