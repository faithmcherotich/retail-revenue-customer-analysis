USE phh_analytics_dev;

DROP TABLE IF EXISTS customer_cohorts;

CREATE TABLE customer_cohorts AS
SELECT
  customer_id,
  DATE_FORMAT(MIN(invoice_dt), '%Y-%m-01') AS cohort_month
FROM fact_invoices
GROUP BY customer_id;

CREATE INDEX idx_cohort_month
  ON customer_cohorts (cohort_month);

DROP TABLE IF EXISTS customer_monthly_activity;

CREATE TABLE customer_monthly_activity AS
SELECT
  customer_id,
  DATE_FORMAT(invoice_dt, '%Y-%m-01') AS activity_month,
  COUNT(DISTINCT invoice_no) AS orders,
  SUM(invoice_revenue) AS revenue
FROM fact_invoices
GROUP BY customer_id, DATE_FORMAT(invoice_dt, '%Y-%m-01');

CREATE INDEX idx_activity_month
  ON customer_monthly_activity (activity_month);

CREATE INDEX idx_activity_customer
  ON customer_monthly_activity (customer_id);

DROP TABLE IF EXISTS cohort_retention;

CREATE TABLE cohort_retention AS
SELECT
  c.cohort_month,
  a.activity_month,
  PERIOD_DIFF(
    EXTRACT(YEAR_MONTH FROM a.activity_month),
    EXTRACT(YEAR_MONTH FROM c.cohort_month)
  ) AS month_number,
  COUNT(DISTINCT a.customer_id) AS active_customers,
  SUM(a.revenue) AS revenue
FROM customer_cohorts c
JOIN customer_monthly_activity a
  ON a.customer_id = c.customer_id
GROUP BY c.cohort_month, a.activity_month;

CREATE INDEX idx_retention_cohort
  ON cohort_retention (cohort_month);

CREATE INDEX idx_retention_monthnum
  ON cohort_retention (month_number);

DROP VIEW IF EXISTS vw_cohort_retention_rates;

CREATE VIEW vw_cohort_retention_rates AS
SELECT
  r.cohort_month,
  r.activity_month,
  r.month_number,
  r.active_customers,
  cs.cohort_size,
  ROUND(100 * r.active_customers / cs.cohort_size, 2) AS retention_pct,
  r.revenue
FROM cohort_retention r
JOIN (
  SELECT cohort_month, COUNT(*) AS cohort_size
  FROM customer_cohorts
  GROUP BY cohort_month
) cs
  ON cs.cohort_month = r.cohort_month;