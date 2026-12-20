-- =============================================================================
-- Query 05: Top 15 US Cities Above National Average (ZIP-Code Queries)
-- Description: Returns the top 15 cities exceeding the overall average number
--              of valid ZIP-code queries per city, shown alongside the fixed
--              national average for direct comparison.
-- Key Concepts: CTE, Scalar Subqueries (SELECT & WHERE)
-- =============================================================================

WITH plz_staedte AS (
    SELECT
        o.ortsname,
        b.staatname,
        COUNT(*) AS anzahl_anfragen,
        COUNT(DISTINCT v.anonid) AS anzahl_nutzer,
        ROUND(100.0 * COUNT(v.clickurl) / COUNT(*), 2) AS ctr_prozent
    FROM v_aol_enriched v
    INNER JOIN Ort o ON v.extracted_plz = o.plz
    INNER JOIN Bundesstaat b ON o.staatcode = b.staatcode
    WHERE v.extracted_plz IS NOT NULL
    GROUP BY o.ortsname, b.staatname
)
SELECT
    ortsname,
    staatname,
    anzahl_anfragen,
    ROUND((SELECT AVG(anzahl_anfragen) FROM plz_staedte), 2) AS avg_pro_stadt,
    anzahl_nutzer,
    ctr_prozent
FROM plz_staedte
WHERE anzahl_anfragen > (SELECT AVG(anzahl_anfragen) FROM plz_staedte)
ORDER BY anzahl_anfragen DESC
LIMIT 15;
