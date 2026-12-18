# Sales Dashboard 2025 — Power BI

An end-to-end Power BI project: a generated retail sales dataset, a semantic model with DAX measures, and a one-page interactive dashboard covering revenue, profit, seasonality, regions, channels and products.

![Sales Overview 2025 dashboard](dashboard-screenshot.jpg)

---

## Highlights

| Metric | Value |
|---|---|
| Total revenue | **$4,172,938** |
| Total profit | **$1,478,074** |
| Profit margin | **35.4%** |
| Orders | **2,839** |
| Units sold | **18,992** |

**What the data shows**

- **Strong year-end seasonality.** December ($508K) is the best month, about 2× February ($250K), the weakest. November and December together bring in 23% of annual revenue.
- **Electronics drives volume, not margin.** Electronics is 63.9% of revenue at a 30.8% margin. Groceries (60.0%) and Clothing (53.8%) have the best margins but small totals.
- **Wholesale dominates.** Wholesale is 58.8% of revenue, more than Online and Retail Store combined. Margins are almost the same across all three channels (35.1%–35.6%).
- **North leads the regions** with $1.00M revenue (24.1%). West is close behind. Central is lowest at $605K.

> The dataset is synthetic, generated for this demo. These numbers describe the sample data, not a real business.

---

## Dashboard

One page, **Sales Overview 2025**, sized 1920 × 1080:

| Visual | Type | What it answers |
|---|---|---|
| KPI cards (×5) | Card | Revenue, profit, margin, orders, units at a glance |
| Revenue and Profit by Month | Line chart | How sales move through the year |
| Revenue by Category | Donut chart | Which categories make up revenue |
| Profit by Region | Bar chart | Which regions are most profitable |
| Revenue by Channel | Column chart | Online vs. Retail Store vs. Wholesale |
| Product Performance | Table | Orders, revenue, profit and margin per product, with totals |

Every visual cross-filters the others. For example, click **Wholesale** in the channel chart and the cards, trend, donut, regions and product table all update to show wholesale only.

---

## Dataset

`sales_2025.csv` has **2,839 orders** from 1 Jan to 31 Dec 2025. Each row is one order.

| Column | Type | Description |
|---|---|---|
| `OrderID` | Integer | Unique order number (10001+) |
| `OrderDate` | Date | Order date, `yyyy-MM-dd` |
| `Region` | Text | North, South, East, West, Central |
| `Channel` | Text | Online, Retail Store, Wholesale |
| `Category` | Text | Electronics, Furniture, Clothing, Groceries |
| `Product` | Text | 12 products, 3 per category |
| `Units` | Integer | Quantity ordered |
| `UnitPrice` | Decimal | Selling price per unit |
| `Revenue` | Decimal | `Units × UnitPrice` |
| `Cost` | Decimal | Cost of goods sold |
| `Profit` | Decimal | `Revenue − Cost` |

**How the data is generated** (`generate_dataset.ps1`):

- A fixed random seed (42), so every run produces the identical file.
- A monthly seasonality curve that peaks in November and December.
- Region multipliers that make some regions buy more (West and North highest).
- Wholesale orders have 3× the units of other channels.
- Each product has a base price (±10% variation per order) and its own cost ratio, so margins differ by category.

To regenerate the CSV:

```powershell
.\generate_dataset.ps1
```

---

## Data model

One import-mode table, `sales_2025`, loaded from the CSV with Power Query.

**DAX measures**

```dax
Total Revenue = SUM ( sales_2025[Revenue] )
Total Profit  = SUM ( sales_2025[Profit] )
Profit Margin = DIVIDE ( [Total Profit], [Total Revenue] )
Orders        = COUNTROWS ( sales_2025 )
Units Sold    = SUM ( sales_2025[Units] )
```

`DIVIDE` returns blank instead of an error if a filter leaves zero revenue.

**Calculated columns**

```dax
MonthNum = MONTH ( sales_2025[OrderDate] )
Month    = FORMAT ( sales_2025[OrderDate], "MMM" )   -- sorted by MonthNum
```

`Month` is sorted by `MonthNum`, so the trend runs Jan → Dec instead of alphabetically.

---

## Project structure

```
powerbi-sales-demo/
├── Sales Dashboard.pbix             # Single-file report: open or share this
├── Sales Dashboard.pbip             # Power BI Project entry point (text-based, Git-friendly)
├── Sales Dashboard.Report/          # Report definition (PBIR): pages and visuals as JSON
│   └── definition/pages/.../visuals/<visual>/visual.json
├── Sales Dashboard.SemanticModel/   # Model definition (TMDL): tables, columns, measures
│   └── definition/tables/sales_2025.tmdl
├── sales_2025.csv                   # The dataset
├── generate_dataset.ps1             # Rebuilds the dataset
├── dashboard-screenshot.jpg         # Preview image used above
└── README.md
```

The `.pbix` and `.pbip` hold the same report:

- **`.pbix`** is one binary file. Use it to open or share the report.
- **`.pbip`** stores everything as plain text: each visual is a JSON file and the model is TMDL. Use it to see real diffs and review changes in Git.

---

## Getting started

### Requirements

- Windows 10/11
- [Power BI Desktop](https://www.microsoft.com/power-bi/desktop) (free), a recent version that opens Power BI Project (`.pbip`) files

### Open the report

1. Clone the repository:
   ```powershell
   git clone https://github.com/mohamedhany-55/powerbi-dashboard.git
   ```
2. Open `Sales Dashboard.pbix`, or `Sales Dashboard.pbip` if you want to edit the text-based project.

The report opens with its data already loaded, so you can explore it right away.

### Point the report at your copy of the CSV (needed to refresh)

The data source path is saved as an absolute path from the machine where the report was built. To refresh on your machine:

1. **Home → Transform data → Data source settings**
2. Select the `sales_2025.csv` source → **Change Source…**
3. Browse to `sales_2025.csv` in your cloned folder → **OK** → **Close**
4. **Home → Refresh**

If Power BI shows *"One or more calculated columns need to be manually refreshed"*, click **Refresh now**.

---

## Git workflow

This repository follows a simple team branching strategy:

| Branch | Purpose |
|---|---|
| `main` | Stable, demo-ready version only. Never commit to it directly |
| `develop` | Finished features are merged and tested together here before going to `main` |
| `feature/*`, `bugfix/*`, `docs/*` | One branch per task, e.g. `feature/sales-dashboard` |

Daily loop:

```powershell
git pull origin develop                 # 1. Sync with the latest work
git checkout -b feature/region-slicer   # 2. Create a branch for your task
git add .                               # 3. Stage your changes
git commit -m "feat: add region slicer" #    Small commits, clear messages
git push origin feature/region-slicer   # 4. Push your branch
```

5. Open a **Pull Request** on GitHub into `develop`.
6. A teammate reviews and merges it. `develop` is merged into `main` when it is stable.

Commit messages use prefixes: `feat:` new feature, `fix:` bug fix, `docs:` documentation, `chore:` maintenance.

---

## Ideas to extend it

- Add a **Region / Channel slicer** panel for quick filtering
- Add a **Date table** and time-intelligence measures (MoM %, YTD, same period last year)
- Add a **Category → Product drill-down** to the donut chart
- Add a **target vs. actual** comparison with a KPI visual
- Publish to the Power BI Service and set a scheduled refresh

---

## Built with

- **Power BI Desktop**: report, Power Query, DAX
- **PBIR / TMDL**: Power BI's text-based report and model formats, for version control
- **PowerShell**: dataset generation
