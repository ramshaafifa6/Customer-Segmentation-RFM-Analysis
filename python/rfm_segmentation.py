"""
Customer Segmentation and RFM Analysis - Python Pipeline
Performs data validation, RFM calculation, quintile scoring (1-5),
transparent rule-based segmentation, and exports Power BI-ready tables.
"""

import pandas as pd
import numpy as np

# 1. Load cleaned dataset
df = pd.read_csv("../data/online_retail_cleaned.csv")
df["InvoiceDate"] = pd.to_datetime(df["InvoiceDate"])

# 2. Revenue & validation checks
df["Revenue"] = (df["Quantity"] * df["UnitPrice"]).round(2)
df = df[
    (df["Quantity"] > 0)
    & (df["UnitPrice"] > 0)
    & (~df["InvoiceNo"].astype(str).str.startswith("C"))
].dropna(subset=["CustomerID"]).copy()

# 3. Calculate Recency, Frequency, Monetary per customer
snapshot_date = df["InvoiceDate"].max() + pd.Timedelta(days=1)

rfm = df.groupby(["CustomerID", "CustomerName", "Country"]).agg(
    Recency=("InvoiceDate", lambda x: (snapshot_date - x.max()).days),
    Frequency=("InvoiceNo", "nunique"),
    OrderLineCount=("InvoiceNo", "count"),
    TotalItems=("Quantity", "sum"),
    Monetary=("Revenue", "sum")
).reset_index()

rfm["Monetary"] = rfm["Monetary"].round(2)
rfm["AvgOrderValue"] = (rfm["Monetary"] / rfm["Frequency"]).round(2)

# 4. Score customers from 1 to 5
rfm["R_Score"] = pd.qcut(rfm["Recency"].rank(method="first"), 5, labels=[5, 4, 3, 2, 1]).astype(int)
rfm["F_Score"] = pd.qcut(rfm["Frequency"].rank(method="first"), 5, labels=[1, 2, 3, 4, 5]).astype(int)
rfm["M_Score"] = pd.qcut(rfm["Monetary"].rank(method="first"), 5, labels=[1, 2, 3, 4, 5]).astype(int)
rfm["RFM_Score"] = rfm["R_Score"].astype(str) + rfm["F_Score"].astype(str) + rfm["M_Score"].astype(str)
rfm["RFM_Total"] = rfm["R_Score"] + rfm["F_Score"] + rfm["M_Score"]

# 5. Transparent Business Segment Rules
def assign_segment(row):
    r, f, m = row["R_Score"], row["F_Score"], row["M_Score"]
    if r >= 4 and f >= 4 and m >= 4:
        return "Best Customers"
    elif r <= 2 and (f >= 3 or m >= 4):
        return "Slipping away but spends good"
    elif r >= 3 and f >= 3 and m <= 3:
        return "Regular but spend less"
    elif r >= 4 and f <= 3:
        return "Good Customers"
    else:
        return "Lost or New Customers"

rfm["Customer_Segment"] = rfm.apply(assign_segment, axis=1)
rfm = rfm.sort_values(by="Monetary", ascending=False).reset_index(drop=True)

# 6. Export final segmentation table
rfm.to_csv("../data/rfm_customer_segments.csv", index=False)

print("=== RFM SEGMENTATION SUMMARY ===")
summary = rfm.groupby("Customer_Segment").agg(
    Customers=("CustomerID", "count"),
    Unique_Orders=("Frequency", "sum"),
    Order_Lines=("OrderLineCount", "sum"),
    Total_Sales=("Monetary", "sum"),
    Avg_Recency=("Recency", "mean")
).sort_values(by="Total_Sales", ascending=False)
print(summary)
