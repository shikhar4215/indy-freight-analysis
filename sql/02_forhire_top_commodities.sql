-- Q2b: If we invest in for-hire trucking, which commodities would we be hauling?
-- Top 10 for-hire commodities by value OR by tons (Indy origin, 2022, weighted)
USE indy_freight;

SELECT *
FROM (
    SELECT
        COUNT(*) AS sample_rows,                                      -- survey rows per commodity, for reference only
        L.SCTG_LABEL AS commodity_type,                               -- commodity label from sctg_lookup
        ROUND(SUM(S.WGT_FACTOR), 0) AS est_shipments,                 -- estimated real shipments
        ROUND(SUM(S.SHIPMT_VALUE * S.WGT_FACTOR) / 1e6, 2) AS total_value_musd,  -- weighted value, $ millions
        ROUND(SUM(S.SHIPMT_TONS * S.WGT_FACTOR) / 1e3, 2) AS total_ktons,        -- weighted short tons, thousands
        ROUND(SUM(S.SHIPMT_VALUE * S.WGT_FACTOR)
            / SUM(S.SHIPMT_TONS * S.WGT_FACTOR), 2) AS value_per_ton_usd,       -- total value / total tons
        RANK() OVER (ORDER BY SUM(S.SHIPMT_VALUE * S.WGT_FACTOR) DESC) AS value_rank,  -- rank by unrounded value
        RANK() OVER (ORDER BY SUM(S.SHIPMT_TONS * S.WGT_FACTOR) DESC) AS tons_rank     -- rank by unrounded tons
    FROM shipments S
    JOIN sctg_lookup L
        ON S.SCTG = L.SCTG                                            -- attach commodity labels
    WHERE S.MODE_LABEL = 'For-hire truck'                             -- for-hire truck shipments only
    GROUP BY L.SCTG_LABEL                                             -- one row per commodity
) AS T                                                                -- derived table alias
WHERE T.value_rank <= 10 OR T.tons_rank <= 10                         -- keep top 10 by EITHER value or tons
ORDER BY T.value_rank;                                                -- value leaders first