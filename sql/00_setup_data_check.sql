-- =============================================================================
-- Verification Query: Sample Enriched View Output
-- Description: Displays 10 sample rows from v_aol_enriched containing both a
--              5-digit ZIP candidate and a normalized domain to verify the view.
-- =============================================================================

SELECT id, anonid, query, clean_domain, extracted_plz
FROM v_aol_enriched
WHERE extracted_plz IS NOT NULL AND clean_domain IS NOT NULL
LIMIT 10;
