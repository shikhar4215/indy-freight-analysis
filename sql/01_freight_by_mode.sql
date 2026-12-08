#1) How much Frieght, in dollars and tons, leave indy by each mode?
USE indy_freight;
#readable mode name
SELECT 
	COUNT(*) sample_rows, #rows in our sample (for reference only)
    ROUND(SUM(SHIPMT_VALUE*WGT_FACTOR)/1e6,2) AS total_value_musd, #total value, millions of USD
    ROUND(SUM(SHIPMT_TONS*WGT_FACTOR)/1e3,2) AS total_ktons, #total weight, thousands of short tons
    MODE_LABEL
FROM shipments
#one row per mode
GROUP BY MODE_LABEL
ORDER BY total_value_musd; DESC #highest values first