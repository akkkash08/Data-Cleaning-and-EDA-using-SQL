# Laptop Data Cleaning and EDA in SQL

Turning a raw, messy laptop dataset into an analysis-ready table and exploring it, using only MySQL.

## The data

Each row is a laptop with its company, type, screen, processor, RAM, storage, graphics card, operating system, weight and price.

The raw data needed work before it could be analysed:

- Units were stored inside the values (`8GB`, `1.37kg`, `2.3GHz`).
- Several facts were packed into one column (CPU, GPU, storage, screen).
- Some rows were completely empty.

## Project files

| File | What it does |
|---|---|
| `data_cleaning.sql` | Backs up the raw table, cleans it and creates new columns |
| `eda.sql` | Data quality checks, univariate and bivariate analysis, feature engineering |

## Data cleaning

The raw table is first copied to `laptop_backup`. Then `Unnamed: 0` is renamed to `index` and empty rows are removed.

| Raw column | Cleaning step | Result |
|---|---|---|
| `Inches` | Set a numeric type | `Inches` (decimal) |
| `Ram` | Removed `GB` | `Ram` (integer, GB) |
| `Weight` | Removed `kg` | `Weight` (decimal, kg) |
| `Price` | Rounded | `Price` (integer) |
| `OpSys` | Grouped into Windows, macOS, Linux, Other and no OS | `OS` |
| `Gpu` | Split brand from model | `GPU_Brand`, `GPU_Model` |
| `Cpu` | Split into brand, model and speed | `CPU_Brand`, `CPU_Model`, `CPU_Speed` (GHz) |
| `ScreenResolution` | Flagged touchscreens and kept only the resolution | `ScreenResolution`, `Touchscreen` |
| `Memory` | Extracted drive type and capacity, converted TB to GB | `Memory_Type`, `Primary_Storage`, `Secondary_Storage` |

## Exploratory data analysis

- **Overview:** first, last and random rows, and the row count
- **Data quality:** missing values, duplicates and suspicious values
- **Numerical columns:** count, missing, min, max, mean and standard deviation, plus a text histogram of price
- **Categorical columns:** frequency and percentage for company, laptop type, CPU brand, GPU brand and OS
- **Bivariate analysis:** price by company and by screen size, touchscreen and GPU brand counts by company
- **Feature engineering:** pixels per inch, `sqrt(width² + height²) / inches`

## Key findings

- About 95% of the laptops have an Intel CPU.
- About 85% run Windows.
- The average screen size is about 15.1 inches and the average weight about 2 kg.
- The data has duplicate rows, one missing primary storage value and doubtful entries such as a 35.6-inch screen and an 11 kg laptop. In total, 16 rows were flagged as suspicious.

## Limitations

- Duplicate rows are identified but not removed.
- Suspicious values are flagged but not corrected.
- Percentages describe the laptops in this dataset, not sales or market share.

## SQL used

`ALTER TABLE`, `UPDATE`, `CASE`, string functions (`SUBSTRING_INDEX`, `REPLACE`, `TRIM`), `REGEXP_SUBSTR`, aggregate functions, `GROUP BY` / `HAVING`, CTEs and window functions.

## How to run

1. Use MySQL 8.0 or later.
2. Create a database and import the raw CSV into a table named `laptop`.
3. Run `data_cleaning.sql`, then `eda.sql`.
