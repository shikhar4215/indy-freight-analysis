# Findings log

One line per finding: the claim, the number, and the query that produces it.
All figures are weighted with `WGT_FACTOR`, cover shipments originating in the Indianapolis CFS area (18-294) in 2022, and use short tons (2,000 lb).
"Value" is the value of the goods shipped, not freight revenue.

## 1. Freight leaving Indy by mode

- Total outbound freight: **$175,468.20M** in value and **94,622.90k tons**, about **449.8M** estimated shipments (569,727 sample rows). *(sql/01_freight_by_mode.sql)*
- For-hire truck is the largest mode by value and tons: **46.01% of value** ($80,735.11M), **41.37% of tons**, but only **12.09% of shipments**. *(sql/01_freight_by_mode.sql)*
- Parcel/courier is the largest mode by shipment count (**65.33%**) but carries only **1.44% of tons** (21.72% of value). *(sql/01_freight_by_mode.sql)*
- The "biggest mode" depends on the metric: parcel by shipments, for-hire truck by value and tons. *(sql/01_freight_by_mode.sql)*

## 2. What for-hire trucks carry

- Motorized vehicles and parts lead for-hire freight at **$17,743.66M**, followed by electronics (**$8,539.80M**) and machinery (**$8,371.80M**). *(sql/02_forhire_top_commodities.sql)*
- Pharmaceutical products are not in the for-hire top 10 by value. *(sql/02_forhire_top_commodities.sql)*
- Top 10 by **both** value and tons (the core for-hire market): vehicles/parts, base metal (primary shapes), prepared foodstuffs, articles of base metal, mixed freight, gasoline/aviation fuel, and animal feed. Together they are **$42,812.39M, about 53% of for-hire value**. *(sql/02_forhire_top_commodities.sql; share = 42,812.39 / 80,735.11)*
- Top 10 by **value only** (light, high-value): electronics (**$23,454/ton**), machinery and miscellaneous manufactured products. *(sql/02_forhire_top_commodities.sql)*
- Top 10 by **tons only** (heavy, low-value): gravel and crushed stone is the #1 for-hire commodity by weight (**9,234.68k tons, about $8/ton**) but #32 by value; also non-metallic mineral products and fuel oils. *(sql/02_forhire_top_commodities.sql)*

## 3. Temperature-controlled freight

- Temperature-controlled (Y) freight is **3.02% of shipments**, **9.97% of value** ($17,488.96M) and **7.35% of tons**. *(sql/03_temp_control_share.sql)*
- On average, Y freight is worth about **$2,515/ton** vs **$1,802/ton** for N, and about **$1,286/shipment** vs **$362**. *(sql/03_temp_control_share.sql)*

## 4. Who carries temperature-controlled freight

- For-hire trucks carry **42.8%** of Y value ($7,485.59M) in only **9.09%** of Y shipments, at about **$2,974/ton**. *(sql/05_temp_by_mode.sql)*
- Company-owned trucks carry a similar **41.72%** of Y value but in **46.63%** of Y shipments and **47.88%** of Y tons, at about **$2,192/ton**: many smaller loads. *(sql/05_temp_by_mode.sql)*
- Parcel/courier carries **12.25%** of Y value and **43.49%** of Y shipments, but under 0.5% of Y tons. *(sql/05_temp_by_mode.sql)*
- The single largest Y segment is for-hire truck × prepared foodstuffs at **$3,902.10M**. *(sql/04_temp_by_mode_commodity.sql)*

## 5. What temperature-controlled freight is

- Prepared foodstuffs are the largest Y commodity: **34.32% of Y value** and **46.25% of Y tons**. *(sql/06_temp_by_commodity.sql)*
- Pharmaceutical products are **14.39% of Y value** ($2,516.71M) and **27.77% of Y shipments**, but only **0.44% of Y tons**. *(sql/06_temp_by_commodity.sql)*
- Most temperature-controlled pharma moves by parcel/courier: **$1,974.85M** of $2,516.71M (about 78.5%). *(sql/04_temp_by_mode_commodity.sql; share = 1,974.85 / 2,516.71)*

## 6. Does temperature control make freight more valuable?

- Within the same commodity, Y freight is not consistently worth more per ton than N. Prepared foodstuffs: ratio **0.97** (about equal). Mixed freight: **0.67** (Y lower). *(sql/07_value_per_ton_commodity_temp.sql)*
- The overall Y vs N gap in section 3 is driven by commodity mix: N includes large volumes of low-value bulk freight. Gravel and crushed stone alone is **30,202k tons (31.92% of all tons)** worth only **$289.92M (about $9.60/ton)**, all non-temperature-controlled. *(sql/08_base_mode_commodity_temp.sql: sum of the gravel rows; share = 30,202 / 94,623)*

## Limitations

- Demand only: the data has no shipping rates, costs, margins or competitor information.
- Value is the value of the goods, not what carriers earn for moving them.
- Express packages are coded as parcel/courier, not air, so air's share is understated.
- Freight passing through Indy hubs without originating here is not included.
- One year (2022) only; no monthly or seasonal detail.
- The public-use file adds noise to value and weight and caps very large values.

## 7. Do temperature-controlled shipments travel farther? No, and they don't consistently travel shorter either.

- Across all modes, Y's weighted median is 132 mi vs N's 338 mi. That gap is mostly mode mix: 82.8% of Y sample rows are company-owned local delivery (25 mi median).
- Inside for-hire truck, the direction depends on weighting: weighted Y 244 vs N 320 mi; unweighted Y 334.5 vs N 247 mi. 
- The Mann-Whitney U test (unweighted, one-sided "Y shorter") gives p = 1.0, with Y longer in 56.1% of pairs.
- Implication: refrigerated and dry for-hire freight both move regional distances (~250–330 mi), so a reefer add-on can share the same regional network.

## Limitation

- Mann-Whitney ignores survey weights, so it describes the sample, not the population.