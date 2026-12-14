# Where Should Indy Invest? Outbound Freight Analysis for Indianapolis (2022)

> **Status:** Analysis, statistics and dashboard complete (December 2026).

**Tools:** Python (pandas, NumPy, SciPy) · SQL (MySQL) · Power BI

**TL;DR:** An Indianapolis logistics company should invest in **for-hire regional trucking**, the largest hired-out market leaving Indy (46.01% of outbound freight value, 41.37% of tons). The best add-on is **refrigerated capacity for food**: for-hire temperature-controlled food is a $3,902.10M segment, the single largest slice of temperature-controlled freight, and it moves the same regional distances as dry freight.

---

## 1. The business problem

Indianapolis is called the "Crossroads of America." It's home to a major FedEx hub, Amazon and Walmart fulfillment centers, and a growing pharmaceutical manufacturing base. A local logistics company has to decide where to put its next capital investment.

**Main question:**
Which transportation mode (truck, rail, air) should an Indianapolis logistics company invest in, based on the value and tonnage of freight leaving Indy in 2022?

**Sub-questions:**
1. Which commodities leaving Indy carry the most value and the most tons, and by which mode?
2. What share of outbound freight (by tons and value) needs temperature control?
3. Do temperature-controlled shipments travel farther than non-controlled ones? *(statistical test)*
4. What is the value per ton by commodity and by temperature-control need?

---

## 2. Data

| | |
|---|---|
| **Source** | [2022 Commodity Flow Survey Public Use Microdata Sample (CFS PUMS)](https://www.census.gov/data/datasets/2022/econ/cfs/historical-datasets.html), U.S. Census Bureau and Bureau of Transportation Statistics. Released January 2026. |
| **Unit of analysis** | One row = one sampled shipment |
| **Full file size** | 37,576,546 shipment records nationally (per the [PUMS User's Guide](https://www2.census.gov/programs-surveys/cfs/datasets/2022/cfs_2022_pums_users_guide.pdf)) |
| **Subset used** | Shipments originating in the Indianapolis-Carmel-Muncie CFS Area (`ORIG_CFS_AREA = 18-294`): **569,727 sampled shipments** (no rows dropped during cleaning) |
| **Time period** | Calendar year 2022 (single snapshot; the file has no date/month field) |
| **Key fields** | origin/destination area, commodity (SCTG), mode, value ($), weight (lb), great-circle distance (mi), temperature-controlled flag, export flag, hazmat flag, weighting factor |

Raw data is **not** stored in this repo because of its size (680 MB zipped). See [How to reproduce](#8-how-to-reproduce).

---

## 3. Approach

```
Question → Data → Cleaning (pandas/NumPy) → Analysis (SQL + pandas) → Statistics → Dashboard (Power BI) → Insights → Recommendations
```

| Step | What I did | Where |
|---|---|---|
| Load & filter | Read the 37.6M-row national file in 1M-row chunks (to fit 6 GB RAM) and kept Indianapolis-origin shipments | `notebooks/01_load_and_filter.ipynb` |
| Profile | Checked missing values, hidden missing codes, distributions (strong right skew) and outliers; investigated extreme rows before deciding anything | `notebooks/02_profiling.ipynb` |
| Clean | Decoded mode and commodity codes, added short tons, flagged one suspect row; four documented decisions (below) | `notebooks/03_cleaning.ipynb` |
| Load to MySQL | Loaded cleaned data and an SCTG lookup table with pandas `to_sql`; row counts reconciled (569,727 and 51) | `notebooks/04_load_to_mysql.ipynb` |
| SQL analysis | Eight weighted queries by mode, commodity and temperature control; every total reconciled back to the overall figures (see table below) | `sql/` |
| Statistics | Compared shipment distance for temperature-controlled vs other freight with survey-weighted medians, then repeated the comparison inside for-hire truck only (to remove mode mix) with a Mann-Whitney U test | `notebooks/05_statistics.ipynb` |
| Dashboard | One-page Power BI report built from the query 08 base table: KPI rail with a mode selector, four panels, a Value/Tons switch and a phone layout | `dashboard/` |

**A note on weights:** each PUMS record represents many real shipments. All totals are weighted, e.g. total value = Σ(`WGT_FACTOR` × `SHIPMT_VALUE`), following the method in the User's Guide. Tons are US short tons (2,000 lb).

### Cleaning decisions

| # | Issue | Decision | Why |
|---|---|---|---|
| 1 | Rare modes: truck+water, other single, other multiple (63 rows) | Grouped as "Other" | Too few rows to support any mode-level conclusion |
| 2 | Unknown mode, code 30 (21,052 rows, 3.7% of rows) | Kept as "Unknown" | Dropping would understate total freight and could distort mode shares; mode results are therefore lower bounds |
| 3 | One rail cereal-grain shipment at ~$36/ton, about 6–7× below comparable grain rows | Kept and flagged (`FLAG_SUSPECT`) | No evidence of error; deleting data because it looks odd is not defensible |
| 4 | Aggregated commodity code 10-14 (60 rows) | Kept, labelled "Aggregate of SCTG codes 10-14" | Preserves complete totals; no fully suppressed commodity codes (00) in the Indy data |

### SQL queries

| Query | Question it answers |
|---|---|
| `01_freight_by_mode.sql` | How much freight (value, tons, shipments) leaves Indy by each mode? |
| `02_forhire_top_commodities.sql` | Which commodities do for-hire trucks carry, ranked by value and by tons? |
| `03_temp_control_share.sql` | What share of freight needs temperature control, and what is it worth per ton and per shipment? |
| `04_temp_by_mode_commodity.sql` | Which mode × commodity segments make up temperature-controlled freight? |
| `05_temp_by_mode.sql` | Which modes carry temperature-controlled freight? |
| `06_temp_by_commodity.sql` | Which commodities make up temperature-controlled freight? |
| `07_value_per_ton_commodity_temp.sql` | Within the same commodity, is temperature-controlled freight worth more per ton? |
| `08_base_mode_commodity_temp.sql` | Base table (mode × commodity × temperature flag) for the Power BI dashboard |

Each query was checked against the overall totals ($175,468M and 94,623k tons; $17,488.96M temperature-controlled) before being used.

---

## 4. Key findings

The full list, with the query or notebook behind every number, is in [`docs/findings.md`](docs/findings.md).

- **For-hire trucking is the largest market by value and weight.** It carries 46.01% of outbound value and 41.37% of tons, though only 12.09% of shipments. Parcel/courier leads by shipment count (65.33%) but carries just 1.44% of tons.
- **Temperature-controlled freight is a real but smaller segment:** 9.97% of value ($17.5B) and 7.35% of tons.
- **For-hire trucks already move 42.8% of that temperature-controlled value**, mostly prepared foodstuffs. Company-owned trucks move a similar share but in about five times as many, smaller shipments.
- **Temperature control does not by itself make freight more valuable.** Within the same commodity, value per ton is about the same with or without it (prepared foodstuffs: 0.97×). The overall gap comes from which commodities need it.
- **Pharma is high-value but mostly a parcel business.** Most temperature-controlled pharma moves by parcel/courier, and pharma is not among the top 10 for-hire truck commodities.
- **Temperature-controlled freight does not travel farther, and inside for-hire it isn't reliably shorter either.** Across all modes its weighted median distance is 132 mi vs 338 mi, but that gap is mostly mode mix: local company-owned delivery dominates the temperature-controlled sample. Inside for-hire truck, the weighted medians are 244 vs 320 mi; unweighted, the order flips (334.5 vs 247 mi), and a Mann-Whitney U test finds no evidence it is shorter (p = 1.0). Both are regional freight.

---

## 5. Recommendations

**1. Core: invest in for-hire regional trucking.**
For-hire truck is the largest mode Indy businesses actually hire out: 46.01% of outbound value ($80,735.11M) and 41.37% of tons, on just 12.09% of shipments (Q1). The demand is concentrated: seven commodities rank top 10 by both value and tons, led by vehicles and parts, base metals and food, and together make up $42,812.39M, about 53% of for-hire value (Q2). The typical for-hire shipment travels about 320 miles (weighted median, stats notebook), so a regional, one-day-drive network fits the market. Company-owned trucks and customer pick-up are shippers' own fleets, so they are not the target.

**2. Add-on: refrigerated (reefer) capacity aimed at food.**
Temperature-controlled freight is 9.97% of outbound value ($17,488.96M) (Q3). Prepared foodstuffs make up 34.32% of it (Q6), and the largest single slice is for-hire × food: $3,902.10M across ~242,140 shipments, about $16,100 per shipment, or 22.31% of all temperature-controlled value (Q4). Inside for-hire, refrigerated and dry freight both move regional distances (weighted medians 244 vs 320 mi), so reefers can share the core network rather than needing a separate long-haul operation (stats notebook).

*These recommendations show where demand is. They are not a full business case: see Limitations (no rates, costs or competitors).*

---

## 6. Dashboard

![Power BI dashboard](images/dashboard.png)

**File:** [`dashboard/indy_freight.pbix`](dashboard/indy_freight.pbix) (open with the free Power BI Desktop for Windows). Data comes from `results/08_base.csv`, the output of `08_base_mode_commodity_temp.sql`.

**What's on the page**

| Area | What it shows | Ties to |
|---|---|---|
| Side rail | KPI cards: $175.47B outbound value, 94.62M tons, 449.83M estimated shipments, 9.97% temperature-controlled value. Below them, a mode selector that filters the KPIs and highlights the chosen mode in the panels (default: For-hire truck) | Q1, Q3 |
| Panel 1 | Share of outbound freight by mode, with a **Value / Tons** switch and a title that updates with it (for-hire: 46.01% of value, 41.37% of tons) | Q1 |
| Panel 2 | Share of temperature-controlled value by mode (for-hire 42.80%, company-owned 41.72%) | Q5 |
| Panel 3 | Top for-hire commodities by value (vehicles and parts lead at $17,743.66M) | Q2 |
| Panel 4 | Temperature-controlled ÷ other value per ton, by commodity, against a 1× line. Prepared foodstuffs (0.97×) is highlighted as the reefer target | Q7 |

**Design choices**

- Built with native Power BI visuals only (no third-party add-ins), so the file opens anywhere.
- One accent colour: blue marks the selected mode or the commodity the recommendation is about; everything else is grey.
- Each table row is an icon, label and rounded bar drawn by a DAX measure that returns an SVG image, so all four panels share one style.
- Shares are calculated against the full total (`ALL`), so selecting a mode highlights it without changing the other percentages.
- A separate mobile layout stacks the rail and panels for phone viewing.

Every number on the dashboard was checked against the matching SQL query output before publishing.

### What the dashboard shows

1. **For-hire truck leads on both value and weight.** Switching panel 1 from Value to Tons keeps for-hire on top (46.01% → 41.37%). No other mode leads on both.
2. **The Tons view shows where the heavy, cheap freight is.** Customer pick-up jumps from 5.18% of value to 25.14% of tons, and truck+rail from 9.22% to 13.85%. Parcel goes the other way: 21.72% of value but 1.44% of tons.
3. **Rail and air are small.** Selecting Rail on the side rail drops outbound value to $2.14B (1.22% of the total). Air is 0.18% of value, because express packages are coded as parcel.
4. **Refrigerated freight is split almost evenly between hired and own trucks.** In panel 2, for-hire trucks carry 42.80% of temperature-controlled value and company-owned trucks 41.72%.
5. **For-hire demand leans on a few industries.** In panel 3, vehicles and parts ($17,743.66M) are about twice the next commodity, electronics ($8,539.8M), and make up 22.0% of for-hire value.
6. **Temperature control doesn't make freight worth more.** In panel 4, prepared foodstuffs sit at 0.97×, right on the 1× line. The commodities far above it (up to 4.92×) are small niches.

### Suggestions

- **Invest in trucks, not rail or air.** For-hire regional trucking is the market (see §5). Rail and air together are under 1.5% of outbound value.
- **Win automotive shippers first, then diversify.** Vehicles and parts are the anchor customers. Base metals, food, machinery and electronics spread the risk of depending on one industry.
- **Sell refrigerated capacity to food shippers, and pitch the company-owned fleets.** Company-owned trucks move nearly as much refrigerated value as for-hire. Some of those shippers may outsource if offered reliable reefer service. *(This is an inference: the data shows the volume, not the shippers' willingness to switch.)*
- **Price reefer service on the cost of keeping goods cold, not on cargo value.** Panel 4 shows refrigerated food is worth about the same per ton as other food, so the premium has to come from the service.
- **Leave pharma to parcel partners.** Most temperature-controlled pharma moves by parcel, so it is a courier market, not a trucking one.
- **Keep truck+rail on the watch list.** It carries 13.85% of tons, which makes it a later option for heavy, long-distance loads, not a first investment.

---

## 7. Limitations

- **Demand only.** The data shows what ships, not shipping costs, rates, competitors or capacity. Recommendations reflect where demand is, not a full investment business case.
- **Value of goods, not revenue.** `SHIPMT_VALUE` is what the cargo is worth, not what a carrier is paid to move it.
- **Single year, no seasonality.** The 2022 PUMS has no month or quarter field.
- **Privacy protections.** Census added noise to shipment value and weight, capped values at $30,000,000, and collapsed some origins and commodities to protect respondents. PUMS-based totals may differ from official published CFS estimates.
- **Sample, not census.** The PUMS is a sample of usable shipments, so results depend on correct use of `WGT_FACTOR`.
- **Unweighted significance test.** The Mann-Whitney U test ignores survey weights, so it describes the sample, not the population; weighted medians carry the business numbers.
- **Mode coding.** Express packages are coded as "Parcel, USPS or courier", not "Air", and freight passing *through* the Indianapolis FedEx hub is not Indy-origin, so air's share reflects dedicated air freight booked by Indy businesses only.
- **Origin-based.** Only shipments that *start* at Indy establishments are covered, not freight passing through.
- **Unknown mode kept.** 21,052 sampled shipments (3.7% of rows, 0.95% of value) have no recorded mode. They stay in the totals, so mode shares are slight lower bounds.
- **Small commodities hidden in the ratio view.** The value-per-ton comparison (Q7, dashboard panel 4) only shows commodities with at least $50M of both temperature-controlled and other freight, so ratios aren't driven by a handful of shipments.

### What I'd do next

- Add carrier rates and operating costs per mile to turn demand into a revenue and margin estimate.
- Look at destinations (which states and metros Indy freight goes to) to plan specific lanes and terminal locations.
- Compare with the 2017 CFS to see which segments are growing.

---

## 8. How to reproduce

1. Download [`cfs_2022_pums.zip`](https://www2.census.gov/programs-surveys/cfs/datasets/2022/cfs_2022_pums.zip) and the [data dictionary](https://www2.census.gov/programs-surveys/cfs/datasets/2022/cfs_2022_pums_data_dictionary.xlsx) into `data/raw/`.
2. Create the environment: `python -m venv .venv`, activate it, then `pip install -r requirements.txt`.
3. Create a MySQL database named `indy_freight`.
4. Run the notebooks in order (`01_` → `04_`), then the queries in `sql/`.
5. Export the output of `08_base_mode_commodity_temp.sql` to `results/08_base.csv`, then run `notebooks/05_statistics.ipynb`.
6. Open `dashboard/indy_freight.pbix` in Power BI Desktop. If your CSV path is different, update it under **Transform data → Data source settings**, then **Refresh**.

---

## 9. Repository structure

```
├── data/
│   ├── raw/            # downloaded files (git-ignored)
│   └── processed/      # Indy subset & cleaned data (git-ignored if large)
├── notebooks/          # numbered Jupyter notebooks
├── sql/                # commented SQL queries (01–08)
├── docs/               # findings log: every claim with its number and source query
├── results/            # exported query outputs (e.g. Power BI base table)
├── dashboard/          # Power BI .pbix file
├── images/             # charts and dashboard screenshots for this README
├── requirements.txt
└── README.md
```

---

## About

Built by Shikhar as a portfolio project during a Master's in Data Science & AI.
