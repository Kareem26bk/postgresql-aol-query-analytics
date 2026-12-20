-- =============================================================================
-- Query 10: #1 Most Searched Topic per US State (ZIP-Code Queries)
-- Description: Determines the single highest-volume topic category for each
--              US state with deterministic tie-breaking, then returns the
--              top 15 states ranked by topic query volume.
-- Key Concepts: CTE, Window Function (ROW_NUMBER + PARTITION BY), Subquery
-- =============================================================================

WITH thema_pro_staat AS (
    SELECT
        b.staatcode,
        b.staatname,
        k.bezeichnung AS top_thema,
        COUNT(*) AS anzahl_anfragen,
        COUNT(DISTINCT v.anonid) AS anzahl_nutzer,
        ROUND(100.0 * COUNT(v.clickurl) / COUNT(*), 2) AS ctr_prozent
    FROM v_aol_enriched v
    INNER JOIN Ort o ON v.extracted_plz = o.plz
    INNER JOIN Bundesstaat b ON o.staatcode = b.staatcode
    INNER JOIN Kategorie k ON k.kategorietyp = 'Thema'
        AND v.query_lower LIKE '%' || k.bezeichnung || '%'
    WHERE v.extracted_plz IS NOT NULL
    GROUP BY b.staatcode, b.staatname, k.bezeichnung
)
SELECT
    staatcode,
    staatname,
    top_thema,
    anzahl_anfragen,
    anzahl_nutzer,
    ctr_prozent
FROM (
    SELECT
        staatcode,
        staatname,
        top_thema,
        anzahl_anfragen,
        anzahl_nutzer,
        ctr_prozent,
        ROW_NUMBER() OVER (
            PARTITION BY staatcode
            ORDER BY anzahl_anfragen DESC, top_thema ASC
        ) AS rang
    FROM thema_pro_staat
) ranked
WHERE rang = 1
ORDER BY anzahl_anfragen DESC
LIMIT 15;
