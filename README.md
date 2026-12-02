# Customer Retention Intelligence Dashboard: OTT Subscription Platform

**Python · SQL (SQLite) · Pandas · NumPy · Matplotlib · Seaborn · Jupyter**

### ▶ [Open the interactive dashboard](https://vamshi-mudavath.github.io/customer-churn-analysis/): filter by plan, contract and channel, and every KPI updates live

![KPI dashboard](images/kpi_dashboard.png)

---

## Contents
[Problem statement](#problem-statement) · [Objectives](#objectives) · [Dataset](#dataset) · [What I did](#what-i-did-step-by-step) · [Dashboard](#dashboard) · [Key findings](#key-findings) · [Recommendations](#recommendations) · [Project summary](#project-summary) · [Repository structure](#repository-structure) · [How to run](#how-to-run)

---

## Problem statement
An OTT (video streaming) subscription business is losing customers. Each cancelled subscription is lost monthly revenue, and winning a new customer costs far more than keeping an existing one. Management needs to know:

1. **How big is the churn problem?** That means the churn rate, the revenue lost and the lifetime value lost.
2. **Who churns?** Which plans, contracts, acquisition channels, age groups and locations churn most.
3. **Why do they churn?** This covers cancellation reasons and the role of customer support.
4. **What should we do now?** Which active customers are at risk, and which actions would reduce churn.

## Objectives
- Connect Python to a SQL database and bring three related tables into Pandas.
- Clean the data and document every data-quality issue.
- Engineer analysis features: churn flag, tenure, customer age and support history.
- Calculate business KPIs and break churn down by every customer attribute.
- Visualise the results with Matplotlib and Seaborn, pivot tables and SQL queries.
- Present the results as a dashboard and as written, actionable recommendations.

## Dataset
Synthetic subscription data for **21 customers** in three related tables, provided as a SQLite database and an Excel workbook (`data/raw/`).

| Table | Rows | Key columns |
|---|---|---|
| `db_customer` | 21 | customerid, name, country, state, gender, date of birth |
| `db_subscription` | 21 | plan type, contract type, acquisition channel, start / renewal / cancellation dates, cancellation reason, monthly charges, CLTV, churn score |
| `db_support` | 9 | complaint date, escalation (Y/N), CSAT score |

**Churn definition:** a customer has churned if a cancellation date is recorded.

## What I did (step by step)
| # | Step | What was done | Where |
|---|---|---|---|
| 1 | **Project setup** | Python environment with Pandas, NumPy, Matplotlib, Seaborn and `sqlite3`; paths and chart style in one place. | Notebook §0 |
| 2 | **Import SQL data** | Listed the tables with `sqlite_master` and read each one into a DataFrame. The database is rebuilt from Excel automatically if it's missing. | §1 |
| 3 | **Data-quality audit** | Profiled types, missing values and duplicates. Found mixed gender labels, missing countries, a misspelt channel (*Refferal*), multiple tickets per customer, two price outliers and four overdue renewals. | §2 |
| 4 | **Data cleaning** | Standardised labels, inferred missing countries from state, converted dates and dropped empty columns. | §3 |
| 5 | **Feature engineering** | Churn flag, tenure in months, age and age group, and a per-customer support summary (tickets, any escalation, average and lowest CSAT). The summary uses all tickets, so no escalation is lost. | §3–4 |
| 6 | **Merge** | One analysis-ready row per customer, with validated one-to-one joins. Exported to `data/processed/churn_clean.csv`. | §4 |
| 7 | **KPIs** | Churn rate, revenue and CLTV lost, ARPU, tenure and escalation rate. | §5 |
| 8 | **Data analysis and visualisation** | Churn by contract, plan, acquisition channel, age, support contact, state and cancellation reason (Matplotlib and Seaborn); CSAT vs churn; cancellations over time; correlation heatmap. | §6 |
| 9 | **Churn-score validation** | Precision, recall and AUC of the dataset's `churn_score`. | §7 |
| 10 | **Pivot tables** | Churn % by plan × contract, and revenue by channel × status. | §8 |
| 11 | **SQL on the cleaned data** | Business questions answered with SQL on an in-memory SQLite copy, plus 10 standalone KPI queries in `sql/churn_kpis.sql`. | §9 |
| 12 | **Dashboard** | A static KPI dashboard (`images/kpi_dashboard.png`) and an interactive HTML dashboard with filters (`docs/index.html`). | §10 |
| 13 | **Retention watchlist** | Active customers ranked by churn score, with overdue renewals flagged. | §11 |
| 14 | **Insights and recommendations** | Written conclusions for the business. | §12 |

## Dashboard
**[Live interactive dashboard](https://vamshi-mudavath.github.io/customer-churn-analysis/)**
- **KPI cards:** churn rate, monthly revenue lost, CLTV lost, tenure.
- **Driver charts:** churn % by contract, plan, channel, support contact and age, plus revenue lost by cancellation reason.
- **Retention watchlist** of at-risk active customers.
- **Slicers** for plan, contract and channel, which recalculate everything live.

The dashboard is generated from `data/processed/churn_clean.csv` by `src/build_dashboard.py`.

## Key findings
All numbers come from the executed notebook and are reproduced by `sql/churn_kpis.sql`.

| Metric | Result |
|---|---|
| Churn rate | **28.6%** (6 of 21 customers) |
| Monthly revenue lost | **73.94 of 395.79 (18.7%)** |
| CLTV of churned customers | **2,047** |
| Churn: monthly vs annual contracts | **55.6% vs 8.3%** |
| Churn: Basic / Standard / Premium plans | **60.0% / 22.2% / 14.3%** |
| Churn: Referral / Paid / Organic sign-ups | **83.3% / 16.7% / 0.0%** |
| Churn: contacted support vs not | **85.7% vs 0.0%** |
| Average CSAT of ticket raisers: churned vs active | **31.7 vs 90.0** |
| Average tenure: churned vs active | **25.4 vs 43.1 months** |

![Support experience vs churn](images/support_vs_churn.png)

1. **Contract type is the biggest lever.** 5 of the 6 churned customers were on monthly contracts. Basic plans on monthly contracts churned at 75%.
2. **Referral sign-ups churn the most** (83.3%). Referral customers brought in 74.94 of monthly revenue, and 60.95 of it has already churned. One cancellation reason is *Forgot to cancel trial*.
3. **A support ticket is the strongest early warning.** All 6 churned customers had raised a ticket, and all 5 customers who escalated a ticket churned.
4. **Switched to competitor** is the reason costing the most revenue (25.98 per month).
5. **Meghalaya and Karnataka** lost the most revenue to churn (21.98 and 20.98 per month).
6. The dataset's `churn_score` separates churned and active customers **perfectly at 70** (precision, recall and AUC all 1.00). That is useful for a watchlist, but suspicious, so it should be checked for data leakage before being used to predict churn.

![Churn drivers](images/churn_drivers.png)

## Recommendations
1. **Move monthly customers to annual plans** with a discount or bonus month, starting with the 4 medium-risk active customers on the watchlist.
2. **Make every escalated ticket a retention trigger:** follow up within 48 hours and re-survey CSAT.
3. **Review the referral and trial flow**, for example reminders before a trial ends, to reduce low-intent sign-ups.
4. **Track competitor and price-related cancellations** monthly to measure whether product changes help.
5. **Fix the data issues** with the data owner: two pricing outliers and four active customers with renewal dates already in the past.

## Project summary
Starting from three raw SQL tables, I built a clean, reproducible pipeline in Python that measures churn (28.6%) and its cost (18.7% of monthly revenue). It shows that churn is concentrated in **monthly contracts, referral sign-ups and customers with bad support experiences**. The results are delivered as a notebook, SQL queries, a static dashboard, an interactive web dashboard and a retention watchlist, with concrete actions for the business.

**Skills shown:** SQL querying · data cleaning and validation · feature engineering · exploratory data analysis · KPI design · data visualisation · pivot tables · dashboarding · business storytelling.

> **Limitation:** 21 customers is a small sample, so the results show direction, not statistical significance. The pipeline runs unchanged on a larger export.

## Repository structure
```
customer-churn-analysis/
├── data/
│   ├── raw/                         # customer_churn.db (SQLite) + customer_churn_data_raw.xlsx
│   └── processed/churn_clean.csv    # cleaned, merged table (one row per customer)
├── notebooks/
│   └── churn_analysis.ipynb         # full analysis with outputs
├── sql/
│   └── churn_kpis.sql               # 10 KPI and driver queries
├── src/
│   ├── build_dashboard.py           # builds docs/index.html from the cleaned data
│   └── dashboard_template.html
├── docs/
│   └── index.html                   # interactive dashboard (GitHub Pages)
├── images/                          # charts and the KPI dashboard
├── requirements.txt
└── README.md
```

## How to run
```bash
git clone https://github.com/vamshi-mudavath/customer-churn-analysis.git
cd customer-churn-analysis
pip install -r requirements.txt

jupyter notebook notebooks/churn_analysis.ipynb    # run all cells
python src/build_dashboard.py                      # rebuild the interactive dashboard
sqlite3 data/raw/customer_churn.db < sql/churn_kpis.sql   # optional: run the SQL queries
```

## Acknowledgement
The dataset and the overall workflow (SQL import, cleaning, feature engineering, analysis, visualisation, pivot tables, SQL in Pandas and insights) follow Rishabh Mishra's YouTube tutorial *Complete Data Analytics Portfolio Project (Python + SQL)*. I extended it with:
- a data-quality audit,
- ticket-level support aggregation,
- acquisition-channel, age, CSAT and escalation analysis,
- churn-score validation,
- a retention watchlist,
- standalone SQL KPI queries,
- static and interactive dashboards.

---
**Vamshi Mudavath** · [LinkedIn](https://www.linkedin.com/in/vamshi-mudavath-) · [GitHub](https://github.com/vamshi-mudavath)
