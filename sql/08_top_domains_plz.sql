-- =============================================================================
-- Query 08: Top 15 Clicked Domains & TLD Extraction (ZIP-Code Queries)
-- Description: Ranks the most frequently clicked domains in valid ZIP-code
--              searches (minimum 20 clicks), extracts each top-level domain
--              (TLD), and reports user count, state spread, and avg. ItemRank.
-- Key Concepts: RegEx capturing group (SUBSTRING), HAVING filter
-- =============================================================================

SELECT
    v.clean_domain AS domain,
    SUBSTRING(v.clean_domain FROM '\.([^.]+)$') AS tld,
    COUNT(*) AS anzahl_klicks,
    COUNT(DISTINCT v.anonid) AS anzahl_nutzer,
    COUNT(DISTINCT b.staatcode) AS anzahl_staaten,
    ROUND(AVG(v.itemrank), 2) AS avg_itemrank
FROM v_aol_enriched v
INNER JOIN Ort o ON v.extracted_plz = o.plz
INNER JOIN Bundesstaat b ON o.staatcode = b.staatcode
WHERE v.extracted_plz IS NOT NULL
  AND v.clean_domain IS NOT NULL
  AND v.clean_domain <> ''
GROUP BY v.clean_domain, SUBSTRING(v.clean_domain FROM '\.([^.]+)$')
HAVING COUNT(*) >= 20
ORDER BY anzahl_klicks DESC
LIMIT 15;
