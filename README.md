# Where Should Indy Invest? Outbound Freight Analysis for Indianapolis (2022)

> **Status:** 🚧 In progress (December 2026). Sections marked *TBD* get filled in as the analysis is completed.

**Tools:** Python (pandas, NumPy, SciPy) · SQL (MySQL) · Power BI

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
| **Subset used** | Shipments originating in the Indianapolis-Carmel-Muncie CFS Area (`ORIG_CFS_AREA = 18-294`): *TBD rows* |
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
| Load & filter | *TBD* | `notebooks/01_load_and_filter.ipynb` |
| Profile | *TBD* | `notebooks/02_profiling.ipynb` |
| Clean | *TBD* | `notebooks/03_cleaning.ipynb` |
| SQL analysis | *TBD* | `sql/` |
| Statistics | *TBD* | `notebooks/04_statistics.ipynb` |
| Dashboard | *TBD* | `dashboard/` |

**A note on weights:** each PUMS record represents many real shipments. All totals are weighted, e.g. total value = Σ(`WGT_FACTOR` × `SHIPMT_VALUE`), following the method in the User's Guide.

---

## 4. Key findings

*TBD. Every number here will link to the query or notebook cell that produced it.*

---

## 5. Recommendations

*TBD*

---

## 6. Dashboard

*TBD (screenshot + link to `.pbix`)*

---

## 7. Limitations

- **Demand only.** The data shows what ships, not shipping costs, rates, competitors or capacity. Recommendations reflect where demand is, not a full investment business case.
- **Single year, no seasonality.** The 2022 PUMS has no month or quarter field.
- **Privacy protections.** Census added noise to shipment value and weight, capped values at $30,000,000, and collapsed some origins and commodities to protect respondents. PUMS-based totals may differ from official published CFS estimates.
- **Sample, not census.** The PUMS is a sample of usable shipments, so results depend on correct use of `WGT_FACTOR`.
- **Origin-based.** Only shipments that *start* at Indy establishments are covered, not freight passing through.
- *Additional limitations found during cleaning: TBD*

---

## 8. How to reproduce

1. Download [`cfs_2022_pums.zip`](https://www2.census.gov/programs-surveys/cfs/datasets/2022/cfs_2022_pums.zip) and the [data dictionary](https://www2.census.gov/programs-surveys/cfs/datasets/2022/cfs_2022_pums_data_dictionary.xlsx) into `data/raw/`.
2. Create the environment: `python -m venv .venv`, activate it, then `pip install -r requirements.txt`.
3. Run the notebooks in order (`01_` → `04_`).

---

## 9. Repository structure

```
├── data/
│   ├── raw/            # downloaded files (git-ignored)
│   └── processed/      # Indy subset & cleaned data (git-ignored if large)
├── notebooks/          # numbered Jupyter notebooks
├── sql/                # commented SQL queries
├── dashboard/          # Power BI .pbix file
├── images/             # charts and dashboard screenshots for this README
├── requirements.txt
└── README.md
```

---

## About

Built by Shikhar as a portfolio project during a Master's in Data Science & AI.
