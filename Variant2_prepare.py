import pandas as pd
import os
import re

#Create folder
target_dir = 'Variant_2'
if not os.path.exists(target_dir):
    os.makedirs(target_dir)


df_cleaned = pd.read_csv('cleaned_risk_factor_data.csv')

df_cleaned.columns = [col.strip() for col in df_cleaned.columns]

#Primary Key
pk = 'ID'

null_counts = df_cleaned.isnull().sum()
cols_with_nulls = null_counts[null_counts > 0].index.tolist()
cols_without_nulls = null_counts[null_counts == 0].index.tolist()

#Base Table: without NULLs
base_filename = os.path.join(target_dir, 'base_table.csv')
df_cleaned[cols_without_nulls].to_csv(base_filename, index=False)
print(f"Base table saved: {base_filename}")

#Attribute tables: with NULLs in seperate tables
for col in cols_with_nulls:
    sub_df = df_cleaned[[pk, col]].dropna(subset=[col])

    safe_name = re.sub(r'[^a-zA-Z0-9]', '_', col).lower()
    safe_name = re.sub(r'_+', '_', safe_name).strip('_')

    filename = os.path.join(target_dir, f'attr_{safe_name}.csv')
    sub_df.to_csv(filename, index=False)
    print(f"Attribute table saved: {filename}")
