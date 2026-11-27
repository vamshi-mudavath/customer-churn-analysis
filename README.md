# Customer Churn Analysis: OTT Subscription Platform

**Python · SQL (SQLite) · Pandas · Matplotlib · Seaborn**

An end-to-end data analytics project that takes raw, multi-table subscriber data for a streaming (OTT) service and turns it into churn KPIs, churn drivers, a retention watchlist and business recommendations.

![Churn drivers](images/churn_drivers.png)

---

## Table of contents
- [Problem statement](#problem-statement)
- [Objectives](#objectives)
- [Dataset](#dataset)
- [Tech stack](#tech-stack)
- [Methodology](#methodology)
- [Key findings](#key-findings)
- [Recommendations](#recommendations)
- [Repository structure](#repository-structure)
- [How to run](#how-to-run)
- [Limitations and next steps](#limitations-and-next-steps)
- [Acknowledgement](#acknowledgement)

---

## Problem statement
A subscription streaming service is losing customers. The business wants to know **who is leaving, why they leave, and how much revenue is at stake**, so the retention team can act before more customers cancel.

## Objectives
1. Connect Python to a SQLite database and load customer, subscription and support data.
2. Audit and clean the data (types, missing values, inconsistent labels, duplicates).
3. Engineer features: churn flag, tenure, customer age, support history.
4. Calculate business KPIs: churn rate, retention, ARPU, revenue and CLTV lost, escalation rate.
5. Identify churn drivers across contract, plan, acquisition channel, age, location and support experience.
6. Check whether the existing `churn_score` is reliable, and list at-risk active customers.
7. Translate the results into actionable recommendations.

## Dataset
Synthetic OTT subscription data with 21 customers, provided as an Excel workbook and an equivalent SQLite database (`data/raw/`).

| Table | Rows | Key columns |
|---|---|---|
| `db_customer` | 21 | customerid, name, country, state, gender, dob |
| `db_subscription` | 21 | plan_type, contract_type, subscription_type (acquisition channel), start / renewal / cancellation dates, cancellation_reason, monthly_charges, cltv, churn_score |
| `db_support` | 9 | complaint_date, escalations (Y/N), csat_score |

**Churn definition:** a customer has churned if `cancellation_date` is present.

## Tech stack
| Area | Tools |
|---|---|
| Data storage and querying | SQLite, SQL, `sqlite3` |
| Data wrangling | Pandas, NumPy |
| Visualisation | Matplotlib, Seaborn |
| Environment | Jupyter Notebook, Python 3 |

## Methodology
| Step | What was done | Where |
|---|---|---|
| 1. Load | Read every table from SQLite into Pandas. The database is rebuilt from Excel automatically if it is missing. | Notebook §1 |
| 2. Audit | Profiled data types, missing values and duplicates for each table, and listed every issue before fixing it. | Notebook §2 |
| 3. Clean | Standardised gender labels (Men→Male, Women→Female), inferred 3 missing countries from state, fixed the *Refferal* spelling, converted dates, dropped empty columns. | Notebook §3 |
| 4. Support aggregation | Summarised multiple tickets per customer (ticket count, any escalation, average and lowest CSAT) instead of keeping only the latest ticket, so no escalation is lost. | Notebook §3, SQL query 8 |
| 5. Merge | Joined into one row per customer, with validated one-to-one merges and a row-count check. Exported to `data/processed/churn_clean.csv`. | Notebook §4 |
| 6. KPIs | Churn rate, revenue and CLTV lost, ARPU, tenure (against a fixed snapshot date of 31 Mar 2025 for reproducibility) and escalation rate. | Notebook §5, SQL queries 2–3 |
| 7. Drivers | Churn rate and revenue lost by contract, plan, channel, age group, state, support contact and cancellation reason. | Notebook §6, SQL queries 4–10 |
| 8. Score check | Precision, recall and AUC of the existing `churn_score` at a threshold of 70, plus a correlation heatmap. | Notebook §7 |
| 9. Watchlist | Active customers ranked by churn score, and active customers with overdue renewal dates flagged. | Notebook §8 |

## Key findings
All numbers come from the executed notebook and are reproduced by `sql/churn_kpis.sql`.

| Metric | Result |
|---|---|
| Churn rate | **28.6%** (6 of 21 customers) |
| Monthly revenue lost to churn | **73.94 of 395.79 (18.7%)** |
| Customer lifetime value (CLTV) of churned customers | **2,047** |
| Churn: monthly vs annual contracts | **55.6% vs 8.3%** |
| Churn: Basic / Standard / Premium plans | **60.0% / 22.2% / 14.3%** |
| Churn: Referral / Paid / Organic sign-ups | **83.3% / 16.7% / 0.0%** |
| Churn: customers who contacted support vs not | **85.7% vs 0.0%** |
| Average CSAT of ticket raisers: churned vs active | **31.7 vs 90.0** |
| Average tenure: churned vs active | **25.4 vs 43.1 months** |

![Support experience vs churn](images/support_vs_churn.png)

**What this means**
- **Contract type is the biggest lever.** 5 of the 6 churned customers were on monthly contracts.
- **Referral sign-ups churn the most**, which suggests low-intent or trial-only users (one cancellation reason is *Forgot to cancel trial*).
- **A support ticket is the strongest early warning.** All 6 churned customers had raised a ticket, and all 5 customers with an escalated ticket churned.
- **The existing `churn_score` separates churned and active customers perfectly at 70** (precision, recall and AUC are all 1.00). That is useful for a watchlist, but suspiciously perfect, so it may have been calculated after customers left and should be validated before being used for prediction.
- *Switched to competitor* is the cancellation reason costing the most monthly revenue (25.98).

![Churn score check](images/churn_score_check.png)

## Recommendations
1. **Move monthly customers to annual plans** with a discount or bonus month, starting with the 4 medium-risk active customers on the watchlist.
2. **Treat every escalated ticket as a retention trigger:** follow up within 48 hours and re-survey CSAT.
3. **Review the referral and trial flow** (for example, reminders before a trial ends) to reduce low-intent sign-ups and "forgot to cancel" churn.
4. **Fix the data issues found** with the data owner: two pricing outliers (92.99 on a Premium plan and 16.99 on a Basic plan) and 4 active customers with renewal dates already in the past.

## Repository structure
```
customer-churn-analysis/
├── data/
│   ├── raw/
│   │   ├── customer_churn.db              # SQLite database (3 tables)
│   │   └── customer_churn_data_raw.xlsx   # same data as Excel (3 sheets)
│   └── processed/
│       └── churn_clean.csv                # cleaned, merged table (one row per customer)
├── notebooks/
│   └── churn_analysis.ipynb               # full analysis with outputs
├── sql/
│   └── churn_kpis.sql                     # KPI and driver queries in SQL
├── images/                                # charts generated by the notebook
├── requirements.txt
├── .gitignore
└── README.md
```

## How to run
```bash
# 1. Clone the repository
git clone https://github.com/vamshi-mudavath/customer-churn-analysis.git
cd customer-churn-analysis

# 2. (Optional) create a virtual environment
python -m venv venv
venv\Scripts\activate          # Windows
# source venv/bin/activate     # macOS / Linux

# 3. Install dependencies
pip install -r requirements.txt

# 4. Open the notebook and run all cells
jupyter notebook notebooks/churn_analysis.ipynb
```
To run the SQL queries on their own:
```bash
sqlite3 data/raw/customer_churn.db < sql/churn_kpis.sql
```

## Limitations and next steps
- **Small sample (21 customers).** The percentages show direction, not statistically significant effects. The same pipeline runs unchanged on a larger export.
- The `churn_score` should be checked for data leakage before being used as a predictive feature.
- **Next steps:** build an interactive dashboard (for example in Power BI) on `churn_clean.csv`, and train a churn-prediction model once more data is available.

## Acknowledgement
The dataset and the initial cleaning steps come from Rishabh Mishra's churn analysis tutorial on YouTube. I extended it with:
- a data-quality audit,
- ticket-level support aggregation,
- acquisition-channel, age, CSAT and escalation analysis,
- validation of the churn score,
- a retention watchlist,
- SQL versions of the KPIs,
- business recommendations.

---
**Vamshi Mudavath** · [LinkedIn](https://www.linkedin.com/in/vamshi-mudavath-225277447) · [GitHub](https://github.com/vamshi-mudavath)
