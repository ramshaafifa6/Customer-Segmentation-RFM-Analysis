# Power BI Dashboard Build & DAX Guide

This guide reproduces the exact **Recency, Frequency, and Monetary (RFM) Report** layout shown in `images/rfm_dashboard_preview.png`.

## 1. Data Model Setup
1. Open **Power BI Desktop** -> **Get Data** -> **Text/CSV**.
2. Import `data/online_retail_cleaned.csv` and `data/rfm_customer_segments.csv`.
3. In **Model View**, link `online_retail_cleaned[CustomerID]` (Many) to `rfm_customer_segments[CustomerID]` (One) with single-direction filtering from `rfm_customer_segments` to `online_retail_cleaned`.

## 2. Core DAX Measures
Create a `_Measures` table and add:

```dax
Total Sales = SUM(online_retail_cleaned[Revenue])

Total Customers = DISTINCTCOUNT(online_retail_cleaned[CustomerID])

Total Orders = DISTINCTCOUNT(online_retail_cleaned[InvoiceNo])

Total Products Sold = SUM(online_retail_cleaned[Quantity])

Frequency of Orders = COUNTROWS(online_retail_cleaned)

Unique Number of Orders = DISTINCTCOUNT(online_retail_cleaned[InvoiceNo])

Avg Customer Spend = DIVIDE([Total Sales], [Total Customers], 0)
```

## 3. Visual Layout Blueprint
- **Header Banner**: Text box (`#118DFF` blue background, white bold text: *Recency, Frequency, and Monetary (RFM) Report*).
- **Top Slicers**:
  - `Months` dropdown slicer (`online_retail_cleaned[Month]`)
  - `Years` horizontal tile slicer (`online_retail_cleaned[Year]`: 2023, 2024, 2025)
  - `DEALSIZE` dropdown slicer (`online_retail_cleaned[DealSize]`)
- **KPI Cards Row**: `Total Sales`, `Total Customers`, `Total Orders`, `Total Products Sold`.
- **Middle Left (Table Visual)**: `CustomerName`, `Frequency of Orders`, `Unique Number of Orders`, and `Recency` (apply light blue background conditional formatting on `Recency`).
- **Middle Right (Clustered Column Chart)**: Axis = `Customer_Segment`, Values = `Frequency of Orders` (Data labels ON).
- **Bottom Left (Clustered Bar Chart - Expenses/Spend by Customers)**: Y-Axis = `CustomerName`, X-Axis = `Total Sales` (Top N filter = Top 6 by `Total Sales`).
- **Bottom Right (Funnel Chart - Sales by Customer Segments)**: Category = `Customer_Segment`, Values = `Total Sales`.
