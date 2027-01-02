# What drives sales and product performance on Wildberries

[Русская версия](README.ru.md)

Final project of the Data Analytics course (DA 11).
**Author:** Beksultan Valiev

The clothing brand **MENIKI** (school uniforms and children's clothing) sells on Wildberries, a large online marketplace. The goal of the project is to find where the store loses revenue and ad budget, and to decide what to fix first.

**Main conclusion:** the biggest losses come after the order, not from a lack of traffic. Almost half of the ordered items are never purchased, the products with the best purchase rate are out of stock, and some of the ads cost too much.

> On Wildberries, customers can refuse an ordered item at pickup. The **purchase rate** is the share of ordered items that customers keep and pay for.

## Key metrics for the year (12 Nov 2025 – 12 Nov 2026)

| Metric | Value |
| --- | --- |
| Product page visits | 1,193,151 |
| Items ordered | 58,009 |
| Items purchased | 30,769 |
| Purchase rate | 54.7% |
| Revenue (value of purchased items) | KGS 44.5M |
| Value of cancelled items | KGS 39.5M |
| Revenue plan for 2027 | KGS 47.7M (+7.2%) |

KGS is the Kyrgyzstani som.

## Data

| Source | Report | Period | Size |
| --- | --- | --- | --- |
| Wildberries seller account | Sales funnel | 12 Nov 2025 – 12 Nov 2026 | 31 products |
| Wildberries seller account | Sales statistics: product × size × warehouse | 12 Nov 2025 – 12 Nov 2026 | 437 rows |
| Wildberries seller account | Ad campaign statistics | 13 Oct 2026 – 12 Nov 2026 | 37 campaigns |
| MPStats | MENIKI brand: monthly and daily sales | Dec 2024 – Nov 2026 | 24 months |

- The data is real and was exported from the seller account with the company's permission. Seller account amounts are in KGS.
- The seller account reports have no monthly breakdown, so MPStats was used for seasonality. MPStats estimates sales from changes in stock (amounts in rubles), and for the same period it shows 20% more orders than the seller account. Only the **shape of the season**, meaning each month's share of annual orders, is taken from MPStats. Its amounts are never added to the seller account data.

## Tools

- **Python 3**: pandas, numpy, openpyxl, Jupyter for cleaning, merging, new features, checks and statistics
- **SQL (PostgreSQL 16)**: tables and 12 analytical queries, with results checked against Python
- **Power BI Desktop**: data model, 37 DAX measures, 7-page dashboard
- **MPStats**: the brand's monthly sales for seasonality

## Repository structure

```
DA11_Wildberries_Project/
├── Raw_Data/                       original Wildberries and MPStats exports
├── Python/
│   ├── 01_data_validation.ipynb    structure and quality of the sales funnel report
│   ├── 02_data_processing.ipynb    cleaning of three reports, new features, export for Power BI
│   ├── 03_analysis.ipynb           insights and tests of hypotheses H1–H3
│   └── 04_seasonality_plan.ipynb   seasonality from MPStats and the 2027 sales plan
├── SQL/
│   ├── 01_create_tables.sql        wb schema, tables and CSV loading
│   └── 02_analysis_queries.sql     12 analytical queries
├── Processed_Data/
│   ├── WB_dashboard_data.xlsx      tables for Power BI: products, sizes, ads, glossary
│   ├── products.csv, sales_sizes.csv, ads.csv   the same tables for SQL
│   ├── WB_season_plan.xlsx         seasonality, monthly index, 2027 plan, assumptions
│   └── WB_itog.xlsx                summary table for the "Summary" page
├── images/                         dashboard screenshots
├── Power_BI/
│   └── Wildberries_MENIKI.pbix     dashboard
└── Final_Report/
    └── Презентация_Wildberries_MENIKI.pptx   presentation
```

The notebooks, dashboard and presentation are in Russian.

## How to reproduce

1. Install the libraries:
   ```
   pip install pandas numpy openpyxl jupyter
   ```
2. Run the notebooks in the `Python` folder in order: 01 → 02 → 03 → 04.
   They find the `Raw_Data` folder themselves and save the results to `Processed_Data`.
3. SQL (optional). From the project root:
   ```
   psql -d <database_name> -f SQL/01_create_tables.sql
   psql -d <database_name> -f SQL/02_analysis_queries.sql
   ```
   The `\copy` command does not work in pgAdmin: load the CSV files through Import/Export (csv, Header: Yes, UTF8).
4. Open `Power_BI/Wildberries_MENIKI.pbix` in Power BI Desktop. If your file paths differ,
   set the new ones: Home → Transform data → Data source settings.

## Method

- **Purchase rate** = purchased ÷ (purchased + cancelled), the formula Wildberries uses. The calculations were checked against the Wildberries reports: the difference is at most 1 percentage point, and the two reports agree on orders to within 1.5%.
- **Hypotheses** (significance level 0.05):
  - **H1.** Adult polo shirts have a lower purchase rate than children's. Two-proportion z-test: 44% versus 55%, p < 0.001. Confirmed.
  - **H2.** The more expensive the product, the lower its add-to-cart rate. Spearman correlation with a permutation test: r = −0.58, p < 0.001. Confirmed.
  - **H3.** WB Club members (the Wildberries loyalty program) purchase more of what they order: 58.4% versus 54.1%. Confirmed, but only 14% of orders come from club members.
- **Seasonality index** = orders in the month ÷ average monthly orders in the seasonal year (December to November), averaged over two seasonal years.
- **The 2027 plan** = the annual base from the seller account, spread across months by seasonal share, plus the effects of two recommendations: restocking sold-out products (+KGS 2.54M) and raising the purchase rate of adult polo shirts to 49.7% (+KGS 0.66M). All assumptions are listed on the assumptions sheet.

## Power BI dashboard

| Page | What it shows |
| --- | --- |
| Overview | Six key metrics, the visits → carts → orders → purchases funnel, revenue and purchase rate by product type |
| Products and purchase rate | Purchase rate by product line and audience, shares of traffic and orders, add-to-cart rate |
| Sizes and warehouses | Orders and stock by size, distribution of orders and stock across warehouses |
| Advertising | Cost per order, click-through rate and conversion by bid type, color and campaign |
| Seasonality | Monthly orders for two seasons, seasonality index, average price of an ordered item |
| Sales plan | Monthly plan for 2027, sources of growth, order plan for the warehouse, assumptions |
| Summary | Goal of the analysis, main conclusion, "question → finding → action → effect" table |

Filters: product type, audience, seller SKU, size, seasonal year.

### Screenshots

**Overview**
![Overview](images/01_overview.png)

**Products and purchase rate**
![Products and purchase rate](images/02_products.png)

**Sizes and warehouses**
![Sizes and warehouses](images/03_sizes_warehouses.png)

**Advertising**
![Advertising](images/04_ads.png)

## Key findings

1. **Dependence on one product.** Polo shirts make up 88% of orders and 82% of revenue. School uniforms are seasonal, which makes this a risk.
2. **Almost half of the ordered items are never purchased.** The purchase rate is 54.7%, and cancelled items are worth KGS 39.5M, almost as much as revenue.
3. **Adult polo shirts have a lower purchase rate than children's:** 44% versus 55%, a statistically significant difference.
4. **Tracksuits are an anomaly:** 14.7% of visits but only 2.7% of orders. Their add-to-cart rate is a third of the average, at a price of about KGS 5,000.
5. **The products with the best purchase rate (71%) are out of stock**, which costs about KGS 212,000 in revenue a month. 80% of orders ship from Wildberries warehouses, while 70% of the stock is in the seller's own warehouse.
6. **Advertising:** an order from ads costs KGS 179 on average. Campaigns with a unified bid cost twice as much per order as those with manual bids; 7 campaigns spent 10% of the budget and brought in 2% of orders.
7. **Seasonality:** the peak is August, with 3.3 times the orders of an average month. July to September bring in more than half of annual orders. In 2025/26 there were 12% fewer orders than in 2024/25, but the average price rose almost one and a half times and revenue grew by 29%.

## Recommendations

| What to do | Expected effect |
| --- | --- |
| Check the sizing and the size chart of adult polo shirts | +KGS 0.66M a year at a purchase rate of 49.7% |
| Review the price and product page of tracksuits | Add-to-cart rate closer to the average (11.7%) |
| Reorder sold-out products and move stock to Wildberries warehouses by the end of June | ≈ KGS 212,000 in revenue a month |
| Turn off ad campaigns where an order costs more than KGS 500 | ≈ KGS 49,000 saved a month |

## Limitations

- The annual Wildberries reports have one row per product, so monthly trends come from MPStats and are estimates.
- Ad statistics cover one month (13 Oct – 12 Nov 2026).
- Stock is a snapshot from 12 Nov 2026, outside the school season.
- The effects of the recommendations are estimates based on stated assumptions, not a forecast with a confidence interval.
