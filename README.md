# 🛒 E-Commerce Retail Sales Analytics (SQL Server & Power BI)

An end-to-end **SQL Server data mart** and **Power BI** analysis of the **UCI Online Retail II** dataset (**1,067,371** transaction rows across Dec 2009 – Dec 2011). The project converts two raw annual Excel extracts into a clean Star Schema and delivers insights on revenue trends, product performance, geography, and customer RFM segmentation.

---

## 📌 Problem Statement
Raw retail transaction files are split across annual sheets and contain missing customer IDs, incomplete descriptions, cancellations, negative quantities, and duplicate/overlapping records. Direct analysis risks inaccurate KPIs and poor comparability. This project builds a standardised, repeatable analytical layer to support reliable business reporting.

---

## 📂 Dataset
* **Source:** [Kaggle – Online Retail II UCI](https://www.kaggle.com/datasets/mashlyn/online-retail-ii-uci) | [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii)
* **Note:** The raw Excel workbook is omitted from this repo as it exceeds GitHub’s 25 MB web upload limit.

| Extract | Period | Rows | Columns |
| :--- | :--- | ---: | ---: |
| Year 2009–2010 | 1 Dec 2009 – 9 Dec 2010 | 525,461 | 8 |
| Year 2010–2011 | 1 Dec 2010 – 9 Dec 2011 | 541,910 | 8 |
| **Combined** | **1 Dec 2009 – 9 Dec 2011** | **1,067,371** | **8** |

---

## 🛠️ Tech Stack
* **Database & Querying:** Microsoft SQL Server Express, T-SQL (SSMS)
* **Techniques:** Layered ETL (`staging → clean → mart`), Star Schema modelling, CTEs, recursive CTEs, derived tables, scalar & correlated subqueries, window functions (`LAG`, `NTILE`, `ROW_NUMBER`, `SUM OVER`), `TRY_CONVERT`
* **Visualisation & Validation:** Power BI Desktop, Python (`pandas`)

---

## ⚙️ Workflow

```text
Raw Excel Sheets (1.06M rows)
        │
        ▼
1. Staging (dbo & staging)     ──► Preserve raw data as text; verify row counts
        │
        ▼
2. Clean (clean.OnlSales)      ──► Cast types (TRY_CONVERT), parse DD/MM/YYYY dates,
        │                          recover 3,072 missing descriptions, UNION ALL
        ▼
3. Star Schema (mart.*)        ──► Build FactSales + DimCustomer, DimProduct,
        │                          DimDate (recursive CTE), DimCountry
        ▼
4. Analytics & BI              ──► Sales, Product, Geography & RFM SQL modules
                                   + Power BI Dashboard
```

### Key Data-Cleaning Decisions
* **Missing Customer IDs (243,007 rows / 22.8%):** Mapped to a surrogate `CustomerKey = 0` (`Unknown`) so total revenue remains accurate while RFM excludes unidentified buyers.
* **Description Recovery:** Recovered **3,072 of 4,382** missing descriptions using unambiguous `StockCode` lookups (excluding `?` and `MISSING`).
* **Potential Duplicates (12,133 excess rows):** Flagged and retained rather than blindly deleted, as identical lines can represent valid repeat scans.
* **9-Day Sheet Overlap (1–9 Dec 2010):** Identified **22,523 duplicate rows (1,088 invoices)** shared between both annual extracts. Using `UNION ALL` inflates valid revenue by **2.1%** (£20.97M vs. **£20.53M** corrected).
* **Valid-Sales Filter:** Applied `Invoice NOT LIKE 'C%' AND Quantity > 0 AND UnitPrice > 0` across all core revenue, product, country, and RFM queries.

---

## 📊 Key Business Insights
* **Revenue & Scale:** **£20.97M** valid revenue (**£20.53M** post-overlap fix) from **40,077** distinct orders, **5,878** identified customers, and **£512–£523** AOV.
* **Seasonality:** Consistent September–November climb peaking in **November** (£1.47M in 2010; £1.51M in 2011), followed by January–February troughs (~£520K–£690K).
* **Geography:** **UK generates 85.2%** of revenue and ~91% of orders. Export markets like **Netherlands (£2,431)**, **Australia (£1,789)**, and **Denmark (£1,625)** post 3–5× higher AOV than the UK (£489). **EIRE** carries concentration risk (**626 orders** from just **5 customers**).
* **Products:** Long-tail catalog where ~1,000 products drive **80%** of revenue. Non-merchandise codes (`M`, `DOT`, `POST`) contribute **~£791K (3.8%)** and skew top-10 rankings. Two single-order cancellations reversed 80,995 and 74,494 units.
* **RFM Segmentation (`NTILE(5)`):** **Champions (~22%)** generate **~69%** of revenue (~£12.2M); **Champions + Loyal (~42%)** generate **~84%**. **At Risk (~10%)** represent **~£1.5M** in past spend. **28%** of customers bought only once.

---

## 💡 Business Recommendations
1. **Protect Champions** with dedicated account management and volume pricing.
2. **Reactivate At-Risk Accounts** (~600 buyers) via targeted win-back offers.
3. **Convert One-Time Buyers** (28%) using post-purchase follow-ups and second-order incentives.
4. **Plan for Q4 Peaks** by ramping stock and staffing from August; run B2B clearance promos in Jan–Feb.
5. **Expand High-AOV Exports** (Netherlands, Australia, Denmark) while diversifying account risk in EIRE.
6. **Tighten Data & Order Controls:** Exclude `M`/`DOT`/`POST` from SKU rankings, add confirmation checks on very large orders, and encourage checkout registration to reduce missing `CustomerID`s.

---

## 📁 Repository Structure
```text
├── Data Loading.sql                       # Database & staging setup
├── Quality Assesment.sql                  # Profiling, cleaning & description recovery
├── Creating Schema.sql                    # Star schema DDL & data mart loading
├── Sales Performnce analysis.sql          # KPIs, monthly trends & MoM growth (LAG)
├── Product Analysis.sql                   # Top/bottom SKUs, cancellations & contribution
├── Geographical Analysis.sql              # Country revenue, AOV & share
├── RFM Analysis.sql                       # RFM scoring & customer segmentation
├── Adv SQL Understanding .sql             # Above-average product/customer subqueries
├── Ecommerce_SQL_Project_Final_Report.pdf # Full 39-page project report
├── Online Retail Analytics.pbix           # Power BI dashboard
└── README.md
```

---

## ⚠️ Limitations & Future Scope
* **Known Fixes Noted:** Removing the 1–9 Dec 2010 overlap in the initial load, making fact loads idempotent, replacing `COUNT(DISTINCT Quantity)` in an early country query with `SUM(Quantity)`, adding the valid-sales filter to raw KPI checks, and using fixed thresholds instead of `NTILE(5)` for tied RFM frequencies.
* **Next Steps:** Automate ETL via Python/SSIS, add cohort retention and market basket analysis, and flag non-merchandise SKUs in `DimProduct`.

---

## 👤 Author
**Omkar Rajesh Shirsat**  
M.Sc. Big Data Analytics, St. Xavier's College (Autonomous), Mumbai
````[cite: 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 74, 75, 76, 98, 99, 100, 101, 102]

If you want me to tweak the section order or tone to match an exact template you used in your Berka banking README, paste that README here and I’ll mirror it line for line.
