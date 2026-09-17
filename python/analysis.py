# ============================================================
# SALES ANALYTIC SYSTEM
# PYTHON ANALYSIS
# ============================================================

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

from db_connection import get_connection


# ============================================================
# 1. DATABASE CONNECTION
# ============================================================

conn = get_connection()

print("Connected successfully!")


# ============================================================
# 2. LOAD SALES DATA
# ============================================================

query = """
SELECT *
FROM sales_analysis;
"""

df = pd.read_sql(query, conn)

print("\nData loaded successfully!")


# ============================================================
# 3. BASIC DATA OVERVIEW
# ============================================================

print("\nDataset shape:")
print(df.shape)

print("\nColumns:")
print(df.columns.tolist())

print("\nFirst 5 rows:")
print(df.head())


# ============================================================
# 4. DATA TYPES
# ============================================================

print("\nData types:")
print(df.dtypes)


# ============================================================
# 5. MISSING VALUES
# ============================================================

print("\nMissing values:")
print(df.isnull().sum())


# ============================================================
# 6. BASIC STATISTICS
# ============================================================

print("\nNumerical summary:")
print(df.describe())


# ============================================================
# 7. CLOSE DATABASE CONNECTION
# ============================================================

conn.close()

print("\nAnalysis completed.")

# ============================================================
# 3. DATASET OVERVIEW
# ============================================================

print("\n" + "=" * 60)
print("DATASET OVERVIEW")
print("=" * 60)

print(f"\nRows: {df.shape[0]:,}")
print(f"Columns: {df.shape[1]}")

print("\nColumn names:")
for column in df.columns:
    print(f"- {column}")


# ============================================================
# 4. DATA TYPES
# ============================================================

print("\n" + "=" * 60)
print("DATA TYPES")
print("=" * 60)

print(df.dtypes)


# ============================================================
# 5. MISSING VALUES
# ============================================================

print("\n" + "=" * 60)
print("MISSING VALUES")
print("=" * 60)

missing_values = df.isnull().sum()

print(missing_values[missing_values > 0])

if missing_values.sum() == 0:
    print("No missing values found.")


# ============================================================
# 6. DUPLICATE RECORDS
# ============================================================

print("\n" + "=" * 60)
print("DUPLICATE CHECK")
print("=" * 60)

duplicates = df.duplicated().sum()

print(f"Duplicate rows: {duplicates:,}")


# ============================================================
# 7. NUMERICAL SUMMARY
# ============================================================

print("\n" + "=" * 60)
print("NUMERICAL SUMMARY")
print("=" * 60)

print(df.describe().round(2))


# ============================================================
# 8. DATE RANGE
# ============================================================

print("\n" + "=" * 60)
print("DATE RANGE")
print("=" * 60)

df["order_date"] = pd.to_datetime(df["order_date"])

print(f"Earliest order: {df['order_date'].min().date()}")
print(f"Latest order:   {df['order_date'].max().date()}")


# ============================================================
# 9. ORDER STATUS DISTRIBUTION
# ============================================================

print("\n" + "=" * 60)
print("ORDER STATUS DISTRIBUTION")
print("=" * 60)

print(
    df["order_status"]
    .value_counts()
)


# ============================================================
# 10. CATEGORY DISTRIBUTION
# ============================================================

print("\n" + "=" * 60)
print("CATEGORY DISTRIBUTION")
print("=" * 60)

print(
    df["category"]
    .value_counts()
)


# ============================================================
# 11. CLOSE DATABASE CONNECTION
# ============================================================

conn.close()

print("\n" + "=" * 60)
print("EDA OVERVIEW COMPLETED")
print("=" * 60)

# ============================================================
# 12. REVENUE & PROFIT DISTRIBUTION
# ============================================================

print("\n" + "=" * 60)
print("REVENUE & PROFIT DISTRIBUTION")
print("=" * 60)

print("\nRevenue statistics:")
print(df["revenue"].describe().round(2))

print("\nProfit statistics:")
print(df["profit"].describe().round(2))


# ============================================================
# 13. NEGATIVE PROFIT ANALYSIS
# ============================================================

negative_profit = df[df["profit"] < 0]

print("\n" + "=" * 60)
print("NEGATIVE PROFIT ANALYSIS")
print("=" * 60)

print(f"\nTransactions with negative profit: {len(negative_profit):,}")

print(
    f"Percentage of transactions with negative profit: "
    f"{len(negative_profit) / len(df) * 100:.2f}%"
)

if len(negative_profit) > 0:
    print("\nNegative-profit transactions:")
    print(
        negative_profit[
            [
                "order_id",
                "product_name",
                "category",
                "quantity",
                "unit_price",
                "discount_percent",
                "revenue",
                "product_cost",
                "profit"
            ]
        ]
        .sort_values("profit")
        .head(10)
    )


# ============================================================
# 14. HIGH-VALUE TRANSACTIONS
# ============================================================

print("\n" + "=" * 60)
print("TOP 10 TRANSACTIONS BY REVENUE")
print("=" * 60)

print(
    df[
        [
            "order_id",
            "product_name",
            "category",
            "quantity",
            "revenue",
            "profit"
        ]
    ]
    .sort_values("revenue", ascending=False)
    .head(10)
)
# ============================================================
# 15. REVENUE DISTRIBUTION
# ============================================================

plt.figure(figsize=(10, 6))

plt.hist(
    df["revenue"],
    bins=50
)

plt.title("Revenue Distribution")
plt.xlabel("Revenue")
plt.ylabel("Number of Transactions")

plt.tight_layout()
plt.show()


# ============================================================
# 16. PROFIT DISTRIBUTION
# ============================================================

plt.figure(figsize=(10, 6))

plt.hist(
    df["profit"],
    bins=50
)

plt.title("Profit Distribution")
plt.xlabel("Profit")
plt.ylabel("Number of Transactions")

plt.tight_layout()
plt.show()


# ============================================================
# 17. PROFIT BY CATEGORY
# ============================================================

category_profit = (
    df[df["order_status"] == "Completed"]
    .groupby("category")["profit"]
    .sum()
    .sort_values(ascending=False)
)

plt.figure(figsize=(10, 6))

category_profit.plot(kind="bar")

plt.title("Total Profit by Category")
plt.xlabel("Category")
plt.ylabel("Profit")

plt.xticks(rotation=45)
plt.tight_layout()
plt.show()

# ============================================================
# 16. PROFIT DISTRIBUTION
# ============================================================

plt.figure(figsize=(10, 6))

plt.hist(
    df["profit"],
    bins=50
)

plt.title("Profit Distribution")
plt.xlabel("Profit")
plt.ylabel("Number of Transactions")

plt.tight_layout()
plt.show()


# ============================================================
# 17. PROFIT BY CATEGORY
# ============================================================

category_profit = (
    df[df["order_status"] == "Completed"]
    .groupby("category")["profit"]
    .sum()
    .sort_values(ascending=False)
)

plt.figure(figsize=(10, 6))

category_profit.plot(kind="bar")

plt.title("Total Profit by Category")
plt.xlabel("Category")
plt.ylabel("Profit")

plt.xticks(rotation=45)
plt.tight_layout()
plt.show()

# ============================================================
# 18. MONTHLY REVENUE AND PROFIT
# ============================================================

df["order_date"] = pd.to_datetime(df["order_date"])

monthly_performance = (
    df[df["order_status"] == "Completed"]
    .groupby(df["order_date"].dt.to_period("M"))
    .agg(
        revenue=("revenue", "sum"),
        profit=("profit", "sum"),
        orders=("order_id", "nunique")
    )
    .reset_index()
)

monthly_performance["order_date"] = (
    monthly_performance["order_date"].dt.to_timestamp()
)

print("\n" + "=" * 60)
print("MONTHLY PERFORMANCE")
print("=" * 60)

print(monthly_performance.to_string(index=False))


# ============================================================
# 19. MONTHLY REVENUE TREND
# ============================================================

plt.figure(figsize=(12, 6))

plt.plot(
    monthly_performance["order_date"],
    monthly_performance["revenue"]
)

plt.title("Monthly Revenue Trend")
plt.xlabel("Month")
plt.ylabel("Revenue")

plt.xticks(rotation=45)
plt.tight_layout()
plt.show()


# ============================================================
# 20. MONTHLY PROFIT TREND
# ============================================================

plt.figure(figsize=(12, 6))

plt.plot(
    monthly_performance["order_date"],
    monthly_performance["profit"]
)

plt.title("Monthly Profit Trend")
plt.xlabel("Month")
plt.ylabel("Profit")

plt.xticks(rotation=45)
plt.tight_layout()
plt.show()

# ============================================================
# 21. MONTHLY REVENUE FORECAST
# ============================================================

from sklearn.linear_model import LinearRegression
import numpy as np

# Create numeric time index
monthly_performance["month_number"] = np.arange(
    len(monthly_performance)
)

# Features and target
X = monthly_performance[["month_number"]]
y = monthly_performance["revenue"]

# Train model
model = LinearRegression()
model.fit(X, y)

# Predict next month
next_month_number = np.array(
    [[len(monthly_performance)]]
)

forecast_revenue = model.predict(next_month_number)[0]

# Determine next month
last_month = monthly_performance["order_date"].max()
next_month = last_month + pd.DateOffset(months=1)

print("\n" + "=" * 60)
print("MONTHLY REVENUE FORECAST")
print("=" * 60)

print(f"\nLast historical month: {last_month.strftime('%Y-%m')}")
print(f"Forecast month:        {next_month.strftime('%Y-%m')}")
print(f"Forecast revenue:      ₹{forecast_revenue:,.2f}")


# ============================================================
# 22. ACTUAL VS FORECAST TREND
# ============================================================

historical_predictions = model.predict(X)

plt.figure(figsize=(12, 6))

plt.plot(
    monthly_performance["order_date"],
    monthly_performance["revenue"],
    label="Actual Revenue"
)

plt.plot(
    monthly_performance["order_date"],
    historical_predictions,
    label="Trend Line"
)

plt.scatter(
    next_month,
    forecast_revenue,
    label="Next Month Forecast"
)

plt.title("Monthly Revenue Forecast")
plt.xlabel("Month")
plt.ylabel("Revenue")
plt.legend()

plt.xticks(rotation=45)
plt.tight_layout()
plt.show()

# ============================================================
# 23. EXPORT ANALYSIS DATA FOR EXCEL
# ============================================================

df.to_csv(
    "sales_analysis_data.csv",
    index=False
)

print("\nSales analysis data exported successfully!")