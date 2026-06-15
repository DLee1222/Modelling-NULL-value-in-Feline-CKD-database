# Modelling NULL value in Feline CKD risk factor database
This repository evaluates different strategies for modeling missing (NULL) values within a Feline Chronic Kidney Disease (CKD) risk factor database. The project investigates the query complexity (ease of writing/planning) and query latency (execution speed) to determine the ideal database design for supporting real-time clinical decision-making. 

Repository: https://github.com/DLee1222/Modelling-NULL-value-in-Feline-CKD-database.git

## Project Overview
Feline Chronic Kidney Disease (CKD) is highly prevalent, affecting roughly 40% of cats. Early diagnosis is a crucial prognostic factor, yet traditional clinical biomarkers (like serum creatinine) often reveal significant shifts only after 75% or more of renal function is lost. Building a long-term risk factor database helps veterinarians screen high-risk cohorts early.
However, real-world primary-care data collected across various clinics contains significant missing records due to differing documentation habits and data transfer loss. This project structures and evaluates three database architecture variants designed to resolve empty records and inconsistent data tagging.

## Dataset Description
The data was originally collected for the research of the primary-care practice of CKD in cats. This database is chosen because looking through the risk factors of CKD could help early diagnosis of CKD or prevent CKD. The original database contains anonymised electronic patient records(EPR) of patient demographics (species, breed, date of birth, sex, neutering status, bodyweight) and clinical data (free clinical text, VeNom33 diagnosis terms, and treatment fields) for 353,448 cats across 244 primary care clinics in the UK between 2012 and 2013. However, only 1251 cases that have gone through manual review from professional veterinarians are open to the public. There are a total of 44 risk factor attributes, including patient demographics, clinical history related to CKD, cardiac health indicators, treatment history, environmental factors, and comorbidities. The following table shows the broad classification of attributes. The attributes can be grouped into 8 different categories: patient demographic, clinical status, cardiac health, medical history and exposure, organ system comorbidities, infections/inflammation, chronic issues, and complications/genetics. These are all risk factors of CKD that could be an indicator of CKD diagnosis. 

| Classification | Attributes |
| :--- | :--- |
| Patient Information | ID, Breed, Age, Sex, Neuter |
| Clinical Status | Case, Date of diagnosis, Reason of Presentation, BCS at diagnosis, Last recorded BCS |
| Cardiac Health | Heart Murmur, HM first recorded, Grade of heart murmur, Gallop rhythm, Date first detected (for Gallop), Arrhythmia, Date first detected (for Arrhythmia) |
| Medical History & Exposure | Vaccination, Previous exposure to nephrotoxic drugs, NSAID treatment, Date of last exposure to drug, Previous anaesthetic, Date of last anaesthetic, Previous exposure to lilies, Previous exposure to ethylene glycol, Previous AKI |
| Organ system comorbidities | Hyperthyroidism, Cardiomyopathy, Hepatopathy |
| Infections/Inflammation | Periodontal disease, Cystitis/FLUTD, Pyelonephritis, Cat bite abscess |
| Chronic Issues | Arthritis, Obesity, Constipation, Diabetes Mellitus |
| Complication/Genetic | Polycystic kidney disease, Retinopathy, Primary Aldosteronism, Urethral obstruction |

## Variant Description
### Variant 0: Original Database (Baseline)
The raw table is imported without alterations except for minor data profiling optimization (converting misplaced strings to booleans and adjusting numeric data types). It leaves both classic NULLs and original uneven string tags in place.

### Variant 1: Multi-valued Logic
Extends standard 3-valued logic by completely standardizing missing fields into a strict system of four meaningful string tags to maximize semantic interpretability for clinical users.
* Unknown: Data state is unrecorded but theoretically obtainable via history taking.
* Not tested: Diagnostic evaluations that were explicitly not performed on the patient.
* No records: Evaluative fields that were never checked or recorded.
* No need: For date-driven conditional attributes that are mathematically irrelevant due to a negative parent test result.

### Variant 2: Structural Decomposition
Eliminates NULL parameters entirely by vertically decomposing sparse properties based on 6th Normal Form (6NF) concepts.
All tagged strings are cleared out back to standard NULLs.
The single table is broken out into 28 independent relation tables, utilizing the patient ID as the unifying Primary Key. Non-null disease indicators remain pinned to a central base_table

## Data Preparation Setup
### Python Version
```
Python 3.10.0
```

### Environment Setup
```
pip install -r requirements.txt
```

### Dataset Requirement
Download [risk_factor_data.csv](https://rvc-repository.worktribe.com/output/1383456) database provided by VetCompass and upload the dataset into the main directory 

## Running Queries
Datagrip 2025.3.5 and PostgreSQL 14.20 is used to run query files under query directory.

1. Create New Schema and named as “Variant_0”, Variant_1”, and “Variant_2”
2. Import Data from files to each  schema
3. Run each queries


## Repository Structure
```
├── Test Queries/             # Directory containing SQL benchmarking scripts
│   ├── Variant_0_Query.sql   # Baseline query tests on original data schema
│   ├── Variant_1_Query.sql   # Multi-valued logic schema queries
│   └── Variant_2_Query.sql   # Structural decomposition (6NF) queries
├── Variant_2/                # Directory containing tables for Variant 2
├── .gitignore.sql            # SQL-specific version control exclusions
├── cleaned_risk_factor_data.csv # Preprocessed database (Variant 0)
├── Data_Preprocessing.py     # Python script for initial cleansing and type formatting
├── Exploratory Data Analysis.py # Python script for EDA and tracking initial missingness patterns
├── LICENSE                   
├── README.md                 
├── requirement.txt           # Python package dependencies
├── risk_factor_data.csv   # Raw data
├── Variant1_prepare.py       # Python script for preparing Variant 1
├── Variant2_prepare.py       # Python script for preparing Variant 2
└── Variant_1.csv             # Variant 1 database for running query
```