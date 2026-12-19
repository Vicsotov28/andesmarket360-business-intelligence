# AndesMarket 360 — Business Intelligence Solution

**Academic portfolio project | Duoc UC | December 2026**

AndesMarket 360 is an end-to-end Business Intelligence project built around a fictional retail business scenario. The solution organizes sales information for multidimensional analysis and reporting through a dimensional data model, an SSIS ETL workflow, an SSAS Multidimensional OLAP cube, and a Power BI dashboard.

> This repository documents an academic project. It is not a production deployment and does not claim live business use.

## Project overview

The solution follows this analytical flow:

1. **Source and staging:** sales records are read from the CSV source configured in the supplied SSIS package and prepared in a staging table.
2. **ETL:** SQL Server Integration Services (SSIS) performs data preparation, validation, key resolution, and loading.
3. **Dimensional warehouse:** SQL Server stores the analytical model in `AndesMarket_Dev`.
4. **OLAP:** SQL Server Analysis Services (SSAS Multidimensional) exposes dimensions and measures for analytical queries.
5. **Reporting:** Power BI presents commercial indicators across four report pages.

```mermaid
flowchart LR
    A[CSV source] --> B[SSIS ETL]
    B --> C[SQL Server staging]
    C --> D[Dimensional model]
    D --> E[SSAS OLAP cube]
    E --> F[Power BI dashboard]
```

## Dimensional model

The model uses a **star schema** with a sales fact table and seven dimensions:

- `Fact_Ventas` — one row per sales detail line.
- `Dim_Tiempo`
- `Dim_Producto`
- `Dim_Cliente`
- `Dim_Sucursal`
- `Dim_Vendedor`
- `Dim_Canal`
- `Dim_Promocion`

The fact table contains foreign keys to the dimensions and measures such as quantity, unit price, unit discount, unit cost, net sales, total discount, total cost, and gross margin.

The transaction identifier (`id_venta`) is retained to distinguish the number of unique sales from the number of fact rows. This matters because a single transaction may contain multiple product lines.

## Business KPIs

The project defines the following indicators:

| KPI | Definition |
|---|---|
| Net sales | Sum of `(unit price - unit discount) × quantity` |
| Units sold | Sum of quantity |
| Unique sales | Distinct count of `id_venta` |
| Average ticket | Net sales / unique sales |
| Total discount | Sum of `unit discount × quantity` |
| Total cost | Sum of `unit cost × quantity` |
| Gross margin | Net sales - total cost |
| Gross margin % | Gross margin / net sales × 100 |

The technical report records the following values displayed in the supplied Power BI report: net sales **CLP 424,936,610**, gross margin **CLP 136,359,420**, gross margin **32.09%**, **2,100** units sold, **542** unique sales, and an average ticket of approximately **CLP 784,016**. These are reported project figures, not independently reprocessed in this repository.

## Power BI report

The supplied PBIX contains four pages:

1. **Sales** — headline KPIs, products, categories, branches, and monthly trend.
2. **Channels & Promotions** — sales by channel, promotion analysis, discounts, and average ticket.
3. **Salespeople** — sales by salesperson and job role.
4. **Customers** — sales by customer segment and region.

![Dashboard preview](docs/images/dashboard-preview.jpg)

The preview image is included as a visual reference. Open `power-bi/AndesMarket360_Dashboard.pbix` in Power BI Desktop to inspect the report itself.

## Repository structure

```text
.
├── database/
│   ├── 01_create_dimensional_model.sql
│   └── 02_create_staging_schema.sql
├── etl/
│   ├── AndesMarket_ETL.sln
│   └── AndesMarket_ETL/
│       ├── AndesMarket_ETL.dtproj
│       ├── ETL_AndesMarket.dtsx
│       └── Project.params
├── olap/
│   ├── AndesMarket360_OLAP.sln
│   └── AndesMarket360_OLAP/
│       ├── Cubo_Ventas_AndesMarket360.cube
│       ├── dimensions (*.dim)
│       ├── data source (*.ds)
│       └── data source view (*.dsv)
├── power-bi/
│   └── AndesMarket360_Dashboard.pbix
└── docs/
    ├── technical-report.docx
    ├── project-presentation.pptx
    └── images/
```

## Technology stack

- Microsoft SQL Server
- SQL Server Integration Services (SSIS)
- SQL Server Analysis Services (SSAS Multidimensional)
- Power BI Desktop
- Visual Studio with the corresponding SSIS and Analysis Services project extensions
- SQL

## Setup notes

This repository contains the project artifacts, but does not include the original CSV source data or a database backup.

### 1. SQL Server

1. Create a database named `AndesMarket_Dev`.
2. Run `database/01_create_dimensional_model.sql` to create the dimensional tables.
3. Run `database/02_create_staging_schema.sql` to create the `stg.Ventas` staging table.

### 2. SSIS

1. Open `etl/AndesMarket_ETL.sln` in Visual Studio with the SQL Server Integration Services Projects extension.
2. Open the project connection managers and configure the SQL Server connection for your environment.
3. Update the flat-file connection paths. The published package replaces the original machine-specific paths with placeholders:
   - `C:\\PATH\\TO\\ventas_andesmarket_origen.csv`
   - `C:\\PATH\\TO\\errores_ventas.csv`
4. Provide an authorized source CSV matching the package's expected columns and delimiter settings.
5. Review connection managers and package parameters before execution.

The source CSV is not distributed with this repository. Do not add private, licensed, or personal data to a public repository.

### 3. SSAS

1. Open `olap/AndesMarket360_OLAP.sln` with the Analysis Services Projects extension.
2. Review the data source connection in `AndesMarket_Dev.ds` and set the correct SQL Server instance.
3. Confirm the provider available in your environment. The original project references `SQLNCLI11.1`, which may require a compatible provider or migration to a supported provider.
4. Configure deployment and processing settings for your local Analysis Services instance.

### 4. Power BI

Open `power-bi/AndesMarket360_Dashboard.pbix` in Power BI Desktop. Review its data source settings and refresh behavior in your own environment.

## Validation status and known limitations

The repository preserves the supplied project artifacts while removing machine-specific and generated files. The following limitations are important for reproducibility:

- The source CSV is not included; the ETL flat-file paths must be configured locally.
- SQL Server and Analysis Services connection settings must be adapted to the target environment.
- The SSAS project may require a compatible SQL Native Client provider.
- The original database backup (`.bak`) is intentionally excluded from the public repository.
- The report and presentation describe project results and identify validation evidence that still needs to be confirmed in a fresh environment, including ETL execution logs, OLAP processing, Power BI refresh, and backup restoration.
- The SQL diagram screenshot from the original archive was not included because it exposed a machine-specific SQL Server instance name. The SQL scripts and SSAS model files are provided instead.

No credentials, personal connection strings, local user paths, database backups, or build output folders should be committed.

## Documentation

- `docs/technical-report.docx` — technical report. External Google Drive hyperlinks were removed from this public copy.
- `docs/project-presentation.pptx` — presentation copy with the backup availability statement corrected to reflect the public repository policy.

## Project team

- Vicente Soto
- Alexis Grumi
- Lenis Pardo

## Author

**Vicente Soto Valladares**  
Computer Engineering Student — Duoc UC, Chile  
GitHub: [@Vicsotov28](https://github.com/Vicsotov28)

---

*Built as an academic Business Intelligence project and documented for a professional development portfolio.*
