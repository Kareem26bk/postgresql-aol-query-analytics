-- =============================================================================
-- Query 04: Top POI Categories in ZIP-Code Queries
-- Description: Identifies the most frequently searched Point of Interest (POI)
--              categories combined with valid US ZIP codes, including state
--              reach, Click-Through Rate (CTR), and average ItemRank.
-- Key Concepts: 4-way INNER JOIN, Non-Equi Join (LIKE), CTR aggregation
-- =============================================================================

SELECT
    k.bezeichnung AS poi_kategorie,
    COUNT(*) AS anzahl_anfragen,
    COUNT(DISTINCT b.staatcode) AS anzahl_staaten,
    ROUND(100.0 * COUNT(v.clickurl) / COUNT(*), 2) AS ctr_prozent,
    ROUND(AVG(v.itemrank), 2) AS avg_itemrank
FROM v_aol_enriched v
INNER JOIN Ort o ON v.extracted_plz = o.plz
INNER JOIN Bundesstaat b ON o.staatcode = b.staatcode
INNER JOIN Kategorie k ON k.kategorietyp = 'POI'
    AND v.query_lower LIKE '%' || k.bezeichnung || '%'
WHERE v.extracted_plz IS NOT NULL
GROUP BY k.bezeichnung
ORDER BY anzahl_anfragen DESC;
