# Sales Data Analysis — Power BI Dashboard Project

## Project Overview
End-to-end sales analytics pipeline: data modelling in SQL → data cleaning in Excel → interactive KPI dashboard.

---

## Project Structure

```
sales-analysis/
├── sql/
│   ├── 01_schema_and_data.sql      # Database schema + seed data (30 orders, 10 products)
│   └── 02_analysis_queries.sql     # 10 analytical SQL queries for KPI extraction
├── data/
│   ├── generate_excel.py           # Python script to generate the Excel workbook
│   └── Sales_Analysis_Workbook.xlsx # Excel file with 6 sheets (Raw, Cleaned, Pivots, KPIs)
└── dashboard/
    └── Sales_Dashboard.html        # Interactive Power BI-style HTML dashboard
```

---

## Tools & Technologies

| Layer        | Tool         | Purpose                                            |
|--------------|--------------|----------------------------------------------------|
| Data Storage | SQL (PostgreSQL syntax) | Schema design, data modelling, KPI queries |
| Data Cleaning| Excel (openpyxl) | VLOOKUP-equivalent, Pivot Tables, formulas    |
| Visualization| Power BI / HTML+Chart.js | Interactive KPI dashboard              |

---

## SQL Queries (02_analysis_queries.sql)

| # | Query                        | KPI Extracted                         |
|---|------------------------------|---------------------------------------|
| 1 | Total Revenue & Profit       | Overall business performance snapshot |
| 2 | Monthly Revenue Trend        | MoM growth using `LAG()` window fn    |
| 3 | Top 10 Products by Revenue   | Best-selling product ranking          |
| 4 | Revenue by Category          | Category share with `SUM() OVER()`    |
| 5 | Customer Segment Analysis    | AOV & revenue per segment             |
| 6 | Regional Sales Performance   | Geographic revenue & profit           |
| 7 | Top Customers by LTV         | Lifetime value ranking                |
| 8 | Discount Impact Analysis     | Margin erosion by discount tier       |
| 9 | Return Rate Analysis         | Order status distribution             |
|10 | Shipping Mode Performance    | Fulfillment method breakdown          |

---

## Excel Workbook (Sales_Analysis_Workbook.xlsx)

| Sheet            | Contents                                                  |
|------------------|-----------------------------------------------------------|
| Raw Data         | Original 30-row transaction dataset with auto-filter     |
| Cleaned Data     | Computed columns: Line Revenue, Line Cost, Profit, Margin|
| Monthly Summary  | Month-by-month pivot with MoM % and embedded line chart  |
| Category Analysis| Category pivot with revenue share % and bar chart        |
| Top Products     | Ranked product table with margin %                       |
| KPI Summary      | High-level scorecard: revenue, profit, margin, AOV       |

---

## Dashboard KPIs

- **Total Revenue** — $46,597
- **Total Profit**  — $18,487
- **Profit Margin** — 39.7%
- **Avg Order Value** — $2,589

### Charts Included
- Monthly Revenue & Profit trend (line)
- Revenue by Category (donut)
- Revenue by Region (bar)
- Customer Segment Mix (grouped bar)
- Discount Impact on Margin (bar)
- Ship Mode Distribution (donut)
- Quarterly Revenue Comparison (grouped bar)
- Top Products table with inline revenue bars

---

## Key Insights

1. **Technology dominates** — 77% of total revenue ($35,845)
2. **March was peak month** — $4,247 revenue, highest MoM growth
3. **Laptop Pro 15"** is the #1 product at $12,020 (25.8% of total revenue)
4. **Corporate segment** drives 64% of revenue ($29,840)
5. **North region** leads geographically at $18,420
6. **Discounts hurt margins** — undiscounted orders achieve 55.2% margin vs 28.9% at 11–20% discount
7. **H2 returns** — Q4 revenue dropped to $3,975 (vs Q2 peak of $9,121), signalling seasonality
