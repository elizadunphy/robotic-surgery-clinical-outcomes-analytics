USE [RoboticSurgeryAnalytics];
GO
SET NOCOUNT ON;

-- Compare imported data with aggregate reference values calculated from the cleaned CSV.
-- This detects many conversion/rounding errors, but is not a row-by-row equality proof.
SELECT COUNT(*) AS total_records, COUNT(DISTINCT patient_id) AS unique_patients,
       (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='ClinicalOutcomes') AS total_columns
FROM dbo.ClinicalOutcomes;

SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, NUMERIC_PRECISION, NUMERIC_SCALE, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='ClinicalOutcomes' ORDER BY ORDINAL_POSITION;

DECLARE @expected TABLE (column_name sysname, null_count int, min_value decimal(38,8), max_value decimal(38,8), sum_value decimal(38,8), tolerance decimal(18,8));
INSERT INTO @expected VALUES
    ('patient_id', 0, 1, 254, 32385, 0.00001),
    ('sex', 0, 0, 1, 93, 0.00001),
    ('age', 0, 26, 80, 15779, 0.00001),
    ('bmi_value', 0, 15.0, 31.8, 5863.87, 0.00001),
    ('hypertension', 0, 0, 1, 111, 0.00001),
    ('diabetes', 0, 0, 1, 51, 0.00001),
    ('heart_disease', 0, 0, 1, 25, 0.00001),
    ('score_of_asa', 0, 1, 3, 525, 0.00001),
    ('pd_diameter', 0, 0.9, 15.0, 1007.6, 0.00001),
    ('pbd', 0, 0, 1, 72, 0.00001),
    ('preoperative_cbd_stent', 0, 0, 1, 31, 0.00001),
    ('preoperative_ptcd', 0, 0, 1, 41, 0.00001),
    ('albumin', 0, 28.0, 75.0, 10195.3, 0.00001),
    ('bilirubin', 0, 4.8, 546.8, 19407.61, 0.00001),
    ('final_pathology', 0, 1, 3, 337, 0.00001),
    ('preoperative_diagnosis_pdac', 0, 0, 1, 121, 0.00001),
    ('operative_time_mins', 0, 90, 628, 74181, 0.00001),
    ('estimated_blood_loss_ml', 0, 50, 4000, 81100, 0.00001),
    ('intraoperative_transfusion', 0, 0, 1, 51, 0.00001),
    ('tumor_size_mm', 0, 4, 65, 6890, 0.00001),
    ('number_of_harvested_regional_lymph_nodes', 0, 1, 55, 4488, 0.00001),
    ('positive_lns', 0, 0, 17, 291, 0.00001),
    ('r0_resection_margin_status', 0, 0, 1, 3, 0.00001),
    ('recovery_time_day', 0, 4, 90, 3688, 0.00001),
    ('o_censor', 0, 0, 1, 248, 0.00001),
    ('censor4', 0, 0, 2, 256, 0.00001),
    ('pdd', 0, 0, 1, 139, 0.00001),
    ('pda', 0, 0, 1, 121, 0.00001),
    ('bmi_binary_code', 0, 0, 1, 70, 0.00001),
    ('pp', 0, 0, 1, 240, 0.00001),
    ('eq_5d_utility_index_baseline', 0, 0.651, 1.0, 237.909, 0.00001),
    ('eq_5d_utility_index_30day', 0, -0.184, 1.0, 214.413, 0.00001),
    ('eq_5d_utility_index_90day', 1, -0.007, 1.0, 237.699, 0.00001),
    ('eq_5d_utility_index_180day', 2, 0.0, 1.0, 236.466, 0.00001),
    ('index_admission_los', 0, 10, 192, 5997, 0.00001),
    ('preoperative_los', 0, 1, 32, 1643, 0.00001),
    ('postoperative_los', 0, 1, 187, 4354, 0.00001),
    ('readmission_los', 236, 3, 14, 125, 0.00001),
    ('overall_los', 0, 10, 192, 6122, 0.00001),
    ('index_cost', 0, 55963.56, 826644.89, 32877044.59, 0.005),
    ('preoperative_cost', 0, 2674.0, 49996.08, 3552421.63, 0.005),
    ('postoperative_cost', 0, 51226.56, 802421.87, 29324622.96, 0.005),
    ('readmission_cost', 236, 5063.21, 21869.89, 257078.34, 0.005),
    ('total_cost', 0, 55963.56, 826644.89, 33134122.93, 0.005),
    ('popf_b_c', 0, 0, 1, 49, 0.00001),
    ('dge', 0, 0, 1, 23, 0.00001),
    ('bile_leak', 0, 0, 1, 6, 0.00001),
    ('gi_leak', 0, 0, 1, 2, 0.00001),
    ('bleeding', 0, 0, 1, 13, 0.00001),
    ('surgical_site_infection', 0, 0, 1, 23, 0.00001),
    ('chyle_leak', 0, 0, 1, 3, 0.00001),
    ('reoperation', 0, 0, 1, 4, 0.00001),
    ('mortality_30_day', 0, 0, 1, 2, 0.00001),
    ('mortality_90_day', 0, 0, 1, 4, 0.00001),
    ('readmission', 0, 0, 1, 18, 0.00001),
    ('intestinal_obstruction', 0, 0, 1, 1, 0.00001),
    ('pneumothorax', 0, 0, 1, 1, 0.00001),
    ('cci', 0, 0.0, 100.0, 2427.78370746951098, 0.00001),
    ('at_least_1_event', 0, 0, 1, 85, 0.00001),
    ('morbidity_30_day_max_grade', 0, 0, 5, 202, 0.00001),
    ('clavien_dindo_ge_iiia', 0, 0, 1, 32, 0.00001);

;WITH actual AS (
SELECT 'patient_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([patient_id]) AS null_count, COUNT_BIG([patient_id])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [patient_id])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [patient_id])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [patient_id])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [patient_id])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'sex' AS column_name, COUNT_BIG(*)-COUNT_BIG([sex]) AS null_count, COUNT_BIG([sex])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [sex])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [sex])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [sex])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [sex])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'age' AS column_name, COUNT_BIG(*)-COUNT_BIG([age]) AS null_count, COUNT_BIG([age])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [age])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [age])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [age])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [age])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'bmi_value' AS column_name, COUNT_BIG(*)-COUNT_BIG([bmi_value]) AS null_count, COUNT_BIG([bmi_value])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [bmi_value])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [bmi_value])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [bmi_value])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [bmi_value])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'hypertension' AS column_name, COUNT_BIG(*)-COUNT_BIG([hypertension]) AS null_count, COUNT_BIG([hypertension])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [hypertension])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [hypertension])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [hypertension])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [hypertension])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'diabetes' AS column_name, COUNT_BIG(*)-COUNT_BIG([diabetes]) AS null_count, COUNT_BIG([diabetes])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [diabetes])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [diabetes])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [diabetes])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [diabetes])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'heart_disease' AS column_name, COUNT_BIG(*)-COUNT_BIG([heart_disease]) AS null_count, COUNT_BIG([heart_disease])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [heart_disease])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [heart_disease])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [heart_disease])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [heart_disease])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'score_of_asa' AS column_name, COUNT_BIG(*)-COUNT_BIG([score_of_asa]) AS null_count, COUNT_BIG([score_of_asa])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [score_of_asa])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [score_of_asa])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [score_of_asa])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [score_of_asa])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'pd_diameter' AS column_name, COUNT_BIG(*)-COUNT_BIG([pd_diameter]) AS null_count, COUNT_BIG([pd_diameter])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [pd_diameter])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [pd_diameter])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [pd_diameter])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [pd_diameter])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'pbd' AS column_name, COUNT_BIG(*)-COUNT_BIG([pbd]) AS null_count, COUNT_BIG([pbd])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [pbd])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [pbd])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [pbd])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [pbd])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'preoperative_cbd_stent' AS column_name, COUNT_BIG(*)-COUNT_BIG([preoperative_cbd_stent]) AS null_count, COUNT_BIG([preoperative_cbd_stent])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [preoperative_cbd_stent])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [preoperative_cbd_stent])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [preoperative_cbd_stent])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [preoperative_cbd_stent])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'preoperative_ptcd' AS column_name, COUNT_BIG(*)-COUNT_BIG([preoperative_ptcd]) AS null_count, COUNT_BIG([preoperative_ptcd])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [preoperative_ptcd])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [preoperative_ptcd])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [preoperative_ptcd])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [preoperative_ptcd])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'albumin' AS column_name, COUNT_BIG(*)-COUNT_BIG([albumin]) AS null_count, COUNT_BIG([albumin])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [albumin])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [albumin])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [albumin])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [albumin])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'bilirubin' AS column_name, COUNT_BIG(*)-COUNT_BIG([bilirubin]) AS null_count, COUNT_BIG([bilirubin])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [bilirubin])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [bilirubin])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [bilirubin])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [bilirubin])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'final_pathology' AS column_name, COUNT_BIG(*)-COUNT_BIG([final_pathology]) AS null_count, COUNT_BIG([final_pathology])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [final_pathology])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [final_pathology])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [final_pathology])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [final_pathology])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'preoperative_diagnosis_pdac' AS column_name, COUNT_BIG(*)-COUNT_BIG([preoperative_diagnosis_pdac]) AS null_count, COUNT_BIG([preoperative_diagnosis_pdac])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [preoperative_diagnosis_pdac])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [preoperative_diagnosis_pdac])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [preoperative_diagnosis_pdac])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [preoperative_diagnosis_pdac])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'operative_time_mins' AS column_name, COUNT_BIG(*)-COUNT_BIG([operative_time_mins]) AS null_count, COUNT_BIG([operative_time_mins])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [operative_time_mins])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [operative_time_mins])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [operative_time_mins])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [operative_time_mins])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'estimated_blood_loss_ml' AS column_name, COUNT_BIG(*)-COUNT_BIG([estimated_blood_loss_ml]) AS null_count, COUNT_BIG([estimated_blood_loss_ml])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [estimated_blood_loss_ml])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [estimated_blood_loss_ml])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [estimated_blood_loss_ml])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [estimated_blood_loss_ml])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'intraoperative_transfusion' AS column_name, COUNT_BIG(*)-COUNT_BIG([intraoperative_transfusion]) AS null_count, COUNT_BIG([intraoperative_transfusion])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [intraoperative_transfusion])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [intraoperative_transfusion])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [intraoperative_transfusion])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [intraoperative_transfusion])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'tumor_size_mm' AS column_name, COUNT_BIG(*)-COUNT_BIG([tumor_size_mm]) AS null_count, COUNT_BIG([tumor_size_mm])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [tumor_size_mm])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [tumor_size_mm])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [tumor_size_mm])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [tumor_size_mm])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'number_of_harvested_regional_lymph_nodes' AS column_name, COUNT_BIG(*)-COUNT_BIG([number_of_harvested_regional_lymph_nodes]) AS null_count, COUNT_BIG([number_of_harvested_regional_lymph_nodes])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [number_of_harvested_regional_lymph_nodes])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [number_of_harvested_regional_lymph_nodes])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [number_of_harvested_regional_lymph_nodes])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [number_of_harvested_regional_lymph_nodes])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'positive_lns' AS column_name, COUNT_BIG(*)-COUNT_BIG([positive_lns]) AS null_count, COUNT_BIG([positive_lns])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [positive_lns])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [positive_lns])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [positive_lns])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [positive_lns])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'r0_resection_margin_status' AS column_name, COUNT_BIG(*)-COUNT_BIG([r0_resection_margin_status]) AS null_count, COUNT_BIG([r0_resection_margin_status])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [r0_resection_margin_status])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [r0_resection_margin_status])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [r0_resection_margin_status])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [r0_resection_margin_status])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'recovery_time_day' AS column_name, COUNT_BIG(*)-COUNT_BIG([recovery_time_day]) AS null_count, COUNT_BIG([recovery_time_day])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [recovery_time_day])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [recovery_time_day])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [recovery_time_day])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [recovery_time_day])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'o_censor' AS column_name, COUNT_BIG(*)-COUNT_BIG([o_censor]) AS null_count, COUNT_BIG([o_censor])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [o_censor])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [o_censor])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [o_censor])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [o_censor])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'censor4' AS column_name, COUNT_BIG(*)-COUNT_BIG([censor4]) AS null_count, COUNT_BIG([censor4])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [censor4])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [censor4])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [censor4])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [censor4])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'pdd' AS column_name, COUNT_BIG(*)-COUNT_BIG([pdd]) AS null_count, COUNT_BIG([pdd])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [pdd])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [pdd])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [pdd])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [pdd])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'pda' AS column_name, COUNT_BIG(*)-COUNT_BIG([pda]) AS null_count, COUNT_BIG([pda])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [pda])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [pda])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [pda])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [pda])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'bmi_binary_code' AS column_name, COUNT_BIG(*)-COUNT_BIG([bmi_binary_code]) AS null_count, COUNT_BIG([bmi_binary_code])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [bmi_binary_code])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [bmi_binary_code])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [bmi_binary_code])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [bmi_binary_code])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'pp' AS column_name, COUNT_BIG(*)-COUNT_BIG([pp]) AS null_count, COUNT_BIG([pp])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [pp])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [pp])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [pp])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [pp])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'eq_5d_utility_index_baseline' AS column_name, COUNT_BIG(*)-COUNT_BIG([eq_5d_utility_index_baseline]) AS null_count, COUNT_BIG([eq_5d_utility_index_baseline])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_baseline])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_baseline])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_baseline])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_baseline])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'eq_5d_utility_index_30day' AS column_name, COUNT_BIG(*)-COUNT_BIG([eq_5d_utility_index_30day]) AS null_count, COUNT_BIG([eq_5d_utility_index_30day])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_30day])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_30day])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_30day])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_30day])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'eq_5d_utility_index_90day' AS column_name, COUNT_BIG(*)-COUNT_BIG([eq_5d_utility_index_90day]) AS null_count, COUNT_BIG([eq_5d_utility_index_90day])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_90day])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_90day])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_90day])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_90day])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'eq_5d_utility_index_180day' AS column_name, COUNT_BIG(*)-COUNT_BIG([eq_5d_utility_index_180day]) AS null_count, COUNT_BIG([eq_5d_utility_index_180day])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_180day])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_180day])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_180day])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [eq_5d_utility_index_180day])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'index_admission_los' AS column_name, COUNT_BIG(*)-COUNT_BIG([index_admission_los]) AS null_count, COUNT_BIG([index_admission_los])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [index_admission_los])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [index_admission_los])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [index_admission_los])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [index_admission_los])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'preoperative_los' AS column_name, COUNT_BIG(*)-COUNT_BIG([preoperative_los]) AS null_count, COUNT_BIG([preoperative_los])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [preoperative_los])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [preoperative_los])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [preoperative_los])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [preoperative_los])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'postoperative_los' AS column_name, COUNT_BIG(*)-COUNT_BIG([postoperative_los]) AS null_count, COUNT_BIG([postoperative_los])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [postoperative_los])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [postoperative_los])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [postoperative_los])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [postoperative_los])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'readmission_los' AS column_name, COUNT_BIG(*)-COUNT_BIG([readmission_los]) AS null_count, COUNT_BIG([readmission_los])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [readmission_los])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [readmission_los])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [readmission_los])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [readmission_los])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'overall_los' AS column_name, COUNT_BIG(*)-COUNT_BIG([overall_los]) AS null_count, COUNT_BIG([overall_los])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [overall_los])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [overall_los])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [overall_los])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [overall_los])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'index_cost' AS column_name, COUNT_BIG(*)-COUNT_BIG([index_cost]) AS null_count, COUNT_BIG([index_cost])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [index_cost])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [index_cost])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [index_cost])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [index_cost])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'preoperative_cost' AS column_name, COUNT_BIG(*)-COUNT_BIG([preoperative_cost]) AS null_count, COUNT_BIG([preoperative_cost])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [preoperative_cost])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [preoperative_cost])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [preoperative_cost])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [preoperative_cost])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'postoperative_cost' AS column_name, COUNT_BIG(*)-COUNT_BIG([postoperative_cost]) AS null_count, COUNT_BIG([postoperative_cost])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [postoperative_cost])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [postoperative_cost])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [postoperative_cost])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [postoperative_cost])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'readmission_cost' AS column_name, COUNT_BIG(*)-COUNT_BIG([readmission_cost]) AS null_count, COUNT_BIG([readmission_cost])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [readmission_cost])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [readmission_cost])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [readmission_cost])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [readmission_cost])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'total_cost' AS column_name, COUNT_BIG(*)-COUNT_BIG([total_cost]) AS null_count, COUNT_BIG([total_cost])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [total_cost])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [total_cost])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [total_cost])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [total_cost])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'popf_b_c' AS column_name, COUNT_BIG(*)-COUNT_BIG([popf_b_c]) AS null_count, COUNT_BIG([popf_b_c])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [popf_b_c])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [popf_b_c])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [popf_b_c])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [popf_b_c])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'dge' AS column_name, COUNT_BIG(*)-COUNT_BIG([dge]) AS null_count, COUNT_BIG([dge])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [dge])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [dge])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [dge])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [dge])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'bile_leak' AS column_name, COUNT_BIG(*)-COUNT_BIG([bile_leak]) AS null_count, COUNT_BIG([bile_leak])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [bile_leak])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [bile_leak])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [bile_leak])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [bile_leak])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'gi_leak' AS column_name, COUNT_BIG(*)-COUNT_BIG([gi_leak]) AS null_count, COUNT_BIG([gi_leak])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [gi_leak])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [gi_leak])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [gi_leak])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [gi_leak])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'bleeding' AS column_name, COUNT_BIG(*)-COUNT_BIG([bleeding]) AS null_count, COUNT_BIG([bleeding])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [bleeding])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [bleeding])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [bleeding])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [bleeding])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'surgical_site_infection' AS column_name, COUNT_BIG(*)-COUNT_BIG([surgical_site_infection]) AS null_count, COUNT_BIG([surgical_site_infection])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [surgical_site_infection])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [surgical_site_infection])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [surgical_site_infection])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [surgical_site_infection])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'chyle_leak' AS column_name, COUNT_BIG(*)-COUNT_BIG([chyle_leak]) AS null_count, COUNT_BIG([chyle_leak])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [chyle_leak])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [chyle_leak])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [chyle_leak])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [chyle_leak])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'reoperation' AS column_name, COUNT_BIG(*)-COUNT_BIG([reoperation]) AS null_count, COUNT_BIG([reoperation])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [reoperation])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [reoperation])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [reoperation])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [reoperation])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'mortality_30_day' AS column_name, COUNT_BIG(*)-COUNT_BIG([mortality_30_day]) AS null_count, COUNT_BIG([mortality_30_day])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [mortality_30_day])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [mortality_30_day])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [mortality_30_day])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [mortality_30_day])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'mortality_90_day' AS column_name, COUNT_BIG(*)-COUNT_BIG([mortality_90_day]) AS null_count, COUNT_BIG([mortality_90_day])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [mortality_90_day])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [mortality_90_day])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [mortality_90_day])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [mortality_90_day])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'readmission' AS column_name, COUNT_BIG(*)-COUNT_BIG([readmission]) AS null_count, COUNT_BIG([readmission])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [readmission])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [readmission])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [readmission])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [readmission])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'intestinal_obstruction' AS column_name, COUNT_BIG(*)-COUNT_BIG([intestinal_obstruction]) AS null_count, COUNT_BIG([intestinal_obstruction])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [intestinal_obstruction])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [intestinal_obstruction])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [intestinal_obstruction])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [intestinal_obstruction])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'pneumothorax' AS column_name, COUNT_BIG(*)-COUNT_BIG([pneumothorax]) AS null_count, COUNT_BIG([pneumothorax])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [pneumothorax])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [pneumothorax])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [pneumothorax])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [pneumothorax])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'cci' AS column_name, COUNT_BIG(*)-COUNT_BIG([cci]) AS null_count, COUNT_BIG([cci])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [cci])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [cci])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [cci])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [cci])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'at_least_1_event' AS column_name, COUNT_BIG(*)-COUNT_BIG([at_least_1_event]) AS null_count, COUNT_BIG([at_least_1_event])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [at_least_1_event])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [at_least_1_event])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [at_least_1_event])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [at_least_1_event])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'morbidity_30_day_max_grade' AS column_name, COUNT_BIG(*)-COUNT_BIG([morbidity_30_day_max_grade]) AS null_count, COUNT_BIG([morbidity_30_day_max_grade])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [morbidity_30_day_max_grade])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [morbidity_30_day_max_grade])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [morbidity_30_day_max_grade])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [morbidity_30_day_max_grade])) AS sum_value FROM dbo.ClinicalOutcomes
UNION ALL
SELECT 'clavien_dindo_ge_iiia' AS column_name, COUNT_BIG(*)-COUNT_BIG([clavien_dindo_ge_iiia]) AS null_count, COUNT_BIG([clavien_dindo_ge_iiia])-COUNT_BIG(TRY_CONVERT(decimal(28,8), [clavien_dindo_ge_iiia])) AS conversion_failures, MIN(TRY_CONVERT(decimal(28,8), [clavien_dindo_ge_iiia])) AS min_value, MAX(TRY_CONVERT(decimal(28,8), [clavien_dindo_ge_iiia])) AS max_value, SUM(TRY_CONVERT(decimal(28,8), [clavien_dindo_ge_iiia])) AS sum_value FROM dbo.ClinicalOutcomes
)
SELECT e.column_name, e.null_count AS expected_nulls, a.null_count AS actual_nulls,
       a.conversion_failures, e.min_value AS expected_min, a.min_value AS actual_min,
       e.max_value AS expected_max, a.max_value AS actual_max,
       e.sum_value AS expected_sum, a.sum_value AS actual_sum,
       CASE WHEN a.null_count=e.null_count AND a.conversion_failures=0
                 AND ABS(a.min_value-e.min_value)<=e.tolerance
                 AND ABS(a.max_value-e.max_value)<=e.tolerance
                 AND ABS(a.sum_value-e.sum_value)<=e.tolerance
            THEN 'PASS' ELSE 'REVIEW' END AS validation_status
FROM @expected e LEFT JOIN actual a ON e.column_name=a.column_name
ORDER BY validation_status DESC, e.column_name;

-- All four cross-tab counts must match (includes both text fields).
;WITH expected AS (
 SELECT * FROM (VALUES ('RPD','RPD',127),('RPD','OPD',5),('OPD','RPD',3),('OPD','OPD',119)) v(surgery_group,tre,expected_count)
), actual AS (
 SELECT surgery_group,tre,COUNT(*) AS actual_count FROM dbo.ClinicalOutcomes GROUP BY surgery_group,tre
)
SELECT COALESCE(e.surgery_group,a.surgery_group) AS surgery_group, COALESCE(e.tre,a.tre) AS tre,
 e.expected_count,a.actual_count,CASE WHEN e.expected_count=a.actual_count THEN 'PASS' ELSE 'REVIEW' END AS validation_status
FROM expected e FULL JOIN actual a ON e.surgery_group=a.surgery_group AND e.tre=a.tre;

-- Verify the primary key and structural null consistency.
SELECT kc.name AS primary_key_name,c.name AS key_column
FROM sys.key_constraints kc JOIN sys.index_columns ic ON kc.parent_object_id=ic.object_id AND kc.unique_index_id=ic.index_id
JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id
WHERE kc.type='PK' AND kc.parent_object_id=OBJECT_ID('dbo.ClinicalOutcomes');
SELECT COUNT(*) AS readmission_null_inconsistencies FROM dbo.ClinicalOutcomes
WHERE (readmission=0 AND (readmission_los IS NOT NULL OR readmission_cost IS NOT NULL))
 OR (readmission=1 AND (readmission_los IS NULL OR readmission_cost IS NULL));
