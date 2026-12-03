# Diabetes-Readmission-Analysis
# Mizan — Diabetes Readmission Analytics Ecosystem

**From a patient’s uncertainty about insulin dosage to data-informed follow-up for patients and hospitals.**

Mizan is an end-to-end diabetes analytics project focused on identifying patterns associated with hospital readmission within 30 days of discharge. It brings together data engineering, exploratory analysis, business intelligence, machine learning, and a Streamlit web application to help turn historical encounter data into insights and decision-support workflows.

> **Project status:** Academic capstone / prototype. Mizan is not a medical device, does not replace a clinician, and has not been clinically validated. Medication-related outputs must not be used to make real treatment decisions.

## The problem

A patient managing diabetes may be uncertain about changing insulin dosage and concerned about returning to the emergency department. At the same time, hospitals need to identify patients who may benefit from closer follow-up after discharge. Mizan explores how historical encounter data can help surface risk patterns, care-quality gaps, and opportunities for targeted follow-up.

The project addresses two related questions:

1. Which patients are more likely to be readmitted within 30 days?
2. How can analysis be presented in a way that supports patient-level and hospital-level workflows?

## What Mizan includes

- **Data preparation and quality checks** in SQL Server, including missing-value review, cleanup of unusual values, type normalization, deduplication checks, and a cleaned analytical table.
- **Exploratory data analysis and feature engineering** in Python/Jupyter, including correlation analysis and a `total_prior_visits` feature combining inpatient, outpatient, and emergency visits.
- **Business intelligence** in Power BI, using a Star Schema, DAX calculations, and an interactive five-page dashboard.
- **Two machine-learning workflows:** an insulin-dosage recommendation model and an XGBoost model estimating 30-day readmission risk.
- **A Streamlit web application** with separate patient and hospital portals, organized around role-based access.

## Data

The report identifies the source as the **Diabetes 130-US Hospitals dataset (1999–2008)**. The project analysis covers:

| Dataset measure | Reported value |
| --- | ---: |
| Hospital encounters | 101,766 |
| Unique patients | 71,518 |
| Patients with more than one encounter | 16,773 |
| Columns after cleaning | 47 |
| Total length-of-stay days | 447,362 |
| Average length of stay | 4.40 days |

The data are historical and come from a U.S. hospital dataset; they are **not data from an Egyptian hospital**. The results should not be assumed to transfer to another hospital or population without additional evaluation.

### Data-quality work

The report describes missing values, unusual placeholder values such as `?`, and mixed data types, including numeric values stored as text and `BIT` fields. The team reports verifying that all 101,766 encounter rows were retained after cleaning and that duplicate encounters were not present in the cleaned result.

The readmission target is defined around a return within 30 days of discharge. The report also describes a derived `Is_Early_Readmission` field for readmissions within 30 days.

## Methodology and tools

| Stage | Tools | Work performed |
| --- | --- | --- |
| Data cleaning and warehouse preparation | SQL Server, T-SQL | Data-quality checks, cleaning, type handling, views, CTEs, and analytical tables |
| Exploratory analysis | Python, Jupyter | Correlation analysis, patient/encounter exploration, and feature engineering |
| Business intelligence | Power BI, DAX | Star Schema data model, measures, KPIs, filters, and interactive dashboard |
| Machine learning | XGBoost and insulin-dosage model | Readmission-risk estimation and dosage recommendation workflow |
| Application | Streamlit | Patient and hospital portals with role-based access |

### Power BI model and dashboard

The Power BI model is organized around `Fact_Encounter`, with dimension tables for patient, admission type/source, discharge, and medication. The report also describes a bridge/fact table, `Fact_Encounter_Medication`, for medication-level encounter data.

The Star Schema is used to make analytical relationships easier to follow and to support reusable measures. Examples of reported DAX measures include:

- `Adjusted Readmission Rate`
- `High Risk Readmission Rate`
- `A1C Testing Rate`
- `Medication Change Percentage`
- `Avg Length of Stay`

The five dashboard pages are **Overview**, **Risk Analysis**, **Readmissions**, **Medication**, and **Quality Metrics**. The report describes filters for gender and age group, with a medication filter on the Medication page.

### Machine-learning workflows

**Insulin Dosage model** — The report describes a model that uses 14 indicators, including glucose, insulin, weight, sleep, and food-related inputs, to return one of three recommendation classes: increase, decrease, or maintain the dosage. The reported accuracy is **98%**. The report does not provide enough detail in the summary to independently assess the evaluation protocol, dataset split, class balance, or external validation; those details should be confirmed before interpreting the metric.

**Readmission Risk model** — The report describes an **XGBoost** model that estimates the probability of a patient returning within 30 days. Its intended workflow is to help identify higher-risk patients for follow-up by a Case Manager. Reported inputs include prior visits, diagnoses, A1C, and medications.

### Streamlit application

The prototype presents two role-based portals:

- **Patient Portal:** glucose reading entry, a daily glucose-variability curve, dosage recommendation output, and a report for the clinician.
- **Hospital Portal:** KPIs, risk distribution, a High Risk patient list, and ROI estimates for interventions.

The app is a decision-support prototype. The report lists integration with hospital systems and glucose-monitoring devices as future work, not completed capabilities.

## Selected findings

The following figures are reported in the project report. They describe patterns or estimates in the project analysis; they should not be interpreted as proof of causation or guaranteed outcomes.

- **Risk concentration:** the report states that 25% of patients classified as High Risk account for 69.5% of readmissions.
- **A1C testing gap:** 83% of eligible encounters reportedly left without an A1C test; the associated cost estimate is approximately **$6.6 million**.
- **Medication change and follow-up:** medication changes without follow-up are reported as being associated with a **1.2 percentage-point** increase in readmission rate and an estimated **$2.8 million** cost in one hospital dataset.
- **Comorbidity and length of stay:** the report notes that patients with around seven comorbidities have a longer stay; the Critical risk category averages 6.40 days versus 1.98 days for the Low category.
- **Risk-group comparison:** the dashboard reports 30-day readmission rates of 24.2% for High Risk patients and 8.8% for Low Risk patients.

### Interpreting reported metrics

Some readmission figures in the report use different denominators. For example, the report distinguishes an **11.16% SQL baseline calculated across all encounters** from an **11.39% Power BI rate calculated across eligible encounters**. Risk classification also differs by analysis: the SQL High Risk rule uses explicit thresholds, while Power BI Risk Category is based on Risk Points. Use the denominator and risk definition attached to a metric when comparing results.

## Financial scenario analysis

The report estimates potential savings using a **what-if scenario**, not observed savings. Its conservative scenario assumes **1,865 fewer readmissions × $5,000 per readmission = $9.33 million**. The $5,000 cost is an assumption used for modeling, not a verified hospital reimbursement or cost figure.

The report also shows moderate and optimistic scenarios. These depend on the assumed reduction in readmissions and the same per-case cost. They should be described as modeled scenarios, not realized ROI or a forecast guaranteed by deployment.

## Limitations and responsible use

- The data are historical (1999–2008) and from a U.S. source, not an Egyptian hospital.
- The $5,000 cost per readmission is a modeling assumption; actual costs should be confirmed with hospital finance and operations teams.
- The reported 98% dosage-model accuracy requires full evaluation details and independent clinical validation.
- Correlation and association do not establish causation.
- The project report does not describe a prospective clinical trial or deployment in routine care.
- The application is a decision-support prototype; the final clinical decision must remain with a qualified clinician.

## Future work

The report proposes the following next steps:

1. Run a pilot using data from an Egyptian hospital.
2. Validate both models with appropriate external and clinical review.
3. Integrate the application with glucose-monitoring devices and, where authorized, hospital systems.
4. Add automated notifications for Case Managers.
5. Monitor model performance and retrain periodically where justified.
6. Replace the assumed per-readmission cost with locally verified cost data.

## Team

The report credits the project to:

- **Bassant Yasser Abu El Atta** — Team Leader
- **Shaheenaz Abdel Azim** — Data investigation / analysis
- **Mohamed Sameh** — Visualization
- **Osama Ahmed Fawzy** — Data cleaning

**Supervisor:** Abdelrahamn Elashry  
**Program:** Data Analysis Diploma, MEC Academy  
**Report date:** December 2026

## Sources

- **IDF Diabetes Atlas** — cited in the project report for global, Egypt, and MENA diabetes estimates.
- **Diabetes 130-US Hospitals dataset (1999–2008)** — cited in the project report as the encounter-data source.
- Project deliverables described in the report: SQL scripts, `Diabetes.ipynb`, Power BI dashboard, and Mizan Streamlit application.

> Add the exact dataset citation/URL, IDF edition and links, repository structure, installation instructions, and model-evaluation details here when those are confirmed in the repository. No repository URL or runnable entrypoint was supplied with the report.
