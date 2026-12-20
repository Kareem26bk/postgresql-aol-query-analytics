# AOL Search Log SQL Analytics (PostgreSQL)

Large-scale relational data analysis on **36.39 million search queries** from the Spring 2006 AOL Search Log dataset, enriched with real-world 2006 US geospatial, academic, and event datasets using **PostgreSQL**.

## Tech Stack
* **Database:** PostgreSQL (Views, CTEs, Window Functions, RegEx, Pivoting via `FILTER`, Geospatial Distance)
* **Documentation & Slides:** LaTeX (Beamer, `listings`)

## Data Model & Central View
The core dataset (`public.aoldata`, 36.39M rows) is enriched with 6 custom tables:
* `Bundesstaat` (51 US states + 2006 population)
* `Ort` (40,977 US ZIP codes with coordinates)
* `Hochschule` (25 major US universities & official `.edu` domains)
* `Kategorie` (20 POI & Topic categories)
* `Ereignis` (10 major Spring 2006 events) & `Ereignis_Bundesstaat` (8 regional mappings)

To avoid redundant RegEx computation, a central view **`v_aol_enriched`** normalizes `clickurl` into `clean_domain`, lowercases queries (`query_lower`), and extracts standalone 5-digit ZIP candidates (`extracted_plz`).

## Analytical Queries Overview

| # | Analysis Topic | Key SQL Concepts Used |
| :-: | :--- | :--- |
| **01** | ZIP-Code Queries per US State (per 100k pop.) | `INNER JOIN`, Type Casting (`::NUMERIC`), `COUNT(DISTINCT)` |
| **02** | Hourly Search Volume, CTR & Avg. ItemRank | `EXTRACT(HOUR / ISODOW)`, `CASE WHEN`, Implicit `NULL` handling |
| **03** | Most Searched City Routes & Air Distance (km) | Multi-CTE, `DISTINCT ON`, `SELF JOIN`, `REGEXP_MATCH`, Spherical Law of Cosines |
| **04** | Top POI Categories in ZIP-Code Queries | 4-way `INNER JOIN`, Non-Equi Join (`LIKE`), CTR Aggregation |
| **05** | Top 15 Cities Above National Average | CTE, Scalar Subqueries in `SELECT` and `WHERE` |
| **06** | US Universities & Official `.edu` Click Share | Pre-filtering CTE, Subdomain matching, `COUNT(*) FILTER (WHERE ...)` |
| **07** | Impact of Spring 2006 Events on Search Volume | `LEFT JOIN`, `STRING_AGG`, `COALESCE`, Range Join (`BETWEEN`) |
| **08** | Top 15 Clicked Domains & TLD Extraction | RegEx Capturing Groups (`SUBSTRING`), `HAVING` |
| **09** | Weekly State Trends (CA, NY, FL, PA) | `DATE_TRUNC('week')`, `TO_CHAR` (ISO Weeks), Pivoting with `FILTER` |
| **10** | #1 Search Topic per US State | Window Function (`ROW_NUMBER() OVER (PARTITION BY ...)`), Tie-breaking |

## Key Highlights
* **Washington, D.C.** leads in ZIP-code search density (**91.48** queries per 100k residents).
* **University searches** are strongly navigational, with **84%–97%** of clicks going directly to official `.edu` domains.
* **NCAA March Madness** boosted daily search volume by **+13.19%**, whereas **Easter** caused a **-23.19%** drop.

## How to Run
1. Load the AOL dataset into PostgreSQL as `public.aoldata`.
2. Execute `sql/00_schema_and_view.sql` to create the enrichment tables and `v_aol_enriched`.
3. Run any analytical query from the `sql/` directory using `psql` or pgAdmin.
