-- Q8: Base table for Power BI: one row per mode x commodity x temperature flag
-- Raw, unrounded totals in base units (US dollars, short tons); Power BI formats and calculates shares
USE indy_freight;

SELECT
    s.MODE_LABEL AS mode,                                         -- transport mode
    l.SCTG_LABEL AS commodity,                                    -- commodity label from lookup
    s.TEMP_CNTL_YN AS temp_control,                               -- Y = temperature-controlled, N = not
    COUNT(*) AS sample_rows,                                      -- survey rows, for reference only
    SUM(s.WGT_FACTOR) AS est_shipments,                           -- estimated real shipments
    SUM(s.SHIPMT_VALUE * s.WGT_FACTOR) AS total_value_usd,        -- weighted value, US dollars (not rounded)
    SUM(s.SHIPMT_TONS * s.WGT_FACTOR) AS total_tons               -- weighted short tons (not rounded)
FROM shipments s
JOIN sctg_lookup l
    ON s.SCTG = l.SCTG                                            -- attach commodity labels
GROUP BY s.MODE_LABEL, l.SCTG_LABEL, s.TEMP_CNTL_YN               -- one row per mode x commodity x flag
ORDER BY s.MODE_LABEL, l.SCTG_LABEL, s.TEMP_CNTL_YN;              -- grouped for easy reading