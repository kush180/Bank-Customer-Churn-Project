# Bank Customer Churn Analysis & Retention Dashboard

## 📌 Project Overview
This end-to-end business intelligence project analyzes over 10,000 bank customer records to identify high-risk churn segments and quantify lost deposit capital. By offloading complex feature engineering to **SQL Server** via robust staging tables and views, and layering an interactive, dynamic data model in **Power BI**, this project establishes a clean, performant "single source of truth" for stakeholder decision-making.
![Bank Customer Churn Dashboard Preview](Assets/dashboard_preview.png)

### 🚀 Key Technical Highlights
* **Data Layer Optimization:** Developed a robust database ingestion and abstraction pipeline in T-SQL to minimize semantic model overhead in Power BI.
* **Feature Engineering:** Implemented logical bucket tracking (`AgeGroup`, `CreditBand`, `BalanceBucket`) at the database layer with rigid deterministic sorting mapping indexes to prevent BI visual sorting errors.
* **Advanced UI/UX Controls:** Leveraged native **Power BI Field Parameters** allowing users to seamlessly toggle entire visuals and dynamic chart titles between operational volume metrics (*Churned Customer Count*) and executive health metrics (*% Churn Rate*).

---

## 📊 Core Business Insights Surfaced
* **The German Market Outlier:** Germany was flagged as the highest-risk region with a staggering **32.44% churn rate**—exactly double the churn rates of France (16.15%) and Spain (16.67%).
* **Product Over-Saturation Risk:** Counter-intuitively, customers cross-sold into **3 or more financial products** exhibited an **85.89% cumulative churn probability** (hitting 82.71% for 3 products and an absolute 100% loss for 4 products), identifying an immediate operational target for the bank's cross-selling retention playbook.
* **Demographic Vulnerability:** Heatmap matrix segmentation highlighted that middle-aged customers (**ages 51–60**) across all credit bands represented the highest active churn concentration, peaking up to 63.83% for lower credit score brackets.

---

## 🛠️ Tech Stack & Tools
* **Database Engine:** Microsoft SQL Server (T-SQL)
* **BI Platform:** Power BI Desktop & Power BI Service
* **Data Transformation:** Power Query (M Language)
* **Analytical Modeling:** DAX (Data Analysis Expressions)

---

## 🏗️ Project Architecture & Implementation

### 1. Database & Feature Engineering (SQL Server)
The raw dataset `Churn_Modelling.csv` was ingested into a staging environment. A permanent production table was engineered to build categorical buckets along with custom indexing keys (`AgeGroupOrder`, `CreditBandOrder`) to circumvent multi-to-one mapping sorting limitations within BI tools.

```sql
-- View creation abstraction establishing a single source of truth
CREATE VIEW ChurnAnalysis AS
SELECT
    CustomerId,
    Geography,
    Gender,
    Age,
    AgeGroup,
    AgeGroupOrder,   -- Used for logical matrix row ordering
    CreditBand,
    CreditBandOrder, -- Used for logical matrix column ordering
    Balance,
    BalanceBucket,
    NumOfProducts,
    MemberStatus,
    Exited,
    CustomerStatus
FROM CustomerChurnCleaned;
```

### 2. Semantic Data Modeling & Core DAX Measures
Data was brought into Power BI via Import Mode connected directly to the `ChurnAnalysis` view. A dedicated `[_Measures]` directory was introduced to containerize multi-layered business metrics:

* **Total Customers Count:**
  ```dax
  Total Customers = DISTINCTCOUNT(ChurnAnalysis[CustomerId])
  ```
* **Churned Customer Cohort:**
  ```dax
  Churned Customers = CALCULATE([Total Customers], ChurnAnalysis[Exited] = 1)
  ```
* **Churn Rate Percentage:**
  ```dax
  Churn Rate = DIVIDE([Churned Customers], [Total Customers], 0)
  ```
* **Dynamic Conditional Chart Titles:**
  ```dax
  Dynamic Country Title = 
  VAR CurrentOrder = SELECTEDVALUE('Choose Measure'[Choose Measure Order])
  RETURN
      IF(
          ISBLANK(CurrentOrder) || CurrentOrder = 0,
          "Geographic Churn Risk (% Churn Rate) — Germany Outlier",
          "Total Volume of Lost Accounts (Churned Customer Count) — France & Germany Volume"
      )
  ```

---

## 🖥️ Dashboard Interface Design

The visual workspace was tailored around a clean corporate grid configuration prioritizing high-level dashboard scannability:
1. **Hero KPI Cards:** Translates asset leakage immediately, contrasting a **20.37% total bank churn rate** directly against **$186M in Lost Deposits**.
2. **Interactive Toggle Panel:** Integrates global dropdown slicers for `Gender`, `Country`, and `Member Status` accompanied by an explicit minimalist button command to clear active filters.
3. **Multi-Dimensional Matrix Heatmap:** Uses visual background gradient color scales mapping out structural risk vectors, correctly oriented sequentially from youngest to oldest.

---

## 📂 Repository Structure
```text
├── Data/
│   └── Churn_Modelling.csv         # Raw customer dataset records
├── SQL/
│   └── feature_engineering.sql     # Full T-SQL table and view setup script
├── PowerBI/
│   └── Bank_Customer_Churn.pbix    # Complete Power BI Desktop report file
└── README.md                       # Documentation
```

---

## 🚀 How to Replicate this Project
1. Clone this repository to your local directory.
2. Run the SQL scripts found in `SQL/feature_engineering.sql` inside your local SQL Server Management Studio instance to establish the database view layer.
3. Open the `.pbix` file inside Power BI Desktop, navigate to **Transform Data > Data Source Settings**, and update the server path connection settings to point toward your local SQL instance.
4. Click **Refresh** to let the database views populate the visuals natively.

---

**Author:** Kushagra Verma  
*Data Science & Artificial Intelligence*