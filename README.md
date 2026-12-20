# AOL Search Log SQL Analytics (PostgreSQL)

Large-scale relational data analysis on **36.39 million search queries** from the Spring 2006 AOL Search Log dataset, enriched with US geospatial, academic, and event datasets using **PostgreSQL**.

## Project Context
This repository documents the **PostgreSQL view design and analytical SQL queries** developed as part of a collaborative university Database Systems project (*Übung 2*). To respect team authorship, only the SQL implementation and query logic are published here; joint presentation materials are intentionally excluded.

## Tech Stack
* **Database:** PostgreSQL
* **SQL Techniques:** Views, Multi-CTEs, Window Functions (`ROW_NUMBER`), Scalar Subqueries, RegEx (`REGEXP_REPLACE`, `REGEXP_MATCH`, `SUBSTRING`), Pivoting (`COUNT(*) FILTER`), Range & Non-Equi Joins, and Spherical Law of Cosines distance calculation.

## Data Model & Central View
The core search log table (`public.aoldata`, 36.39M rows) is enriched with 6 auxiliary tables:
* **`Bundesstaat`** (51 rows) — US states and 2006 population (`einwohnerzahl2006`)
* **`Ort`** (40,977 rows) — US ZIP codes (`plz`), city names, and coordinates (`breitengrad`, `laengengrad`)
* **`Hochschule`** (25 rows) — Major US universities and official `.edu` domains
* **`Kategorie`** (20 rows) — `POI` and `Thema` keyword categories
* **`Ereignis`** (10 rows) & **`Ereignis_Bundesstaat`** (8 rows) — Major Spring 2006 events and regional state mappings

To avoid repeating expensive RegEx operations across queries, a central view **`v_aol_enriched`** (`sql/00_view_aol_enriched.sql`) extends `public.aoldata` with three derived columns:
* `query_lower` — Lowercased search query for case-insensitive matching
* `clean_domain` — Normalized hostname extracted from `clickurl`
* `extracted_plz` — First standalone 5-digit ZIP candidate extracted via `\m[0-9]{5}\M`

## SQL Queries Overview

| File | Analysis Topic | Key SQL Concepts |
| :--- | :--- | :--- |
| `00_view_aol_enriched.sql` | Central enrichment view definition | `CREATE OR REPLACE VIEW`, `REGEXP_REPLACE`, `SUBSTRING` |
| `00_setup_data_check.sql` | Sample verification of enriched view output | Filtering `NOT NULL` derived fields |
| `01_plz_per_state.sql` | Top 15 US states by ZIP queries per 100k residents | `INNER JOIN`, `::NUMERIC` casting, `COUNT(DISTINCT)` |
| `02_hourly_ctr_rank.sql` | Hourly volume, CTR & avg. ItemRank (Weekday vs. Weekend) | `EXTRACT(HOUR / ISODOW)`, `CASE WHEN`, `NULL` handling |
| `03_route_distances.sql` | Top 15 city-to-city routes & air distance (km) | Multi-CTE, `DISTINCT ON`, `ILIKE`, `REGEXP_MATCH`, `SELF JOIN`, Spherical Law of Cosines |
| `04_poi_categories.sql` | Top POI categories in ZIP-code queries | 4-way `INNER JOIN`, Non-Equi Join (`LIKE`), CTR |
| `05_top_cities_avg.sql` | Top 15 US cities above national average | CTE, Scalar Subqueries in `SELECT` & `WHERE` |
| `06_universities_edu.sql` | Top 15 US universities & official `.edu` click share | Pre-filtering CTE, subdomain matching, `COUNT(*) FILTER` |
| `07_events_impact.sql` | Impact of Spring 2006 events on daily volume & CTR | Multi-CTE, `LEFT JOIN`, `STRING_AGG`, `COALESCE`, `BETWEEN` Range Join |
| `08_top_domains_plz.sql` | Top 15 clicked domains & TLD extraction (min. 20 clicks) | RegEx capturing group (`SUBSTRING`), `HAVING` |
| `09_weekly_state_trends.sql` | Weekly ZIP query trends (CA, NY, FL, PA) | `DATE_TRUNC('week')`, ISO weeks (`TO_CHAR`), Pivoting via `FILTER` |
| `10_top_topic_per_state.sql` | #1 searched topic per US state (Top 15 states) | CTE, `ROW_NUMBER() OVER (PARTITION BY ...)`, tie-breaking |

## Key Findings
* **Washington, D.C.** ranks first in ZIP-code search density (**91.48** queries per 100k residents).
* **University queries** are predominantly navigational, with **84%–97%** of clicks directed to official `.edu` domains.
* **NCAA March Madness** drove a **+13.19%** increase in daily search volume, whereas **Easter** resulted in a **-23.19%** drop.

## How to Run
1. Load the Spring 2006 AOL dataset into PostgreSQL as `public.aoldata` and populate the 6 enrichment tables.
2. Create the central view by running `sql/00_view_aol_enriched.sql`.
3. Verify the view output with `sql/00_setup_data_check.sql`.
4. Execute any analytical query (`sql/01_plz_per_state.sql` through `sql/10_top_topic_per_state.sql`) via `psql` or pgAdmin.
