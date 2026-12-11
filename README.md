# Hospital Readmission Prediction & Patient Risk Stratification

## Project Overview

Hospital readmissions are an important indicator of healthcare quality, continuity of care, and healthcare resource utilisation. Identifying patients at higher risk of readmission can help healthcare providers plan timely interventions, improve discharge planning, and support better patient outcomes.

This project aims to develop a machine learning-based approach to predict **30-day hospital readmission among patients with diabetes** and support patient risk stratification using historical hospital encounter data.

The project uses the **Diabetes 130-US Hospitals dataset**, which contains hospital encounter records for patients with diabetes across multiple US hospitals.

## Project Objectives

- Perform data quality assessment and exploratory data analysis (EDA).
- Identify patterns and factors associated with 30-day hospital readmission.
- Prepare and preprocess the dataset for predictive modelling.
- Develop machine learning models to predict 30-day readmission.
- Evaluate model performance using appropriate classification metrics.
- Explore patient risk stratification to identify high-risk patients.

## Dataset

**Dataset:** Diabetes 130-US Hospitals for Years 1999–2008

**Source:** UCI Machine Learning Repository

Dataset link: https://archive.ics.uci.edu/dataset/296/diabetes+130+us+hospitals+for+years+1999+2008

### Dataset Description

| Attribute | Description |
|---|---|
| Records | 101,766 hospital encounters |
| Variables | 50 original variables |
| Unique patients | 71,518 |
| Data type | Structured tabular data |
| Study population | Patients with diabetes |
| Outcome variable | Readmission status |

Each row represents a hospital encounter. A patient may have multiple encounters in the dataset.

### Key Variable Categories

- **Patient demographics:** Age, gender, race, weight.
- **Hospital admission information:** Admission type, admission source, discharge disposition.
- **Hospital utilisation:** Length of stay, number of procedures, medications, laboratory procedures.
- **Clinical information:** Diagnoses, number of diagnoses, glucose and HbA1c results.
- **Medication information:** Diabetes medication and medication changes.
- **Outcome:** Readmission status.

## Target Variable

The original `readmitted` variable contains three categories:

| Category | Meaning |
|---|---|
| `<30` | Readmitted within 30 days |
| `>30` | Readmitted after 30 days |
| `NO` | No recorded readmission |

For the binary prediction task, the target is defined as:

- `1` = Readmitted within 30 days (`<30`)
- `0` = No readmission within 30 days (`>30` or `NO`)

The original three-category variable will be retained for reference and descriptive analysis.

## Project Workflow

### Week 1: Data Understanding and Exploratory Data Analysis

- Dataset loading and initial inspection.
- Data structure and variable assessment.
- Data quality audit.
- Missing-value and placeholder assessment.
- Duplicate record identification.
- Numerical variable distribution and outlier assessment.
- Categorical variable frequency analysis.
- Exploratory visualisations.
- Preparation of a data dictionary and data quality report.

### Subsequent Project Stages

The planned analytical workflow includes:

1. Data cleaning and preprocessing.
2. Exploratory analysis of readmission patterns.
3. Feature engineering and feature selection.
4. Train-test split and model development.
5. Model evaluation and comparison.
6. Patient risk stratification.
7. Interpretation of findings and project documentation.

These stages will be updated as the project progresses.

## Week 1: Initial Data Quality Findings

The initial audit identified the following:

- 101,766 encounter records and 50 variables.
- 71,518 unique patients.
- No duplicate encounter IDs.
- No exact duplicate rows.
- Missing-value placeholders (`?`) were concentrated in `weight`, `medical_specialty`, and `payer_code`.
- The outcome variable showed an imbalance, with 11.16% of encounters resulting in readmission within 30 days.
- Several utilisation variables showed highly skewed distributions.

**Important:** The literal value `?` is treated as a missing-value placeholder. The category `None` in `max_glu_serum` and `A1Cresult` is retained as a valid recorded category during the initial audit.

## Technology Stack

| Tool / Library | Purpose |
|---|---|
| Python | Data analysis and modelling |
| Pandas | Data manipulation and analysis |
| NumPy | Numerical operations |
| Matplotlib | Data visualisation |
| Seaborn | Statistical visualisation |
| Scikit-learn | Machine learning and evaluation |
| SciPy | Statistical analysis |
| Statsmodels | Statistical modelling |
| Jupyter Notebook | Interactive analysis |
| SQL / MySQL | Data querying and analysis |
| GitHub | Version control and project documentation |

## Repository Structure

```text
Hospital-Readmission-Prediction/
│
├── data/
│   ├── raw/
│   │   └── diabetic_data.csv
│   └── processed/
│
├── notebooks/
│   └── Week1_EDA.ipynb
│
├── reports/
│   ├── Week1_Data_Quality_Report.docx
│   └── Hospital_Readmission_Data_Dictionary.docx
│
├── sql/
│
├── models/
│
├── outputs/
│
├── requirements.txt
└── README.md
```

*The folder structure may be updated as additional project components are developed.*

## Installation and Setup

### 1. Clone the repository

```bash
git clone https://github.com/drleena/hospital-readmission-prediction.git
```

### 2. Navigate to the project folder

```bash
cd Hospital-Readmission-Prediction
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Launch Jupyter Notebook

```bash
jupyter notebook
```

Open the notebook in the `notebooks` directory to explore the analysis.

## Evaluation Metrics

Because the outcome is imbalanced, model performance will not be assessed using accuracy alone.

The following metrics will be considered:

- Accuracy
- Precision
- Recall (Sensitivity)
- F1-score
- ROC-AUC
- PR-AUC
- Confusion matrix

Recall and precision will be particularly important when assessing the model's ability to identify patients at elevated risk of readmission.

## Important Analytical Considerations

- Multiple encounters may belong to the same patient.
- Patient-level separation between training and test data should be considered to reduce data leakage.
- Variables must be assessed for their availability at the intended prediction time.
- The outcome variable `readmitted` must not be included as a predictor.
- Discharge-related variables and medication information require careful review to avoid using information unavailable at the prediction point.
- Associations identified through EDA should be interpreted descriptively and not as evidence of causation.

## Expected Outcome

The intended outcome is a predictive model that can estimate the likelihood of 30-day hospital readmission and support patient risk stratification.

The project will also document the analytical decisions, data quality limitations, model performance, and implications for healthcare resource planning.

## Disclaimer

This is an educational and analytical project using a publicly available retrospective dataset. The model is not intended for direct clinical decision-making or deployment without further validation, clinical review, and assessment of generalisability.

## Author

**Leena Gaikwad**

Public Health | Epidemiology | Health Economics & Outcomes Research | Data Science

