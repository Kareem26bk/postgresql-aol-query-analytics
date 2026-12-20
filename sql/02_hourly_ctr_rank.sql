-- =============================================================================
-- Query 02: Hourly Search Volume, CTR & Avg. ItemRank (Weekday vs. Weekend)
-- Description: Analyzes hourly search demand, clicks, Click-Through Rate (CTR),
--              and average ItemRank split by weekday (Werktag) vs. weekend
--              (Wochenende).
-- Key Concepts: EXTRACT(HOUR / ISODOW), CASE WHEN, Implicit NULL handling
-- =============================================================================

SELECT
    EXTRACT(HOUR FROM querytime)::INTEGER AS stunde,
    CASE
        WHEN EXTRACT(ISODOW FROM querytime) IN (6, 7) THEN 'Wochenende'
        ELSE 'Werktag'
    END AS tagestyp,
    COUNT(*) AS anzahl_anfragen,
    COUNT(clickurl) AS anzahl_klicks,
    ROUND(100.0 * COUNT(clickurl) / COUNT(*), 2) AS ctr_prozent,
    ROUND(AVG(itemrank), 2) AS avg_itemrank
FROM public.aoldata
GROUP BY
    EXTRACT(HOUR FROM querytime),
    CASE
        WHEN EXTRACT(ISODOW FROM querytime) IN (6, 7) THEN 'Wochenende'
        ELSE 'Werktag'
    END
ORDER BY stunde, tagestyp;
