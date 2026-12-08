#2) If we invest on for-hire truck which commodities would we be hauling?
USE indy_freight;
SELECT
COUNT(*) sample_row, # row count per commodity type for reference only
L.SCTG_LABEL commodity_type, #commodity labels from sctg_lookup table
ROUND(SUM(WGT_FACTOR),0) est_shipments, # estimated shipment per commodity
ROUND(SUM(SHIPMT_VALUE*WGT_FACTOR)/1e6,2) total_value_musd, #sum of total value per commodity in million usd
ROUND(SUM(SHIPMT_TONS*WGT_FACTOR)/1e3,2) total_ktons, #sum of total shipment tons per commodity in kilo tons
ROUND(SUM(SHIPMT_VALUE*WGT_FACTOR)/SUM(SHIPMT_TONS*WGT_FACTOR),2) value_per_ton_usd #total values per ton 
FROM  shipments S JOIN sctg_lookup L # join shipment table with sctg_lookup table
ON S.SCTG=L.SCTG 
WHERE S.MODE_LABEL="For-hire truck" #filter data for to fatch only "For-hire truck"
GROUP BY L.SCTG_LABEL # group similar commodity types 
ORDER BY total_value_musd DESC LIMIT 10 # show only top 10 record by total_value