# Customer Segmentation and RFM Analysis (Excel, MySQL, Python & Power BI)

![Recency, Frequency, and Monetary (RFM) Report](images/rfm_dashboard_preview.png)

## Business Problem
**How can a business identify its most valuable customers and understand their purchasing behaviour?**

Rather than relying on static descriptive summaries, this end-to-end analytics project applies **RFM (Recency, Frequency, Monetary)** modeling to segment customers into actionable behavioral tiers. It demonstrates data cleaning, relational SQL aggregation, statistical quintile scoring in Python, and executive reporting in Power BI.

---

## What is RFM?
- **Recency (R):** How recently did the customer purchase? *(Days since last invoice relative to snapshot date)*
- **Frequency (F):** How often did the customer purchase? *(Distinct invoices and order lines)*
- **Monetary (M):** How much did the customer spend? *(Total net revenue generated)*

---

## Repository Structure
```text
Customer-Segmentation-RFM-Analysis/
├── data/
│   ├── online_retail_raw.csv              # Raw transactional dataset with dirty records for cleaning audit
│   ├── online_retail_cleaned.csv          # Cleaned transaction-level dataset (7,966 valid lines)
│   └── rfm_customer_segments.csv          # Customer-level RFM metrics, 1-5 scores & segment labels
├── excel/
│   └── Customer_Segmentation_RFM_Analysis.xlsx  # Executive summary, cleaning audit log, RFM scores & chart
├── sql/
│   └── rfm_analysis_queries.sql           # MySQL schema, KPI queries, RFM summary & NTILE view
├── python/
│   └── rfm_segmentation.py                # Pandas RFM pipeline, quintile scoring & rule-based segmentation
├── powerbi/
│   └── PowerBI_RFM_Dashboard_Guide.md     # Star-schema setup, DAX measures & visual layout guide
├── images/
│   └── rfm_dashboard_preview.png          # Dashboard preview image displayed in this README
└── README.md
```

---

## Dataset & Attribution
Based on the **UCI Online Retail Dataset** schema (CC BY 4.0 license), structured across 92 commercial customers, 2,296 unique orders, 125,815 units sold, and **$474,719.41** in net sales across 2023–2025.

---

## Step-by-Step Implementation

### Step 1 – Excel Data Cleaning & Validation (`excel/Customer_Segmentation_RFM_Analysis.xlsx`)
1. **Missing CustomerIDs:** Investigated and excluded records lacking a valid `CustomerID`.
2. **Cancelled Invoices:** Identified invoices prefixed with `'C'` and negative quantities; excluded them from primary purchasing analysis and logged them in the audit table.
3. **Unit Price Validation:** Filtered out zero or negative `UnitPrice` entries.
4. **Product Descriptions:** Imputed missing descriptions as `'UNKNOWN ITEM'` so valid revenue records were preserved.
5. **Revenue & Deal Size:** Calculated line-item revenue (`=Quantity * UnitPrice`) and categorized transactions into `Small`, `Medium`, and `Large` deal sizes.

### Step 2 – MySQL RFM Calculations (`sql/rfm_analysis_queries.sql`)
- Imported `online_retail_cleaned.csv` into the `online_retail` table.
- Computed total unique customers (`92`), net sales (`$474,719.41`), customer purchase frequency, monetary value, and `DATEDIFF` recency relative to the snapshot date.
- Built a reusable SQL view (`vw_rfm_customer_segments`) using `NTILE(5)` window functions.

### Step 3 – Python Customer Segmentation (`python/rfm_segmentation.py`)
- Used `pandas.qcut()` to assign `R_Score`, `F_Score`, and `M_Score` on a 1–5 scale.
- Applied transparent business rules to classify customers into 5 segments:

| Customer Segment | Customers | Unique Orders | Order Lines | Total Sales ($) | Share of Revenue |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Best Customers** | 17 | 785 | 2,696 | $228,742.84 | 48.2% |
| **Slipping away but spends good** | 20 | 618 | 2,172 | $163,836.44 | 34.5% |
| **Regular but spend less** | 17 | 465 | 1,603 | $35,204.40 | 7.4% |
| **Good Customers** | 18 | 249 | 853 | $30,932.64 | 6.5% |
| **Lost or New Customers** | 20 | 179 | 642 | $16,003.09 | 3.4% |

### Step 4 – Power BI Dashboard (`powerbi/PowerBI_RFM_Dashboard_Guide.md`)
- **KPI Cards:** Total Sales (`$474,719.41`), Total Customers (`92`), Total Orders (`2,296`), Total Products Sold (`125,815`).
- **Interactive Slicers:** `Months`, `Years` (`2023`, `2024`, `2025`), and `DEALSIZE`.
- **Visuals:** Customer RFM table with Recency conditional formatting, Order Frequency by Customer Segmentation column chart, Top Customers spend bar chart, and Sales by Customer Segments funnel chart.

---

## Key Business Recommendations
1. **Protect & Reward Best Customers (48.2% of Revenue):** *Euro Shopping Channel* ($54.8K) and *Mini Gifts Distributors Ltd.* ($38.3K) anchor top-line revenue. Enroll the 17 Best Customers in VIP account management, early product access, and volume rebate tiers.
2. **Win Back High-Value Slipping Customers (34.5% of Revenue):** 20 customers in *Slipping away but spends good* account for **$163,836.44** in historical spend. Launch targeted win-back email sequences and personalized restock incentives before churn becomes permanent.
3. **Upsell Regular Spenders:** Use bundle pricing and minimum-order free-shipping thresholds to increase Average Order Value (AOV) among the 17 *Regular but spend less* accounts.
4. **Nurture Good & New Customers:** Trigger automated post-purchase onboarding flows after the 1st and 2nd orders to accelerate conversion into *Best Customers*.
