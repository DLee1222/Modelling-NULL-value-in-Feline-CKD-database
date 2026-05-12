import pandas as pd
import numpy as np

df_cleaned = pd.read_csv('cleaned_risk_factor_data.csv')

unknown_cols = [
    'Breed', 'Age ', 'Sex', 'Neuter', 'Vaccination',
    'Previous exposure to nephrotoxic drugs', 'Previous anaesthetic',
    'Previous exposure to lilies', 'Previous exposure to ethylene glycol', 'Previous AKI'
]
not_tested_cols = ['FeLV status', 'FIV status']
no_records_cols = [
    'Reason for presentation', 'Heart Murmur', 'Gallop rhythm',
    'Arrhythmia', 'Goitre', 'BCS at diagnosis (1-9)',
    'Last recorded BCS (1-9)', 'HM first recorded', 'Grade of heart murmur',
    'NSAID treatment', 'Date first detected', 'Date first detected.1',
    'Date of last exposure to drug', 'Date of last anaesthetic'
]


all_cols = list(set(unknown_cols + not_tested_cols + no_records_cols))
for col in all_cols:
    if col in df_cleaned.columns:
        df_cleaned[col] = df_cleaned[col].astype(object)

#'No need" tags
def is_false(val):
    return str(val).strip().upper() == 'FALSE'


df_cleaned.loc[df_cleaned['Heart Murmur'].apply(is_false), ['HM first recorded', 'Grade of heart murmur']] = 'no needed'

df_cleaned.loc[df_cleaned['Gallop rhythm'].apply(is_false), 'Date first detected'] = 'no needed'

df_cleaned.loc[df_cleaned['Previous anaesthetic'].apply(is_false), 'Date of last anaesthetic'] = 'no needed'

df_cleaned.loc[df_cleaned['Arrhythmia'].apply(is_false), 'Date first detected.1'] = 'no needed'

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