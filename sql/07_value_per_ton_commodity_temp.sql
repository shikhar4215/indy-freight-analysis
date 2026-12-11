-- Q7 For each commodity, is temperature-controlled frieght worth more per ton than the same commodity shipped without temperature controlled?

USE indy_freight;

SELECT
	s.TEMP_CNTL_YN, 															  -- label for temperature controlled
    l.SCTG_LABEL AS commodity,                                                    -- commodity label from lookup
    ROUND(SUM(s.WGT_FACTOR), 0) AS est_shipments,                                 -- estimated real shipments
    ROUND(SUM(s.WGT_FACTOR * s.SHIPMT_VALUE) / 1e6, 2) AS total_value_musd,       -- weighted value, $ millions
    ROUND(SUM(s.WGT_FACTOR * s.SHIPMT_TONS) / 1e3, 2) AS total_ktons,             -- weighted short tons, thousands
    ROUND(SUM(s.WGT_FACTOR * s.SHIPMT_VALUE)
        / SUM(s.WGT_FACTOR * s.SHIPMT_TONS), 2) AS value_per_ton_usd,             -- total value / total tons, $ per short ton
    ROUND(100 * SUM(s.WGT_FACTOR)
        / SUM(SUM(s.WGT_FACTOR)) OVER (), 2) AS pct_shipments,                    -- share of Y shipments
    ROUND(100 * SUM(s.WGT_FACTOR * s.SHIPMT_VALUE)
        / SUM(SUM(s.WGT_FACTOR * s.SHIPMT_VALUE)) OVER (), 2) AS pct_value,       -- share of Y value
    ROUND(100 * SUM(s.WGT_FACTOR * s.SHIPMT_TONS)
        / SUM(SUM(s.WGT_FACTOR * s.SHIPMT_TONS)) OVER (), 2) AS pct_tons          -- share of Y tons
FROM shipments s
JOIN sctg_lookup l
    ON s.SCTG = l.SCTG                                                            -- attach commodity labels                                                       -- temperature-controlled only
GROUP BY l.SCTG_LABEL,s.TEMP_CNTL_YN                                              -- one row per commodity, all modes combined
ORDER BY l.SCTG_LABEL;                                                  		  -- highest value first