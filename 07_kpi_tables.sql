USE phh_analytics_dev;

DROP TABLE IF EXISTS kpi_overview;

CREATE TABLE kpi_overview AS
SELECT
  (SELECT MIN(invoice_dt) FROM fact_invoices) AS min_dt,
  (SELECT MAX(invoice_dt) FROM fact_invoices) AS max_dt,
  COUNT(DISTINCT invoice_no) AS total_orders,
  COUNT(DISTINCT customer_id) AS total_customers,
  SUM(invoice_revenue) AS total_revenue,
  AVG(invoice_revenue) AS avg_order_value,
  (
    SELECT ROUND(100 * SUM(total_orders >= 2) / COUNT(*), 2)
    FROM dim_customer_rfm
  ) AS repeat_customer_rate_pct
FROM fact_invoices;