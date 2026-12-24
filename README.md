# E-Commerce Retail Sales Analytics (SQL Server & Power BI)

An end-to-end data warehousing, SQL analytics, and business intelligence project built on the **UCI Online Retail II** dataset (1,067,371 transaction rows from December 2009 to December 2011).

This project transforms two raw annual Excel extracts into a clean, layered **SQL Server (`Ecommerce_Analytics`)** star-schema data mart and extracts actionable insights on sales performance, seasonality, product contribution, geography, and customer RFM segmentation—visualized through an interactive Power BI dashboard.

---

## Table of Contents
1. [Project Objectives](#project-objectives)
2. [Dataset & Data Dictionary](#dataset--data-dictionary)
3. [Tech Stack](#tech-stack)
4. [Workflow & Data Pipeline](#workflow--data-pipeline)
5. [Data Cleaning & Quality Assessment](#data-cleaning--quality-assessment)
6. [Star Schema Design (`mart` Schema)](#star-schema-design-mart-schema)
7. [Key Business Insights](#key-business-insights)
8. [Business Recommendations](#business-recommendations)
9. [Repository Structure](#repository-structure)
10. [Known Limitations & Technical Audit](#known-limitations--technical-audit)
11. [Future Scope](#future-scope)
12. [Author](#author)

---

## Project Objectives
* Ingest and preserve two annual raw retail extracts in SQL Server without data loss.
* Audit and resolve data quality issues (missing IDs, missing descriptions, cancellations, invalid prices, duplicates, and cross-sheet overlaps).
* Design a normalized **Star Schema** (`FactSales` + 4 dimension tables) using surrogate keys and enforced foreign keys.
* Analyze revenue trends, product performance, geographical distribution, and customer lifetime value using **CTEs, subqueries, window functions, and RFM scoring**.
* Deliver executive-ready insights and recommendations supported by a **Power BI dashboard**.

---

## Dataset & Data Dictionary

This project uses the **Online Retail II** dataset, capturing transactions for a UK-based, registered non-store online retail business between **1 December 2009 and 9 December 2011**.

Because the raw Excel workbook exceeds GitHub's 25 MB browser upload limit, it is not stored directly in this repository. You can download it here:
* **Kaggle:** [Online Retail II UCI Dataset](https://www.kaggle.com/datasets/mashlyn/online-retail-ii-uci)
* **Original Source (UCI):** [Online Retail II – UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii)

### File Overview
| Sheet / Extract | Date Range | Rows | Columns |
| :--- | :--- | ---: | ---: |
| Year 2009–2010 | 1 Dec 2009 – 9 Dec 2010 | 525,461 | 8 |
| Year 2010–2011 | 1 Dec 2010 – 9 Dec 2011 | 541,910 | 8 |
| **Combined** | **1 Dec 2009 – 9 Dec 2011** | **1,067,371** | **8** |

### Data Dictionary
| Column | Description |
| :--- | :--- |
| `Invoice` | Transaction identifier (a leading `C` indicates a cancellation) |
| `StockCode` | Product identifier |
| `Description` | Product name |
| `Quantity` | Units per line item (negative values indicate returns or adjustments) |
| `InvoiceDate` | Transaction date and time (`DD/MM/YYYY` format in raw files) |
| `Price` |
