-- =============================================================================
-- Sanity Check: Row Counts for Enrichment Tables
-- Description: Verifies that all 6 enrichment tables were imported correctly
--              with the expected row counts.
-- Key Concepts: UNION ALL aggregation
-- =============================================================================

SELECT 'Bundesstaat' AS tabelle, COUNT(*) AS anzahl FROM Bundesstaat
UNION ALL
SELECT 'Kategorie', COUNT(*) FROM Kategorie
UNION ALL
SELECT 'Hochschule', COUNT(*) FROM Hochschule
UNION ALL
SELECT 'Ereignis', COUNT(*) FROM Ereignis
UNION ALL
SELECT 'Ereignis_Bundesstaat', COUNT(*) FROM Ereignis_Bundesstaat
UNION ALL
SELECT 'Ort', COUNT(*) FROM Ort;
