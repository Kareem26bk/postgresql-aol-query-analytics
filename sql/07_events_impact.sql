-- =============================================================================
-- Query 07: Impact of Spring 2006 Events on Daily Search Volume & CTR
-- Description: Compares average daily query volume during major Spring 2006
--              events against the overall daily baseline, calculating the
--              percentage deviation for each event.
-- Key Concepts: Multi-CTE, LEFT JOIN, STRING_AGG, COALESCE, Range Join (BETWEEN)
-- =============================================================================

WITH tagesvolumen AS (
    SELECT
        querytime::DATE AS tag,
        COUNT(*) AS tages_anfragen,
        ROUND(100.0 * COUNT(clickurl) / COUNT(*), 2) AS tages_ctr
    FROM public.aoldata
    GROUP BY querytime::DATE
),
ereignis_region AS (
    SELECT
        e.ereignisid,
        e.bezeichnung,
        e.ereignistyp,
        e.startdatum,
        e.enddatum,
        COALESCE(STRING_AGG(eb.staatcode, ', ' ORDER BY eb.staatcode), 'National') AS region
    FROM Ereignis e
    LEFT JOIN Ereignis_Bundesstaat eb ON e.ereignisid = eb.ereignisid
    GROUP BY e.ereignisid, e.bezeichnung, e.ereignistyp, e.startdatum, e.enddatum
)
SELECT
    er.bezeichnung AS ereignis,
    er.ereignistyp,
    er.region,
    COUNT(t.tag) AS dauer_tage,
    ROUND(AVG(t.tages_anfragen), 0) AS avg_anfragen_pro_tag,
    ROUND((SELECT AVG(tages_anfragen) FROM tagesvolumen), 0) AS basis_avg_pro_tag,
    ROUND(
        100.0 * (AVG(t.tages_anfragen) - (SELECT AVG(tages_anfragen) FROM tagesvolumen))
        / (SELECT AVG(tages_anfragen) FROM tagesvolumen),
        2
    ) AS abweichung_prozent,
    ROUND(AVG(t.tages_ctr), 2) AS avg_ctr_prozent
FROM ereignis_region er
INNER JOIN tagesvolumen t ON t.tag BETWEEN er.startdatum AND er.enddatum
GROUP BY er.ereignisid, er.bezeichnung, er.ereignistyp, er.region
ORDER BY avg_anfragen_pro_tag DESC;
