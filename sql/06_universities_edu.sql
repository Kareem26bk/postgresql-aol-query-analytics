-- =============================================================================
-- Query 06: US Universities & Official .edu Click Share
-- Description: Measures total search demand for 25 major US universities and
--              calculates the share of queries resulting in a direct click on
--              the official .edu domain or its subdomains.
-- Key Concepts: Pre-filtering CTE, Subdomain matching, COUNT(*) FILTER
-- =============================================================================

WITH edu_kandidaten AS (
    SELECT
        anonid,
        query_lower,
        clean_domain,
        itemrank
    FROM v_aol_enriched
    WHERE clean_domain LIKE '%.edu'
       OR query_lower LIKE '%university%'
       OR query_lower LIKE '%institute%'
       OR query_lower LIKE '%.edu%'
)
SELECT
    h.name AS hochschule,
    b.staatcode,
    h.offizielledomain,
    COUNT(*) AS anzahl_anfragen,
    COUNT(DISTINCT e.anonid) AS anzahl_nutzer,
    COUNT(*) FILTER (
        WHERE e.clean_domain = LOWER(h.offizielledomain)
           OR e.clean_domain LIKE '%.' || LOWER(h.offizielledomain)
    ) AS offizielle_edu_klicks,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE e.clean_domain = LOWER(h.offizielledomain)
               OR e.clean_domain LIKE '%.' || LOWER(h.offizielledomain)
        ) / COUNT(*),
        2
    ) AS edu_anteil_prozent,
    ROUND(AVG(e.itemrank), 2) AS avg_itemrank
FROM edu_kandidaten e
INNER JOIN Hochschule h ON
    e.clean_domain = LOWER(h.offizielledomain)
    OR e.clean_domain LIKE '%.' || LOWER(h.offizielledomain)
    OR e.query_lower LIKE '%' || LOWER(h.name) || '%'
    OR e.query_lower LIKE '%' || LOWER(h.offizielledomain) || '%'
INNER JOIN Bundesstaat b ON h.staatcode = b.staatcode
GROUP BY h.name, b.staatcode, h.offizielledomain
ORDER BY anzahl_anfragen DESC
LIMIT 15;
