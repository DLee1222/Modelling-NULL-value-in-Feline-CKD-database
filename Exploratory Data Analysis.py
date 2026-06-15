import pandas as pd
import numpy as np

df = pd.read_csv('cleaned_risk_factor_data.csv')

#Define risk factors
risk_cols = [
    'heart_murmur', 'gallop_rhythm', 'arrhythmia', 'goitre',
    'previous_exposure_to_nephrotoxic_drugs', 'nsaid_treatment',
    'previous_exposure_to_lilies', 'previous_exposure_to_ethylene_glycol', 'previous_aki',
    'hyperthyroidism', 'periodontal_disease', 'arthritis', 'cystitis_flutd',
    'cardiomyopathy', 'retinopathy', 'cat_bite_abscess', 'polycystic_kidney_disease',
    'pyelonephritis', 'hepatopathy', 'obesity', 'constipation', 'diabetes_mellitus',
    'primary_aldosteronism', 'urethral_obstruction',
    'felv_status', 'fiv_status'
]


#Calculate risk score: no. of risk factor + age over 9
def calculate_risk_score(row):
    score = 0

    if row['age'] == '>9':
        score += 1

    if isinstance(row['breed'], str) and row['breed'].lower() == 'purebreed':
        score += 1

    for col in risk_cols:
        val = row[col]
        if pd.isna(val):
            continue

        if val is True or val == 'True' or val == 'Yes' or (
                isinstance(val, str) and val.lower() in ['true', 'yes', 'positive']):
            score += 1

        elif col in ['nsaid_treatment', 'previous_exposure_to_nephrotoxic_drugs'] and isinstance(val,
                                                                                                 str) and val not in [
            'None', 'No', 'False', 'Unknown', 'No records', 'Not tested']:
            score += 1
    return score


df['risk_score'] = df.apply(calculate_risk_score, axis=1)

#Average risk score
overall_avg_risk = df['risk_score'].mean()
grouped_avg_risk = df.groupby('case')['risk_score'].mean()

case_avg_risk = grouped_avg_risk.get('Case', 0)
control_avg_risk = grouped_avg_risk.get('Control', 0)

print("[Average number of risk factors (Age Included)]")
print(f"• Overall: {overall_avg_risk:.2f}")
print(f"• CKD patients: {case_avg_risk:.2f}")
print(f"• Control patients: {control_avg_risk:.2f}")
print("===================================\n")

#Define hish risk as risk score >= 3
df['is_high_risk'] = df['risk_score'] >= 3

# High-risk patients with CKD
high_risk_ckd = df[df['is_high_risk'] & (df['case'] == 'Case')]

# Low-risk patients without CKD
low_risk_no_ckd = df[~df['is_high_risk'] & (df['case'] == 'Control')]

# High-risk patients without CKD
high_risk_no_ckd = df[df['is_high_risk'] & (df['case'] == 'Control')]

# Low-risk patients with CKD
low_risk_ckd = df[~df['is_high_risk'] & (df['case'] == 'Case')]

print("Number of cases per group")
print(f"1. High-risk + CKD: {len(high_risk_ckd)}")
print(f"2. Low-risk + No CKD: {len(low_risk_no_ckd)}")
print(f"3. High-risk + No CKD: {len(high_risk_no_ckd)}")
print(f"4. Low-risk + CKD: {len(low_risk_ckd)}")