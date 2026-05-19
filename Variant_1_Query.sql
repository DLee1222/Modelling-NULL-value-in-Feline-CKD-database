-- Add risk score column
ALTER TABLE "Variant_1".variant_1
ADD COLUMN IF NOT EXISTS risk_score INTEGER;

-- Calculate risk score
EXPLAIN ANALYZE
UPDATE "Variant_1".variant_1
SET risk_score = (
    CASE WHEN age = '>9' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(breed) = 'purebreed' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(heart_murmur) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(gallop_rhythm) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(arrhythmia) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(goitre) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(previous_exposure_to_lilies) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(previous_exposure_to_ethylene_glycol) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(previous_aki) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(hyperthyroidism) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(periodontal_disease) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(arthritis) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(cystitis_flutd) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(cardiomyopathy) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(retinopathy) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(cat_bite_abscess) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(polycystic_kidney_disease) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(pyelonephritis) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(hepatopathy) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(obesity) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(constipation) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(diabetes_mellitus) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(primary_aldosteronism) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(urethral_obstruction) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(felv_status) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(fiv_status) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN previous_exposure_to_nephrotoxic_drugs IS NOT NULL AND LOWER(previous_exposure_to_nephrotoxic_drugs) NOT IN ('unknown') THEN 1 ELSE 0 END +
    CASE WHEN nsaid_treatment IS NOT NULL AND LOWER(nsaid_treatment) NOT IN ('no records') THEN 1 ELSE 0 END
);

-- High risk + CKD
EXPLAIN ANALYZE
SELECT *
FROM "Variant_1".variant_1
WHERE risk_score >= 3
  AND "case" = 'Case';

-- Low risk + CKD
EXPLAIN ANALYZE
SELECT *
FROM "Variant_1".variant_1
WHERE risk_score < 3
  AND "case" = 'Case';

-- Insert new case
EXPLAIN ANALYZE
INSERT INTO "Variant_1".variant_1 (
    id, breed, age, sex, neuter, "case", date_of_diagnosis, reason_for_presentation,
    bcs_at_diagnosis_1_9, last_recorded_bcs_1_9, heart_murmur, vaccination,
    previous_exposure_to_nephrotoxic_drugs, previous_anaesthetic,
    previous_exposure_to_lilies, previous_exposure_to_ethylene_glycol, previous_aki,
    gallop_rhythm, date_first_detected, arrhythmia, date_first_detected_1,
    goitre, nsaid_treatment, date_of_last_exposure_to_drug, date_of_last_anaesthetic,
    felv_status, fiv_status,
    hm_first_recorded, grade_of_heart_murmur,
    hyperthyroidism, periodontal_disease, arthritis, cystitis_flutd,
    cardiomyopathy, retinopathy, cat_bite_abscess, polycystic_kidney_disease,
    pyelonephritis, hepatopathy, obesity, constipation,
    diabetes_mellitus, primary_aldosteronism, urethral_obstruction,
    risk_score
) VALUES (
    COALESCE(MAX(id), 0) + 1,
    'Purebreed',
    '>9',
    'Female',
    'Neutered',
    'Case',
    '2026-05-18',
    'Clinical signs',
    'Unknown',
    'Unknown',
    'Unknown',
    'Unknown',
    'Unknown',
    'Unknown',
    'Unknown',
    'Unknown',
    'Unknown',
    'No records',
    'No records',
    'No records',
    'No records',
    'No records',
    'No records',
    'No records',
    'No records',
    'Not tested',
    'Not tested',
    'no needed',
    'no needed',
    'False',
    'True',
    'False',
    'False',
    'False',
    'False',
    'False',
    'False',
    'False',
    'False',
    'False',
    'False',
    'False',
    'False',
    'False',
    3
);