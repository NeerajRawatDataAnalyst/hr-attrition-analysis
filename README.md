# 👥 HR Attrition Analysis — Power BI

![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-Semi--additive%20Headcount-744EC2?style=flat)
![Power Query](https://img.shields.io/badge/Power%20Query-M-12239E?style=flat)
![HR Analytics](https://img.shields.io/badge/Domain-People%20Analytics-3B0A45?style=flat)

A people-analytics report that measures **headcount and rolling 12-month attrition** and **identifies the drivers behind employee exits** (overtime, satisfaction, promotion gaps, commute and job level) across 1,200+ employees in 7 departments.

---

## 🧾 Project Summary

| | |
|---|---|
| **Project Name** | HR Attrition Analysis |
| **Tools / Technologies** | Power BI Desktop, Power BI Service, DAX, Power Query (M), Data Modelling, CSV / Excel, Git |
| **Role** | BI Architect · Semantic Modelling & Power BI Development |
| **Domain** | Human Resources / People Analytics |
| **Data** | 1,205 employee records · 7 departments · 5 locations · 20 attributes · Jan 2024 – Nov 2026 |

### Description
The HR leadership team saw attrition rising but could not tell **where** it was happening or **why**. This report has two pages. **Workforce Overview** shows point-in-time headcount, rolling-12-month attrition, hires against exits, exit reasons and attrition by department. **Key Drivers** compares attrition rates across employee attributes and includes a department × job-level heatmap, so HR can target retention work where it has the most impact.

---

## 📸 Report Snapshots

### Page 1 — Workforce Overview
![Workforce Overview](images/1-overview.png)

### Page 2 — Key Drivers
![Key Drivers](images/2-drivers.png)

---

## 🛠️ Responsibilities

- Worked with HR business partners to define consistent KPIs: **Active Headcount (as of date)**, **Attrition Rate (R12M)**, Voluntary Share, Early Attrition (< 1 yr tenure) and Average Tenure.
- Modelled employee data with **two date relationships**: an active one on `HireDate` for hires and an inactive one on `TerminationDate` that `USERELATIONSHIP` switches on for leavers.
- Wrote **semi-additive DAX** for point-in-time headcount, plus a rolling-12-month average-headcount denominator, so attrition follows the industry-standard formula.
- Built Power Query steps that derive **Age Band, Tenure Band, Promotion Band, Commute Band and an Is Leaver flag**, which keeps the DAX simple and visuals fast.
- Designed a driver-analysis page with consistent rate measures (leavers ÷ population), so every attribute can be compared on the same basis.
- Added a **department × job-level heatmap** with conditional formatting to find high-risk segments.
- Protected sensitive data by excluding names and personal identifiers. **RLS** limits each HR business partner to their own departments.
- Documented KPI definitions in tooltips so business users read the numbers the same way.

---

## 🗂️ Data Model

```mermaid
erDiagram
    DimDate ||--o{ Employees : "HireDate (active)"
    DimDate ||..o{ Employees : "TerminationDate (inactive)"
    DimDepartment ||--o{ Employees : "Department"
```

- `Employees` is a slowly-changing snapshot: one row per employee, with hire and termination dates.
- The **inactive relationship** on `TerminationDate` lets the same date axis show both hires and exits.
- Headcount is **semi-additive**: it is evaluated at the last date of the period and never summed across months.

---

## 🧮 Key DAX Measures

```DAX
Active Headcount =
VAR _d = MAX ( DimDate[Date] )
RETURN
    CALCULATE (
        COUNTROWS (
            FILTER ( Employees,
                Employees[HireDate] <= _d
                    && ( ISBLANK ( Employees[TerminationDate] ) || Employees[TerminationDate] > _d ) ) ),
        REMOVEFILTERS ( DimDate )
    )

Leavers = CALCULATE ( COUNTROWS ( Employees ),
              USERELATIONSHIP ( Employees[TerminationDate], DimDate[Date] ) )

Attrition Rate R12M = DIVIDE ( [Leavers R12M], [Avg Headcount R12M] )
```

The full measure library is in [`dax/measures.dax`](dax/measures.dax). The M queries are in [`power-query/queries.pq`](power-query/queries.pq).

---

## 💡 Key Insights

| # | Insight | Business Action |
|---|---|---|
| 1 | Rolling-12-month attrition rose to **14.6%**, up from **12.1%** a year earlier. Active headcount is **856**. | Set a retention target and track it monthly in this report. |
| 2 | **Customer Support has the highest attrition (34.6%)**. Human Resources has the lowest (13.3%). | Review Support shift patterns, workload and career paths first. |
| 3 | Employees working **overtime leave at 39.1%**, against **25.1%** for those without. | Cap recurring overtime and add capacity in overtime-heavy teams. |
| 4 | Job satisfaction **1 (low) → 38.8% attrition**; satisfaction **4 (high) → 20.7%**. | Run pulse surveys and act on the low-satisfaction teams. |
| 5 | **No promotion for 4+ years → 32.1%** attrition, against 24.3% at 0–1 years. | Set up a career-progression review for long-tenured employees who haven't been promoted. |
| 6 | **28.9% of exits happen within the first year**, and **Career Growth** is the top exit reason (21.5%). | Strengthen onboarding and 90-day check-ins, and publish internal growth paths. |

---

## 🧗 Challenges & How I Solved Them

| Challenge | Solution |
|---|---|
| **Headcount cannot be summed over time.** A monthly SUM double-counts employees. | Wrote a semi-additive measure that counts active employees **as of the last date in context**. |
| **Hires and exits use different date columns** but must share one axis. | Used one active and one inactive relationship to `DimDate`, with `USERELATIONSHIP` in the Leavers measure. |
| **Attrition definitions varied** across HR teams (period leavers ÷ start, end or average headcount). | Agreed on **leavers R12M ÷ average monthly headcount R12M** with stakeholders and documented it in tooltips. |
| **Small segments gave noisy rates**, e.g. a few people at a given level. | Showed population size (n) next to rates and grouped senior levels as **L3+** in the heatmap. |
| **Sensitive employee data.** | Removed personal identifiers in Power Query and applied department-level RLS. |

---

## 🎯 Key Takeaways

- **Point-in-time metrics need semi-additive DAX.** Knowing when *not* to SUM is crucial in HR analytics.
- **Inactive relationships plus `USERELATIONSHIP`** neatly handle facts with several date roles.
- **Agree definitions before building.** A shared attrition formula removed debate and built trust.
- **Rates, not counts:** comparing attrition rates across segments shows the real drivers.
- **Privacy by design:** minimise personal data and secure what remains with RLS.

---

## 🧰 Tech Used

| Category | Tools |
|---|---|
| BI & Visualisation | Power BI Desktop, Power BI Service |
| Data Preparation | Power Query (M), CSV / Excel |
| Modelling & Calculation | DAX (semi-additive measures, USERELATIONSHIP, rolling windows), role-playing dates |
| Security | Row-Level Security (RLS) |
| Version Control | Git & GitHub |

---

## 📁 Repository Structure

```
hr-attrition-analysis/
├── data/                  # Employees.csv, DimDepartment.csv
├── dax/measures.dax       # Full DAX measure library
├── power-query/queries.pq # Power Query (M) scripts
├── images/                # Report page snapshots
└── README.md
```

## ▶️ How to Use
1. Clone the repository.
2. In Power BI Desktop, set the `DataFolder` parameter to the local `data/` path. The queries are in `power-query/queries.pq`.
3. Create `DimDate` and the measures from `dax/measures.dax`. Make the `TerminationDate` relationship **inactive**.

> **Note:** The dataset is synthetic and was generated for portfolio purposes. It contains no real employee data.

---
<sub>Part of the <a href="https://github.com/NeerajRawatDataAnalyst">Neeraj Rawat — Data & AI Architecture portfolio</a> (BI & Semantic Modelling track).</sub>
