-- ============================================================================
-- Customer Segmentation and RFM Analysis - MySQL Implementation
-- Dataset: UCI Online Retail (Cleaned)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS retail_analytics;
USE retail_analytics;

DROP TABLE IF EXISTS online_retail;
CREATE TABLE online_retail (
    InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description VARCHAR(255),
    Quantity INT,
    InvoiceDate DATETIME,
    UnitPrice DECIMAL(10, 2),
    CustomerID INT,
    CustomerName VARCHAR(150),
    Country VARCHAR(60),
    Revenue DECIMAL(12, 2),
    DealSize VARCHAR(20),
    Year INT,
    Month VARCHAR(10),
    MonthNum INT
);

-- Load cleaned CSV (update file path if needed)
-- LOAD DATA INFILE '/path/to/online_retail_cleaned.csv'
-- INTO TABLE online_retail
-- FIELDS TERMINATED BY ',' ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS;

-- 1. Total unique customers
SELECT COUNT(DISTINCT CustomerID) AS total_unique_customers
FROM online_retail;

-- 2. Total sales value
SELECT ROUND(SUM(Quantity * UnitPrice), 2) AS total_sales_value
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%';

-- 3. Customer purchase frequency
SELECT CustomerID,
       CustomerName,
       COUNT(DISTINCT InvoiceNo) AS purchase_frequency,
       COUNT(InvoiceNo) AS order_line_frequency
FROM online_retail
WHERE Quantity > 0
  AND InvoiceNo NOT LIKE 'C%'
  AND CustomerID IS NOT NULL
GROUP BY CustomerID, CustomerName
ORDER BY purchase_frequency DESC;

-- 4. Customer monetary value
SELECT CustomerID,
       CustomerName,
       ROUND(SUM(Quantity * UnitPrice), 2) AS monetary_value
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
  AND CustomerID IS NOT NULL
GROUP BY CustomerID, CustomerName
ORDER BY monetary_value DESC;

-- 5. RFM Customer-Level Summary
SET @snapshot_date = (
    SELECT DATE_ADD(MAX(InvoiceDate), INTERVAL 1 DAY)
    FROM online_retail
);

SELECT
    CustomerID,
    CustomerName,
    Country,
    DATEDIFF(@snapshot_date, MAX(InvoiceDate)) AS Recency,
    COUNT(DISTINCT InvoiceNo) AS Frequency,
    COUNT(InvoiceNo) AS OrderLineCount,
    SUM(Quantity) AS TotalProductsSold,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Monetary
FROM online_retail
WHERE CustomerID IS NOT NULL
  AND Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY CustomerID, CustomerName, Country
ORDER BY Monetary DESC;

-- 6. RFM Quintile Scoring & Customer Segmentation View (MySQL 8.0+)
CREATE OR REPLACE VIEW vw_rfm_customer_segments AS
WITH rfm_base AS (
    SELECT
        CustomerID,
        CustomerName,
        Country,
        DATEDIFF((SELECT DATE_ADD(MAX(InvoiceDate), INTERVAL 1 DAY) FROM online_retail), MAX(InvoiceDate)) AS Recency,
        COUNT(DISTINCT InvoiceNo) AS Frequency,
        COUNT(InvoiceNo) AS OrderLineCount,
        SUM(Quantity) AS TotalItems,
        ROUND(SUM(Quantity * UnitPrice), 2) AS Monetary
    FROM online_retail
    WHERE CustomerID IS NOT NULL
      AND Quantity > 0
      AND UnitPrice > 0
      AND InvoiceNo NOT LIKE 'C%'
    GROUP BY CustomerID, CustomerName, Country
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score
    FROM rfm_base
)
SELECT *,
    CONCAT(R_Score, F_Score, M_Score) AS RFM_Score,
    CASE
        WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4 THEN 'Best Customers'
        WHEN R_Score <= 2 AND (F_Score >= 3 OR M_Score >= 4) THEN 'Slipping away but spends good'
        WHEN R_Score >= 3 AND F_Score >= 3 AND M_Score <= 3 THEN 'Regular but spend less'
        WHEN R_Score >= 4 AND F_Score <= 3 THEN 'Good Customers'
        ELSE 'Lost or New Customers'
    END AS Customer_Segment
FROM rfm_scores;

SELECT * FROM vw_rfm_customer_segments ORDER BY Monetary DESC;
