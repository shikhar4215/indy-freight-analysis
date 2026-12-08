#What share of Indy's outbound freight, by value and by tons, needs temprature control?
USE  indy_freight;
SELECT
TEMP_CNTL_YN,
est_shipments,
total_value_musd,
total_ktons,
ROUND(est_shipments/SUM(est_shipments) OVER()*100,2) pct_shipments, # calculate percentage of grand total using sum() over() function
ROUND(total_value_musd/SUM(total_value_musd) OVER()*100,2) ct_value, # calculate percentage of the grand total using sum() over() function
ROUND(total_ktons/SUM(total_ktons) OVER()*100,2) pct_ktons # calculate percentage of  grand total using sum() over() function
FROM  #use sub-query to enable windows function
(SELECT 
TEMP_CNTL_YN, #temperature flag for Y or N
ROUND(SUM(WGT_FACTOR),0) est_shipments, #estimated_real shipments
ROUND(SUM(SHIPMT_VALUE*WGT_FACTOR)/1e6,2) AS total_value_musd, #total value, millions of USD
ROUND(SUM(SHIPMT_TONS*WGT_FACTOR)/1e3,2) AS total_ktons #total weight, thousands of short tons
FROM shipments 
GROUP BY TEMP_CNTL_YN #GROUP BY temprature flag
)T
