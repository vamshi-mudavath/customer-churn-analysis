-- =============================================================
-- Customer Churn Analysis: SQL queries
-- Database : data/raw/customer_churn.db (SQLite)
-- Tables   : db_customer, db_subscription, db_support
-- These queries reproduce the headline KPIs from the notebook
-- directly in SQL. Run them with any SQLite client, e.g.
--   sqlite3 data/raw/customer_churn.db < sql/churn_kpis.sql
-- =============================================================

-- 1. List the tables in the database
SELECT name FROM sqlite_master WHERE type = 'table';

-- 2. Overall churn: a customer has churned if a cancellation date exists
SELECT
    COUNT(*)                                                       AS customers,
    SUM(CASE WHEN cancellation_date IS NOT NULL THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cancellation_date IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 1) AS churn_rate_pct
FROM db_subscription;

-- 3. Monthly revenue and CLTV lost to churn
SELECT
    ROUND(SUM(monthly_charges), 2)                                                  AS total_monthly_revenue,
    ROUND(SUM(CASE WHEN cancellation_date IS NOT NULL THEN monthly_charges END), 2) AS monthly_revenue_lost,
    ROUND(100.0 * SUM(CASE WHEN cancellation_date IS NOT NULL THEN monthly_charges END)
          / SUM(monthly_charges), 1)                                                AS pct_revenue_lost,
    SUM(CASE WHEN cancellation_date IS NOT NULL THEN cltv END)                      AS cltv_lost
FROM db_subscription;

-- 4. Churn rate by contract type
SELECT contract_type,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(CASE WHEN cancellation_date IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 1) AS churn_rate_pct
FROM db_subscription
GROUP BY contract_type
ORDER BY churn_rate_pct DESC;

-- 5. Churn rate by plan type
SELECT plan_type,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(CASE WHEN cancellation_date IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 1) AS churn_rate_pct
FROM db_subscription
GROUP BY plan_type
ORDER BY churn_rate_pct DESC;

-- 6. Churn rate by acquisition channel (fixes the 'Refferal' spelling)
SELECT REPLACE(subscription_type, 'Refferal', 'Referral') AS acquisition_channel,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(CASE WHEN cancellation_date IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 1) AS churn_rate_pct
FROM db_subscription
GROUP BY acquisition_channel
ORDER BY churn_rate_pct DESC;

-- 7. Churn by state, with revenue and customer counts
SELECT c.state,
       COUNT(*) AS customers,
       SUM(CASE WHEN s.cancellation_date IS NOT NULL THEN 1 ELSE 0 END) AS churned,
       ROUND(SUM(s.monthly_charges), 2) AS monthly_revenue
FROM db_subscription s
LEFT JOIN db_customer c ON c.customerid = s.customerid
GROUP BY c.state
ORDER BY churned DESC, customers DESC;

-- 8. Support summary per customer (all tickets kept, not just the latest)
SELECT customerid,
       COUNT(*)                                          AS tickets,
       MAX(CASE WHEN escalations = 'Y' THEN 1 ELSE 0 END) AS escalated,
       AVG(csat_score)                                   AS avg_csat
FROM db_support
GROUP BY customerid;

-- 9. Churn rate for customers who did / did not contact support
WITH support AS (
    SELECT customerid, MAX(CASE WHEN escalations = 'Y' THEN 1 ELSE 0 END) AS escalated
    FROM db_support GROUP BY customerid
)
SELECT CASE WHEN sp.customerid IS NULL THEN 'No contact' ELSE 'Contacted support' END AS support_group,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(CASE WHEN s.cancellation_date IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 1) AS churn_rate_pct
FROM db_subscription s
LEFT JOIN support sp ON sp.customerid = s.customerid
GROUP BY support_group;

-- 10. Monthly revenue lost by cancellation reason
SELECT cancellation_reason,
       COUNT(*) AS customers,
       ROUND(SUM(monthly_charges), 2) AS monthly_revenue_lost
FROM db_subscription
WHERE cancellation_date IS NOT NULL
GROUP BY cancellation_reason
ORDER BY monthly_revenue_lost DESC;
