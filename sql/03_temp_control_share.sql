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
)T;

#Wich commodities make up that 17.5B(17488.96M) and is pharma in there
SELECT
TEMP_CNTL_YN,
MODE_LABEL,#shows mode of freight transportations 
SCTG_LABEL,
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
ROUND(SUM(SHIPMT_TONS*WGT_FACTOR)/1e3,2) AS total_ktons, #total weight, thousands of short tons
MODE_LABEL,
L.SCTG_LABEL
FROM shipments S JOIN sctg_lookup L 
ON S.SCTG=L.SCTG
WHERE TEMP_CNTL_YN='Y'
GROUP BY TEMP_CNTL_YN,SCTG_LABEL #GROUP BY temprature flag
)T ORDER BY total_value_musd DESC
