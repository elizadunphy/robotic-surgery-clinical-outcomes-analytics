USE [RoboticSurgeryAnalytics];
GO
SET NOCOUNT ON;

-- Descriptive metrics, not adjusted estimates or tests of statistical significance.
SELECT surgery_group, COUNT(*) AS patients,
 AVG(CAST(operative_time_mins AS float)) AS mean_operating_minutes,
 AVG(CAST(estimated_blood_loss_ml AS float)) AS mean_blood_loss_ml,
 SUM(CAST(intraoperative_transfusion AS int)) AS transfusion_code_1,
 AVG(CAST(postoperative_los AS float)) AS mean_postoperative_los_days,
 AVG(CAST(overall_los AS float)) AS mean_overall_los_days
FROM dbo.ClinicalOutcomes GROUP BY surgery_group;
;WITH medians AS (
 SELECT surgery_group,
 PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY operative_time_mins) OVER(PARTITION BY surgery_group) AS median_operating_minutes,
 PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY postoperative_los) OVER(PARTITION BY surgery_group) AS median_postoperative_los,
 PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY postoperative_los) OVER(PARTITION BY surgery_group) AS postoperative_los_q1,
 PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY postoperative_los) OVER(PARTITION BY surgery_group) AS postoperative_los_q3
 FROM dbo.ClinicalOutcomes
)
SELECT DISTINCT * FROM medians ORDER BY surgery_group;
-- Inspect censoring codes, do not calculate a recovery-time treatment effect from a simple average.
SELECT surgery_group,o_censor,censor4,COUNT(*) AS patients FROM dbo.ClinicalOutcomes GROUP BY surgery_group,o_censor,censor4 ORDER BY surgery_group,o_censor,censor4;
