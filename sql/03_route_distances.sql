-- =============================================================================
-- Query 03: Most Searched City Routes & Air Distance (km)
-- Description: Extracts "from <city> to <city>" route queries, maps each city
--              to its primary state via DISTINCT ON, and computes great-circle
--              distances using the Spherical Law of Cosines.
-- Key Concepts: Multi-CTE, DISTINCT ON, SELF JOIN, REGEXP_MATCH, ILIKE
-- =============================================================================

WITH stadt_pro_staat AS (
    SELECT
        LOWER(ortsname) AS ort_lower,
        ortsname,
        staatcode,
        COUNT(*) AS plz_anzahl,
        AVG(breitengrad)::DOUBLE PRECISION AS lat,
        AVG(laengengrad)::DOUBLE PRECISION AS lon
    FROM Ort
    GROUP BY LOWER(ortsname), ortsname, staatcode
),
hauptstaedte AS (
    SELECT DISTINCT ON (ort_lower)
        ort_lower,
        ortsname,
        staatcode,
        lat,
        lon
    FROM stadt_pro_staat
    ORDER BY ort_lower, plz_anzahl DESC, staatcode ASC
),
routen AS (
    SELECT
        REGEXP_MATCH(LOWER(query), '\mfrom ([a-z]+(?: [a-z]+)?) to ([a-z]+(?: [a-z]+)?)\M') AS paar
    FROM public.aoldata
    WHERE query ILIKE '%from % to %'
)
SELECT
    s1.ortsname || ' (' || s1.staatcode || ')' AS start_ort,
    s2.ortsname || ' (' || s2.staatcode || ')' AS ziel_ort,
    COUNT(*) AS anzahl_anfragen,
    ROUND((
        6371 * ACOS(
            LEAST(1.0, GREATEST(-1.0,
                COS(RADIANS(s1.lat)) * COS(RADIANS(s2.lat)) *
                COS(RADIANS(s2.lon) - RADIANS(s1.lon)) +
                SIN(RADIANS(s1.lat)) * SIN(RADIANS(s2.lat))
            ))
        )
    )::NUMERIC, 1) AS distanz_km
FROM routen r
INNER JOIN hauptstaedte s1 ON r.paar[1] = s1.ort_lower
INNER JOIN hauptstaedte s2 ON r.paar[2] = s2.ort_lower
WHERE s1.ort_lower <> s2.ort_lower
GROUP BY s1.ortsname, s1.staatcode, s2.ortsname, s2.staatcode, s1.lat, s1.lon, s2.lat, s2.lon
HAVING COUNT(*) >= 10
ORDER BY anzahl_anfragen DESC
LIMIT 15;
