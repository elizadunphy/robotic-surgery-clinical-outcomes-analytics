## Project Disclaimer

This project is an independent analytical study developed for educational and professional development purposes using research data. The findings are illustrative and are not intended for clinical decision-making, diagnosis or treatment. The project does not imply affiliation with or endorsement by the organisations associated with the source data.

# 🤖 Robotic Surgery and Clinical Outcomes Analytics

I analysed clinical trial data from 254 patients to compare surgical performance, postoperative recovery and patient safety outcomes between robotic and open pancreatic surgery.

I used Python, SQL Server and Power BI to prepare, validate, analyse and visualise the data.

---

## 📌 Project Overview

This project analyses real clinical research data from the PORTAL trial, comparing robotic pancreatoduodenectomy (RPD) with open pancreatoduodenectomy (OPD).

The project demonstrates an end-to-end data analytics workflow, including data cleaning, database development, data quality validation, exploratory data analysis and interactive dashboard reporting.

The primary focus is the application of data analytics and business intelligence techniques within a healthcare research environment.

---

## 📊 Power BI Dashboard

### Clinical Outcomes Overview

![Clinical Outcomes Dashboard](images/clinical_outcomes_dashboard.png)

---

## 🎯 Project Objectives

- Clean and preprocess real clinical research data using Python
- Develop a SQL Server database for clinical outcomes analysis
- Perform data quality and integrity checks
- Analyse surgical performance and patient outcomes
- Compare key indicators across surgical groups
- Develop interactive KPI reporting using Power BI
- Demonstrate practical skills in data analytics and business intelligence

---

## 📋 Dataset Overview

The dataset was obtained from the publicly available PORTAL clinical trial dataset, published through Mendeley Data.

The original clinical trial enrolled 268 patients, of whom 254 were included in the modified intention-to-treat analysis. This project uses the dataset containing these 254 patient records.

| Dataset Characteristic | Details |
|---|---|
| Original trial participants | 268 |
| Patient records analysed | 254 |
| Original variables | 64 |
| Cleaned variables | 63 |
| Robotic surgery group (RPD) | 132 |
| Open surgery group (OPD) | 122 |
| Participating clinical sites | 6 |
| Study period | 2020–2024 |
| Data type | Real clinical trial data |
| Dataset licence | CC BY 4.0 |

**Data Source:** [PORTAL Clinical Trial Dataset](https://doi.org/10.17632/dd32z9ms3s.1)

---

## ✅ Key Dashboard Features

- 📈 Clinical KPI reporting
- 👥 Patient demographics
- 🤖 Surgical group comparison
- ⏱️ Operating time analysis
- 🏥 Postoperative length of stay analysis
- 🩸 Estimated blood loss analysis
- ⚠️ Major complication rate monitoring
- 🔄 Hospital readmission analysis
- 🎛️ Interactive Power BI filtering

---

## 🗂️ Project Components

### Python Data Cleaning

Python and Pandas were used to prepare the original clinical dataset for database import and analysis.

Data preparation included:

- Standardisation of column names
- Identification and removal of a verified duplicate column
- Missing-value handling
- Data type conversion
- Patient identifier validation
- Dataset integrity checks
- Export of cleaned data to CSV and Excel

All 254 patient records were retained. No missing clinical values were imputed.

**Data Cleaning Files:**

- [Python Cleaning Script](data-cleaning/clean_data.py)
- [Data Cleaning Report](data-cleaning/data_cleaning_report.md)
- [Column Mapping](data-cleaning/column_mapping.csv)

### SQL Database Development

The cleaned dataset was imported into a SQL Server database named `RoboticSurgeryAnalytics`.

The database contains a clinical outcomes table named `ClinicalOutcomes`, with a unique patient identifier as the primary key.

SQL scripts were developed to support:

- Database creation
- Data quality validation
- Patient demographic analysis
- Surgical performance analysis
- Patient safety and complication analysis
- Healthcare resource utilisation
- Quality of life analysis
- Surgical group comparisons
- Power BI reporting views

[View SQL Scripts](sql-files/)

### Data Quality Checks

Before dashboard development, data quality checks were performed to assess the completeness, consistency and integrity of the dataset.

| Validation Check | Result |
|---|---:|
| Total patient records | 254 |
| Unique patient identifiers | 254 |
| Duplicate patient identifiers | 0 |
| Duplicate columns removed | 1 |
| Missing-value markers converted to null | 475 |
| Final number of columns | 63 |

Two surgical group variables were retained because their recorded values differ for eight patients.

### Power BI Reporting

Power BI was connected directly to SQL Server to develop an interactive clinical outcomes dashboard.

DAX measures and visualisations were developed to report:

- Total patients
- Average patient age
- Average BMI
- Average operating time
- Average postoperative length of stay
- Average estimated blood loss
- Major complication rates
- Readmission rates

The dashboard uses consistent colour coding to distinguish open and robotic surgical groups.

---

## 🔎 Analysis & Findings

Descriptive analysis was carried out using the `surgery_group` variable to compare surgical performance and clinical outcomes between the two recorded surgical groups.

| Clinical Indicator | Open Surgery (OPD) | Robotic Surgery (RPD) |
|---|---:|---:|
| Total patients | 122 | 132 |
| Average operating time (mins) | 266.5 | 315.7 |
| Average postoperative stay (days) | 20.4 | 14.1 |
| Average estimated blood loss (mL) | 317.6 | 320.8 |
| Major complication rate | 13.9% | 11.4% |
| Readmission rate | 6.6% | 7.6% |

Major complications are defined using the dataset indicator for Clavien–Dindo grade IIIa or higher.

### Key Observations

- The robotic surgery group had a shorter average postoperative hospital stay.
- Average operating time was higher in the robotic surgery group.
- Average estimated blood loss was similar across both surgical groups.
- The observed major complication rate was lower in the robotic surgery group.
- The observed readmission rate was slightly higher in the robotic surgery group.

These findings represent descriptive comparisons of the available clinical data and should not be interpreted as evidence of statistical significance or clinical superiority.

---

## 🛠️ Tools Used

- Python
- Pandas
- Microsoft Excel
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Microsoft Power BI
- DAX
- GitHub

---

## 💡 Skills Demonstrated

- Python data cleaning and preprocessing
- Data transformation
- Data quality and integrity validation
- SQL database development
- SQL querying and aggregation
- SQL reporting views
- Exploratory data analysis
- Descriptive statistical analysis
- Healthcare data analytics
- Business intelligence reporting
- Power BI dashboard development
- DAX measure creation
- KPI reporting
- Data visualisation
- Technical documentation

---

## 📁 Repository Structure

| Folder / File | Purpose |
|---|---|
| data-cleaning | Python cleaning script, column mapping and data quality documentation |
| sql-files | SQL database creation, validation and analytical queries |
| images | Power BI dashboard screenshots |
| README.md | Project overview and documentation |

Patient-level data is not redistributed within this repository. The original dataset is available through the referenced Mendeley Data source.

---

## ⚠️ Project Limitations

This project is an independent data analytics portfolio project and does not constitute a formal clinical audit or clinical investigation.

The analysis is descriptive and does not establish statistical significance, causation or clinical superiority.

Two surgical group variables differ for eight patient records. Both variables have been retained, with the dashboard and reported findings using the `surgery_group` field.

The original PORTAL trial publication reports eight patients crossing between treatment groups. This may explain the discrepancy between the two surgical group variables.

Although the group counts correspond to the published modified intention-to-treat population, confirmation of the precise variable definitions would be required before undertaking further clinical interpretation.

The analysis does not adjust for patient characteristics, clinical risk factors or potential confounding variables.

---

## 📚 Data Source & References

### Clinical Research Dataset

Shen, B. (2026). PORTAL. Mendeley Data, Version 1.

- [PORTAL Clinical Trial Dataset](https://doi.org/10.17632/dd32z9ms3s.1)
- [Creative Commons Attribution 4.0 Licence](https://creativecommons.org/licenses/by/4.0/)

### Associated Research Publication

Jin, J. et al. (2026). Robotic versus open pancreatoduodenectomy (PORTAL): multicentre, single masked, phase 3, non-inferiority randomised controlled trial.

BMJ 2026;394:e319692.

- [View Research Publication](https://doi.org/10.1136/bmj-2026-319692)

The original clinical trial and dataset are credited to their respective researchers. This repository presents an independent descriptive analysis of the publicly available research data.
