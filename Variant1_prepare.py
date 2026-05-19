import pandas as pd
import numpy as np

df_cleaned = pd.read_csv('cleaned_risk_factor_data.csv')

unknown_cols = [
    'breed', 'age', 'sex', 'neuter', 'vaccination',
    'previous_exposure_to_nephrotoxic_drugs', 'previous_anaesthetic',
    'previous_exposure_to_lilies', 'previous_exposure_to_ethylene_glycol', 'previous_aki'
]

not_tested_cols = [
    'felv_status', 'fiv_status'
]

no_records_cols = [
    'reason_for_presentation', 'heart_murmur', 'gallop_rhythm',
    'arrhythmia', 'goitre', 'bcs_at_diagnosis_1_9',
    'last_recorded_bcs_1_9', 'hm_first_recorded', 'grade_of_heart_murmur',
    'nsaid_treatment', 'date_first_detected', 'date_first_detected_1',
    'date_of_last_exposure_to_drug', 'date_of_last_anaesthetic'
]


all_cols = list(set(unknown_cols + not_tested_cols + no_records_cols))
for col in all_cols:
    if col in df_cleaned.columns:
        df_cleaned[col] = df_cleaned[col].astype(object)

#'No need" tags
def is_false(val):
    return str(val).strip().upper() == 'FALSE'

def is_control(val):
    return str(val).strip().upper() == 'CONTROL'

df_cleaned.loc[df_cleaned['heart_murmur'].apply(is_false), ['hm_first_recorded', 'grade_of_heart_murmur']] = 'no needed'
df_cleaned.loc[df_cleaned['gallop_rhythm'].apply(is_false), 'date_first_detected'] = 'no needed'
df_cleaned.loc[df_cleaned['previous_anaesthetic'].apply(is_false), 'date_of_last_anaesthetic'] = 'no needed'
df_cleaned.loc[df_cleaned['arrhythmia'].apply(is_false), 'date_first_detected_1'] = 'no needed'
df_cleaned.loc[df_cleaned['case'].apply(is_control), 'date_of_diagnosis'] = 'no needed'

#Apply Tags
for col in unknown_cols:
    if col in df_cleaned.columns:
        df_cleaned[col] = df_cleaned[col].fillna('Unknown')

for col in not_tested_cols:
    if col in df_cleaned.columns:
        df_cleaned[col] = df_cleaned[col].fillna('Not tested')

for col in no_records_cols:
    if col in df_cleaned.columns:
        df_cleaned[col] = df_cleaned[col].fillna('No records')

#Save
df_cleaned.to_csv('Variant_1.csv', index=False)