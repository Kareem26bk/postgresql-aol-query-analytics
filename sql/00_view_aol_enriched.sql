-- =============================================================================
-- Central View: v_aol_enriched
-- Description: Creates the enrichment view over public.aoldata to normalize
--              search queries (lowercase), extract clean clicked domains via
--              RegEx, and isolate standalone 5-digit US ZIP code candidates.
-- Key Concepts: CREATE OR REPLACE VIEW, REGEXP_REPLACE, SUBSTRING (RegEx)
-- =============================================================================

CREATE OR REPLACE VIEW v_aol_enriched AS
SELECT
    id,
    anonid,
    query,
    LOWER(query) AS query_lower,
    querytime,
    itemrank,
    clickurl,
    LOWER(
        REGEXP_REPLACE(
            REGEXP_REPLACE(clickurl, '^https?://(www\.)?', '', 'i'),
            '/.*$', ''
        )
    ) AS clean_domain,
    SUBSTRING(query FROM '\m[0-9]{5}\M') AS extracted_plz
FROM public.aoldata;
