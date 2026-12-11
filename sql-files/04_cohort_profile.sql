USE [RoboticSurgeryAnalytics];
GO
SET NOCOUNT ON;

-- Group refers to the source Group field; allocation/treatment interpretation pending verification.
SELECT surgery_group, COUNT(*) AS patients,
 CAST(100.0*COUNT(*)/SUM(COUNT(*)) OVER() AS decimal(6,2)) AS cohort_pct,
 AVG(CAST(age AS float)) AS mean_age, MIN(age) AS min_age, MAX(age) AS max_age,
 AVG(CAST(bmi_value AS float)) AS mean_bmi,
 SUM(CAST(hypertension AS int)) AS hypertension_code_1,
 SUM(CAST(diabetes AS int)) AS diabetes_code_1,
 SUM(CAST(heart_disease AS int)) AS heart_disease_code_1
FROM dbo.ClinicalOutcomes GROUP BY surgery_group;
SELECT surgery_group, sex, COUNT(*) AS patients FROM dbo.ClinicalOutcomes GROUP BY surgery_group,sex ORDER BY surgery_group,sex;
SELECT surgery_group, score_of_asa, COUNT(*) AS patients FROM dbo.ClinicalOutcomes GROUP BY surgery_group,score_of_asa ORDER BY surgery_group,score_of_asa;
SELECT surgery_group,tre,COUNT(*) AS patients FROM dbo.ClinicalOutcomes GROUP BY surgery_group,tre ORDER BY surgery_group,tre;
