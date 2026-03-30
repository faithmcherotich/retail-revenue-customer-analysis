USE phh_analytics_dev;

DROP TABLE IF EXISTS online_retail_clean;

CREATE TABLE online_retail_clean (
  invoice_no   VARCHAR(20),
  stock_code   VARCHAR(50),
  description  VARCHAR(255),
  quantity     INT,
  invoice_dt   DATETIME,
  unit_price   DECIMAL(10,2),
  customer_id  INT NULL,
  country      VARCHAR(100),
  is_cancelled TINYINT(1),
  line_total   DECIMAL(12,2),

  INDEX idx_invoice_dt (invoice_dt),
  INDEX idx_customer_id (customer_id),
  INDEX idx_invoice_no (invoice_no),
  INDEX idx_stock_code (stock_code),
  INDEX idx_country (country)
);

INSERT INTO online_retail_clean (
  invoice_no,
  stock_code,
  description,
  quantity,
  invoice_dt,
  unit_price,
  customer_id,
  country,
  is_cancelled,
  line_total
)
SELECT
  TRIM(InvoiceNo) AS invoice_no,
  TRIM(StockCode) AS stock_code,
  NULLIF(TRIM(Description), '') AS description,
  CAST(NULLIF(TRIM(Quantity), '') AS SIGNED) AS quantity,
  STR_TO_DATE(TRIM(InvoiceDate), '%m/%d/%Y %H:%i') AS invoice_dt,
  CAST(NULLIF(TRIM(UnitPrice), '') AS DECIMAL(10,2)) AS unit_price,
  CAST(NULLIF(TRIM(CustomerID), '') AS UNSIGNED) AS customer_id,
  TRIM(Country) AS country,
  CASE WHEN TRIM(InvoiceNo) LIKE 'C%' THEN 1 ELSE 0 END AS is_cancelled,
  CAST(NULLIF(TRIM(Quantity), '') AS SIGNED) * CAST(NULLIF(TRIM(UnitPrice), '') AS DECIMAL(10,2)) AS line_total
FROM online_retail_raw;