-- Q4: Which modes and commodities make up the temperature-controlled freight, and is pharma in there?
-- Temperature-controlled (Y) only; percentages are shares of all Y freight
USE indy_freight;

SELECT
    T.mode,
    T.commodity,
    ROUND(T.est_shipments, 0) AS est_shipments,                           -- estimated real shipments
    ROUND(T.total_value / 1e6, 2) AS total_value_musd,                    -- weighted value, $ millions
    ROUND(T.total_tons / 1e3, 2) AS total_ktons,                          -- weighted short tons, thousands
    ROUND(T.total_value / T.total_tons, 2) AS value_per_ton_usd,          -- total value / total tons
    ROUND(100 * T.est_shipments / SUM(T.est_shipments) OVER (), 2) AS pct_shipments,  -- share of Y shipments
    ROUND(100 * T.total_value / SUM(T.total_value) OVER (), 2) AS pct_value,          -- share of Y value
    ROUND(100 * T.total_tons / SUM(T.total_tons) OVER (), 2) AS pct_tons              -- share of Y tons
FROM (
    SELECT
        S.MODE_LABEL AS mode,                                             -- transport mode
        L.SCTG_LABEL AS commodity,                                        -- commodity label from lookup
        SUM(S.WGT_FACTOR) AS est_shipments,                               -- unrounded totals
        SUM(S.SHIPMT_VALUE * S.WGT_FACTOR) AS total_value,
        SUM(S.SHIPMT_TONS * S.WGT_FACTOR) AS total_tons
    FROM shipments S
    JOIN sctg_lookup L
        ON S.SCTG = L.SCTG                                                -- attach commodity labels
    WHERE S.TEMP_CNTL_YN = 'Y'                                            -- temperature-controlled only
    GROUP BY S.MODE_LABEL, L.SCTG_LABEL                                   -- one row per mode x commodity
) AS T
ORDER BY T.total_value DESC;                                              -- biggest cells first