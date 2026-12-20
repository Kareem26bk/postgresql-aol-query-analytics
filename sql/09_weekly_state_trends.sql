-- =============================================================================
-- Query 09: Weekly ZIP-Code Query Trends Across Major US States
-- Description: Tracks weekly query volume and overall CTR using ISO calendar
--              weeks, comparing CA, NY, FL, and PA side-by-side per week.
-- Key Concepts: DATE_TRUNC, TO_CHAR (ISO week), Pivoting via COUNT(*) FILTER
-- =============================================================================

SELECT
    TO_CHAR(DATE_TRUNC('week', v.querytime), 'IYYY-"KW"IW') AS kalenderwoche,
    DATE_TRUNC('week', v.querytime)::DATE AS wochenbeginn,
    COUNT(*) AS gesamt_plz_anfragen,
    COUNT(*) FILTER (WHERE b.staatcode = 'CA') AS ca_anfragen,
    COUNT(*) FILTER (WHERE b.staatcode = 'NY') AS ny_anfragen,
    COUNT(*) FILTER (WHERE b.staatcode = 'FL') AS fl_anfragen,
    COUNT(*) FILTER (WHERE b.staatcode = 'PA') AS pa_anfragen,
    ROUND(100.0 * COUNT(v.clickurl) / COUNT(*), 2) AS ctr_prozent
FROM v_aol_enriched v
INNER JOIN Ort o ON v.extracted_plz = o.plz
INNER JOIN Bundesstaat b ON o.staatcode = b.staatcode
WHERE v.extracted_plz IS NOT NULL
GROUP BY DATE_TRUNC('week', v.querytime)
ORDER BY wochenbeginn ASC;
