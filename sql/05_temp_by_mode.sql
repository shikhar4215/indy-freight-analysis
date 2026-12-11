-- Q5: Of the temperature-controlled freight leaving Indy, how much does each mode carry?
-- Temperature-controlled (Y) only; percentages are shares of all Y freight
USE indy_freight;

SELECT
    MODE_LABEL AS mode,                                                       -- transport mode
    ROUND(SUM(WGT_FACTOR), 0) AS est_shipments,                               -- estimated real shipments
    ROUND(SUM(WGT_FACTOR * SHIPMT_VALUE) / 1e6, 2) AS total_value_musd,       -- weighted value, $ millions
    ROUND(SUM(WGT_FACTOR * SHIPMT_TONS) / 1e3, 2) AS total_ktons,             -- weighted short tons, thousands
    ROUND(SUM(WGT_FACTOR * SHIPMT_VALUE)
        / SUM(WGT_FACTOR * SHIPMT_TONS), 2) AS value_per_ton_usd,             -- total value / total tons, $ per short ton
    ROUND(100 * SUM(WGT_FACTOR)
        / SUM(SUM(WGT_FACTOR)) OVER (), 2) AS pct_shipments,                  -- share of Y shipments
    ROUND(100 * SUM(WGT_FACTOR * SHIPMT_VALUE)
        / SUM(SUM(WGT_FACTOR * SHIPMT_VALUE)) OVER (), 2) AS pct_value,       -- share of Y value
    ROUND(100 * SUM(WGT_FACTOR * SHIPMT_TONS)
        / SUM(SUM(WGT_FACTOR * SHIPMT_TONS)) OVER (), 2) AS pct_tons          -- share of Y tons
FROM shipments
WHERE TEMP_CNTL_YN = 'Y'                                                      -- temperature-controlled only
GROUP BY MODE_LABEL                                                           -- one row per mode
ORDER BY total_value_musd DESC;                                               -- highest value first