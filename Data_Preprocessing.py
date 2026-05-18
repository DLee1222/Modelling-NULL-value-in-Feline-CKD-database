import pandas as pd
import numpy as np
import re

df = pd.read_csv('risk_factor_data.csv')

#Replace '?9" of age into >9
df = df.replace('?9', '>9')

#Remove tags
null_values = ['None recorded', 'Not recorded', 'Not tested', 'Not tested ', 'Unknown']
df.replace(null_values, np.nan, inplace=True)


#Change format of Date
date_cols = [
    'Date of diagnosis', 'HM first recorded', 'Date first detected',
    'Date of last exposure to drug', 'Date of last anaesthetic', 'Date first detected.1'
]
for col in date_cols:
    if col in df.columns:
        df[col] = pd.to_datetime(df[col], dayfirst=True, errors='coerce')

#Change float to int and obj to bool
int_cols = [
    'BCS at diagnosis (1-9)',
    'Last recorded BCS (1-9)',
    'Grade of heart murmur'
]

# 2. Define the columns for Boolean conversion
bool_cols = [
    'Heart Murmur', 'Gallop rhythm', 'Arrhythmia', 'Goitre',
    'FeLV status', 'FIV status', 'Previous exposure to lilies',
    'Previous exposure to ethylene glycol', 'Previous AKI', 'Previous anaesthetic'
]

bool_mapping = {
    'TRUE': True, 'FALSE': False,
    'YES': True, 'NO': False,
    'POSITIVE': True, 'NEGATIVE': False
}

def to_boolean(val):
    if pd.isna(val):
        return pd.NA
    s = str(val).strip().upper()
    return bool_mapping.get(s, pd.NA)


for col in int_cols:
    if col in df.columns:
        df[col] = pd.to_numeric(df[col], errors='coerce').astype('Int64')


for col in bool_cols:
    if col in df.columns:
        df[col] = df[col].apply(to_boolean).astype('boolean')

#Display data types to verify
print(df[int_cols + bool_cols].dtypes)

#Change attributes' name
def clean_column_name(col):
    c = col.strip()
    c = c.lower()
    c = c.replace('(', '').replace(')', '')
    c = c.replace('/', '_').replace('.', '_').replace('-', '_')
    c = re.sub(r'\s+', '_', c)
    c = re.sub(r'_+', '_', c)
    c = c.strip('_')
    return c

df.columns = [clean_column_name(col) for col in df.columns]

# Save
df.to_csv('cleaned_risk_factor_data.csv', index=False)