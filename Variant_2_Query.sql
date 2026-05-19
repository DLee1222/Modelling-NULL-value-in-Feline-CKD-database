-- Add risk score column
ALTER TABLE "Variant_2".base_table
ADD COLUMN IF NOT EXISTS risk_score INTEGER;

-- Calculate risk score
EXPLAIN ANALYZE
UPDATE "Variant_2".base_table b
SET risk_score = (
    CASE WHEN LOWER(b.hyperthyroidism) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.periodontal_disease) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.arthritis) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.cystitis_flutd) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.cardiomyopathy) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.retinopathy) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.cat_bite_abscess) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.polycystic_kidney_disease) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.pyelonephritis) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.hepatopathy) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.obesity) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.constipation) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.diabetes_mellitus) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.primary_aldosteronism) = 'true' THEN 1 ELSE 0 END +
    CASE WHEN LOWER(b.urethral_obstruction) = 'true' THEN 1 ELSE 0 END +

    COALESCE((SELECT CASE WHEN age = '>9' THEN 1 ELSE 0 END FROM "Variant_2".attr_age t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN LOWER(breed) = 'purebreed' THEN 1 ELSE 0 END FROM "Variant_2".attr_breed t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN LOWER(felv_status) = 'true' THEN 1 ELSE 0 END FROM "Variant_2".attr_felv_status t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN LOWER(fiv_status) = 'true' THEN 1 ELSE 0 END FROM "Variant_2".attr_fiv_status t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN LOWER(heart_murmur) = 'true' THEN 1 ELSE 0 END FROM "Variant_2".attr_heart_murmur t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN LOWER(gallop_rhythm) = 'true' THEN 1 ELSE 0 END FROM "Variant_2".attr_gallop_rhythm t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN LOWER(arrhythmia) = 'true' THEN 1 ELSE 0 END FROM "Variant_2".attr_arrhythmia t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN LOWER(goitre) = 'true' THEN 1 ELSE 0 END FROM "Variant_2".attr_goitre t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN LOWER(previous_exposure_to_lilies) = 'true' THEN 1 ELSE 0 END FROM "Variant_2".attr_previous_exposure_to_lilies t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN LOWER(previous_exposure_to_ethylene_glycol) = 'true' THEN 1 ELSE 0 END FROM "Variant_2".attr_previous_exposure_to_ethylene_glycol t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN LOWER(previous_aki) = 'true' THEN 1 ELSE 0 END FROM "Variant_2".attr_previous_aki t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN previous_exposure_to_nephrotoxic_drugs IS NOT NULL AND LOWER(previous_exposure_to_nephrotoxic_drugs) NOT IN ('none', 'no', 'false', 'unknown', 'no records', 'not tested', 'no needed') THEN 1 ELSE 0 END FROM "Variant_2".attr_previous_exposure_to_nephrotoxic_drugs t WHERE t.id = b.id), 0) +
    COALESCE((SELECT CASE WHEN nsaid_treatment IS NOT NULL AND LOWER(nsaid_treatment) NOT IN ('none', 'no', 'false', 'unknown', 'no records', 'not tested', 'no needed') THEN 1 ELSE 0 END FROM "Variant_2".attr_nsaid_treatment t WHERE t.id = b.id), 0)
);

-- High risk +CKD
EXPLAIN ANALYZE
SELECT *
FROM "Variant_2".base_table
WHERE risk_score >= 3
  AND "case" = 'Case';


-- Low risk +CKD
EXPLAIN ANALYZE
SELECT *
FROM "Variant_2".base_table
WHERE risk_score < 3
  AND "case" = 'Case';

-- Insert new case
BEGIN;
EXPLAIN ANALYZE
INSERT INTO "Variant_2".base_table (
    id, "case", hyperthyroidism, periodontal_disease, arthritis, cystitis_flutd,
    cardiomyopathy, retinopathy, cat_bite_abscess, polycystic_kidney_disease,
    pyelonephritis, hepatopathy, obesity, constipation, diabetes_mellitus,
    primary_aldosteronism, urethral_obstruction, risk_score
)
SELECT
    COALESCE(MAX(id), 0) + 1,
    'Case', 'False', 'True', 'False', 'False',
    'False', 'False', 'False', 'False',
    'False', 'False', 'False', 'False', 'False',
    'False', 'False', 3
FROM "Variant_2".base_table;
INSERT INTO "Variant_2".attr_breed (id, breed) VALUES ((SELECT MAX(id) FROM "Variant_2".base_table), 'Purebreed');
INSERT INTO "Variant_2".attr_age (id, age) VALUES ((SELECT MAX(id) FROM "Variant_2".base_table), '>9');
INSERT INTO "Variant_2".attr_sex (id, sex) VALUES ((SELECT MAX(id) FROM "Variant_2".base_table), 'Female');
INSERT INTO "Variant_2".attr_neuter (id, neuter) VALUES ((SELECT MAX(id) FROM "Variant_2".base_table), 'Neutered');
INSERT INTO "Variant_2".attr_date_of_diagnosis (id, date_of_diagnosis) VALUES ((SELECT MAX(id) FROM "Variant_2".base_table), '2026-05-18');
INSERT INTO "Variant_2".attr_reason_for_presentation (id, reason_for_presentation) VALUES ((SELECT MAX(id) FROM "Variant_2".base_table), 'Clinical signs');
COMMIT;