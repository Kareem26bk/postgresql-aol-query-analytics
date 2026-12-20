-- =============================================================================
-- Query 01: ZIP-Code Queries per US State (Normalized per 100k Residents)
-- Description: Ranks the top 15 US states by valid ZIP-code (PLZ) search
--              density per 100,000 inhabitants (2006 population).
-- Key Concepts: INNER JOIN, Type Casting (::NUMERIC), COUNT(DISTINCT)
-- =============================================================================

SELECT
    b.staatcode,
    b.staatname,
    b.einwohnerzahl2006,
    COUNT(*) AS anzahl_plz_anfragen,
    COUNT(DISTINCT v.anonid) AS anzahl_nutzer,
    ROUND((COUNT(*)::NUMERIC / b.einwohnerzahl2006) * 100000, 2) AS anfragen_pro_100k
FROM v_aol_enriched v
INNER JOIN Ort o ON v.extracted_plz = o.plz
INNER JOIN Bundesstaat b ON o.staatcode = b.staatcode
WHERE v.extracted_plz IS NOT NULL
GROUP BY b.staatcode, b.staatname, b.einwohnerzahl2006
ORDER BY anfragen_pro_100k DESC
LIMIT 15;
