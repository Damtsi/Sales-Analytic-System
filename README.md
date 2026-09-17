# Sales Analytics System

An end-to-end sales analytics project that combines **PostgreSQL, Python, Excel, and Power BI** to analyze sales performance, profitability, customer segments, regions, and order trends.

The project demonstrates a complete analytics workflow — from storing and querying transactional data to performing exploratory analysis and building an interactive business dashboard.

---

## Project Overview

The objective of this project is to transform raw sales transaction data into meaningful business insights that can support decisions related to:

- Revenue performance
- Profitability
- Product categories
- Regional sales
- Monthly sales trends
- Order performance
- Units sold
- Order status
- Customer segments

---

## Tech Stack

| Technology | Purpose |
|---|---|
| PostgreSQL | Database and data storage |
| SQL | Data querying and aggregation |
| Python | Data analysis and validation |
| Pandas | Data manipulation and EDA |
| Matplotlib | Data visualization |
| Excel | Pivot tables and intermediate analysis |
| Power BI | Interactive dashboard and reporting |

---

## Dataset

The dataset contains **15,000 sales transaction records** covering the period:

**January 2023 – December 2025**

### Main fields

- `order_id`
- `order_date`
- `order_status`
- `payment_method`
- `shipping_cost`
- `customer_id`
- `customer_name`
- `city`
- `state`
- `region`
- `segment`
- `order_item_id`
- `product_id`
- `product_name`
- `category`
- `quantity`
- `unit_price`
- `discount_percent`
- `cost_price`
- `revenue`
- `product_cost`
- `profit`

---

## Project Workflow

```text
Raw Sales Data
      ↓
PostgreSQL Database
      ↓
SQL Queries
      ↓
Python Data Analysis
      ↓
Data Validation & EDA
      ↓
Excel Pivot Tables
      ↓
Power BI Data Model
      ↓
Interactive Sales Dashboard
      ↓
Business Insights
1. PostgreSQL Database

The sales data is stored in a PostgreSQL database.

The database contains structured sales information including:

Customers
Products
Orders
Order items
Sales transactions

SQL was used to retrieve and aggregate data for analysis.

Example:

SELECT *
FROM orders;

Aggregations were also used to analyze revenue and profit by category, region, and time period.

2. Python Analysis

Python was used for exploratory data analysis and data validation.

Analysis performed
Dataset overview
Data type validation
Missing-value analysis
Duplicate detection
Numerical statistics
Date-range analysis
Order-status distribution
Category distribution
Revenue distribution
Profit distribution
High-value transaction analysis
Repeated transaction pattern checks
Example Python workflow
import pandas as pd

query = "SELECT * FROM orders;"

df = pd.read_sql(query, conn)

print(df.shape)
print(df.head())
print(df.isnull().sum())
print(df.describe())
3. Data Quality Checks

Several validation checks were performed before dashboard development.

Results
15,000 rows analyzed
22 columns
No missing values detected
No exact duplicate transaction rows detected
Order dates range from 2023-01-01 to 2025-12-31
Order statuses include:
Completed
Returned
Cancelled

Additional checks were performed for repeated transaction patterns and unusually high-value transactions.

4. Exploratory Data Analysis

Python visualizations were created to understand the distribution of important business metrics.

Revenue Distribution

The revenue distribution was analyzed to identify the concentration of transactions and high-value sales.

Profit Distribution

Profit distribution was analyzed to understand transaction-level profitability and identify low- and high-profit transactions.

Profit by Category

Category-level profitability was compared to identify the strongest contributors to overall profit.

5. Excel Analysis

Excel was used to create PivotTables for business-level analysis.

The main PivotTables include:

Revenue by Category
Profit by Category
Revenue by Region
Monthly Revenue
Monthly Profit

Order status was also added as a filter to allow analysis of:

Completed orders
Returned orders
Cancelled orders
6. Power BI Dashboard

An interactive Sales Analytics Dashboard was created in Power BI.

Dashboard KPIs
Total Revenue
Total Profit
Profit Margin
Total Orders
Units Sold
Visualizations

The dashboard includes:

Monthly Revenue Trend
Revenue by Category
Profit by Category
Revenue by Region
Interactive Filters

Users can filter the dashboard by:

Category
Order Status
Region

This allows users to analyze different segments of the business without changing the underlying report.

Key Business Insights

The analysis highlights several important patterns:

1. Electronics is the strongest category

Electronics contributes significantly more revenue and profit than the other product categories in the dataset.

2. Regional performance varies

Revenue is not evenly distributed across regions, with some regions contributing substantially more to total sales.

3. Sales fluctuate throughout the year

Monthly revenue shows noticeable variation, indicating changes in sales performance across different months.

4. Revenue and profit are highly right-skewed

Most transactions generate relatively smaller revenue and profit values, while a smaller number of high-value transactions contribute substantially larger amounts.

5. Order status affects business performance

Separating Completed, Returned, and Cancelled orders allows the business to distinguish actual successful sales from transactions that did not result in completed revenue.

Project Structure
Sales-Analytic-System/
│
├── data/
│   └── sales_data.csv
│
├── analysis.py
│
├── db_connection.py
│
├── .env
│
├── requirements.txt
│
├── README.md
│
└── dashboard/
    └── Sales_Analytics.pbix

.env contains database credentials and should not be uploaded to GitHub.

Environment Setup
1. Clone the repository
git clone <your-repository-url>
cd Sales-Analytic-System
2. Install dependencies
pip install -r requirements.txt
3. Configure database credentials

Create a .env file:

DB_NAME=Sales Analytic System
DB_USER=postgres
DB_PASSWORD=your_password
DB_HOST=localhost
DB_PORT=5432
4. Run the Python analysis
python analysis.py
Example Business Questions Answered

This project can answer questions such as:

Which product category generates the most revenue?
Which category generates the highest profit?
Which region contributes the most revenue?
How does revenue change month by month?
What is the overall profit margin?
How many units have been sold?
How do returned and cancelled orders affect performance?
Which transactions represent unusually high sales values?
Skills Demonstrated
Data Analytics
Exploratory Data Analysis
Data Cleaning
Data Validation
Trend Analysis
Business Insight Generation
SQL
SELECT queries
Aggregations
GROUP BY
Filtering
Business-oriented data analysis
Python
Pandas
Data analysis
Statistical summaries
Matplotlib
Data validation
Business Intelligence
Power BI
Excel PivotTables
KPI development
Interactive dashboards
Data visualization
Database
PostgreSQL
Relational database design
Database connectivity
SQL-based analysis
Project Outcome

This project demonstrates an end-to-end Data Analyst / Business Intelligence workflow, starting with transactional data in PostgreSQL and ending with an interactive Power BI dashboard.

It combines technical data skills with business-focused analysis to turn raw sales data into actionable insights.

Author

Damtsi Drema

B.Tech – Electronics & Communication Engineering

Skills: SQL | PostgreSQL | Python | Pandas | Excel | Power BI | Data Analytics