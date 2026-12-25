# 🛒 E-Commerce End-to-End Data Analytics Project

An end-to-end data analytics solution covering **relational database design**, **SQL Server implementation**, **analytical SQL queries & views**, **Galaxy/Star Schema data modeling (V2)**, **DAX calculations**, and an **interactive 2-page Power BI dashboard**.

## 🔗 [View Live Dashboard](https://app.powerbi.com/view?r=eyJrIjoiMjcxMDliZjgtNjJkZC00ZGJhLWFjNDMtZDg1MTRiMTEzZTNlIiwidCI6IjJiYjZlNWJjLWMxMDktNDdmYi05NDMzLWMxYzZmNGZhMzNmZiIsImMiOjl9)

---

## 📌 Project Overview & Workflow

This project demonstrates the full data analytics lifecycle for an E-Commerce platform:
1. **Database Design & SQL Server (`SQL/01_schema_and_tables.sql`):** Designed a normalized 5-table relational schema (`Customers`, `Products`, `Orders`, `Order_Items`, `Payments`) with proper constraints and relationships.
2. **SQL Queries & Data Preparation (`SQL/ecommerce_analysis_and_views.sql`):** Wrote analytical SQL queries (using Joins, Aggregations, `CASE WHEN`, and CTEs) to answer key business questions, and created dedicated Fact & Dimension views (`vw_Fact_Sales`, `vw_Fact_Payments`, `vw_Dim_Customers`, `vw_Dim_Products`) to support clean Star/Galaxy Schema modeling.
3. **Data Modeling (Power BI — V2 Refactoring):** Refactored the initial flat-table model into a clean **Galaxy/Star Schema** (Waterfall Layout) with conformed dimensions (`Dim_Date` and `vw_Dim_Customers`) and strict single-direction (`1:*`) relationships.
4. **DAX & Visualization:** Developed dynamic KPIs (including MoM Revenue Growth %, Profit Margin %, Refund Rate %, and a `TREATAS` cross-fact `Paid Amount` measure) alongside **synced slicers** across a 2-page executive dashboard.

---

## 🗄️ 1. Database Design (Relational Schema)

![Relational Schema](Documentation/Relational_Schema.png)

- **5 Normalized Tables:** `Customers`, `Products`, `Orders`, `Order_Items`, `Payments`
- **Key Features:** Primary/Foreign Key constraints, data integrity rules, and structured relationships (`1:M`).

---

## 💻 2. SQL Queries & Business Analysis

The repository includes `SQL/ecommerce_analysis_and_views.sql`, answering key business questions using **SQL Server**:
- **Sales Channels:** Total revenue and order count by channel (excluding cancelled orders).
- **City Performance:** Total customers and revenue by city for completed/paid orders.
- **Top 5 Products:** Best-selling products by quantity with net revenue (after discount), costs, and net profit.
- **Payment Methods:** Transaction count, total amount paid, and failed/refunded rate (`%`) using `CASE WHEN`.
- **Repeat Customers:** Customers who placed more than 3 non-cancelled orders.
- **VIP Customers (CTE):** High-value customers with total spending above 10,000.
- **Top Revenue Products (CTE):** Products generating net revenue above 5,000.
- **Above-Average Cities (CTE):** Cities outperforming the overall average city revenue.

---

## ⚙️ 3. SQL Data Modeling Views (V2)

To streamline reporting in Power BI and separate facts from dimensions at the database layer, four analytical views were built (replacing the legacy V1 denormalized views):

- **`vw_Fact_Sales`** — Sales fact view at the order-item grain (`Order_item_ID`, `Order_ID`, `Order_Date`, `Order_Status`, `Sales_Channel`, `Customer_ID`, `Product_ID`, `Quantity`, `Unit_Price`, `Cost_Price`, `Discount_Amount`).
- **`vw_Fact_Payments`** — Payments fact view at the order level (`Payment_ID`, `Payment_Date`, `Payment_Method`, `Payment_Status`, `Amount_Paid`, `Order_ID`, `Order_Status`, `Customer_ID`).
- **`vw_Dim_Customers`** — Customers dimension view (`Customer_ID`, `Full_Name`, `City`, `Gender`).
- **`vw_Dim_Products`** — Products dimension view (`Product_ID`, `Product_Name`, `Category`, `Sub_Category`).

---

## 🧩 4. Power BI Data Model (Galaxy / Star Schema)

![Data Model](Documentation/Data-Model.png)

- **Waterfall Layout:** Dimension tables (`vw_Dim_Customers`, `Dim_Date`, `vw_Dim_Products`) arranged across the top row; Fact tables (`vw_Fact_Payments`, `vw_Fact_Sales`) across the bottom row.
- **One-to-Many (`1:*`) Single-Direction Relationships:** Filters flow cleanly from Dimensions down to Facts with zero many-to-many or bi-directional joins.
- **Dedicated Date Table:** `Dim_Date` marked as a Date Table and sorted chronologically by `Month Number`.
- **Cross-Fact Filtering with `TREATAS`:** Created a dynamic `Paid Amount` measure so payment method visuals respond accurately to `Category` and `Sales Channel` slicers while preserving order-level payment grain:
  ```dax
  Paid Amount =
  CALCULATE(
      SUM(vw_Fact_Payments[Amount_Paid]),
      TREATAS(VALUES(vw_Fact_Sales[Order_ID]), vw_Fact_Payments[Order_ID])
  )
  ```
- **Synced Slicers:** Cross-page synchronization configured for `Category`, `Sales Channel`, and `Month`.

---

## 📊 5. Interactive Power BI Dashboard

### Page 1: Executive Summary
High-level performance tracking featuring **Total Revenue ($574.98K)**, **MoM Growth (+12.68%)**, **Net Profit ($199.4K)**, **Total Orders (120)**, **Total Units Sold (480)**, **AOV ($4.79K)**, monthly trends, top cities, sales channels, and top 8 products by revenue.
![Executive Summary Dashboard](Dashboard/01_Dashboard.png)

### Page 2: Products & Payments Analysis
Deep dive into profitability and payment behavior featuring **Profit Margin (34.68%)**, **Refund Rate (25%)**, **Total Cost ($375.58K)**, net profit by category, paid amount distribution by payment method, top 5 products by net profit & profit margin %, and profit vs. cost across sub-categories.
![Products and Payments Analysis Dashboard](Dashboard/02_Dashboard.png)

> **📌 Note / Assumption:** The **Net Profit** metric displayed in this dashboard is calculated as `Net Revenue - Product Cost` and effectively represents **Gross Profit**, as shipping expenses, operating expenses (OpEx), and refund adjustments are excluded from the calculation due to dataset limitations.

---

## 💡 Key Business Insights

- **Top Revenue Channel:** The **Mobile App** drives the highest revenue (**$200K**), outperforming Instagram (**$136K**), Website (**$125K**), and Facebook (**$114K**).
- **Geographic Performance:** **Alexandria** leads in revenue (**$197K**), followed by **Cairo** (**$161K**), **Mansoura** (**$139K**), and **Giza** (**$78K**).
- **Digital Payment Dominance:** Over **86%** of paid amounts come from digital methods (**Wallet: 34.19%**, **Credit: 27.91%**, **Debit: 24.23%**), while **Cash** accounts for **13.67%**.
- **Revenue vs. Margin Paradox:** High-ticket items like the **24-inch IPS Monitor** drive the most revenue (**$150.55K**), while smaller accessories like **Smart Watch Strap (62.80%)**, **Leather Wallet (58.81%)**, and **Ceramic Coffee Mug (57.50%)** generate the highest profit margins.
- **Refunds Alert:** The overall **Refund Rate is 25%** (30 refunded orders out of 120), highlighting a key area for operational review.

---

## 🚀 Business Recommendations

1. **Invest in the Mobile App:** Prioritize push notifications, loyalty perks, and app-exclusive bundles to capitalize on the top-performing channel.
2. **Promote High-Margin Cross-Sells:** Bundle high-margin accessories (e.g., Smart Watch Straps, Leather Wallets) with high-revenue Electronics and Fashion purchases to boost overall net profit.
3. **Streamline Digital Checkout:** Offer incentives for **Wallet**, **Credit**, and **Debit** payments to minimize cash-handling friction and lower cancellation/refund rates.
4. **Investigate Refund Drivers:** Audit the 30 refunded orders (25% rate) to identify whether returns are concentrated in specific product categories, shipping cities, or payment methods.

---

## 🛠️ Tools & Technologies

- **Database & ETL:** Microsoft SQL Server (SSMS), T-SQL (DDL, DML, DQL, CTEs, Views)
- **Data Modeling & BI:** Microsoft Power BI, Power Query, Galaxy/Star Schema, DAX (`CALCULATE`, `TREATAS`), Sync Slicers
- **Documentation & Design:** dbdiagram.io, GitHub

---

## 👤 Author

**Yahia Farag** — Data Analyst (SQL | Power BI | Excel)

[![Portfolio](https://img.shields.io/badge/Portfolio-000000?style=for-the-badge&logo=vercel&logoColor=white)](https://yahiafarag.vercel.app/)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/yahiafarag/)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Yahia-Farag)
