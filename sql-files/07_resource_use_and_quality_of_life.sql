USE [RoboticSurgeryAnalytics];
GO
SET NOCOUNT ON;

-- Monetary units/currency are not yet verified; no currency symbol or conversion applied.
SELECT surgery_group,COUNT(*) AS patients,
 AVG(CAST(index_admission_los AS float)) AS mean_index_admission_los_days,
 AVG(CAST(preoperative_los AS float)) AS mean_preoperative_los_days,
 AVG(CAST(postoperative_los AS float)) AS mean_postoperative_los_days,
 AVG(CAST(overall_los AS float)) AS mean_overall_los_days,
 AVG(CAST(total_cost AS decimal(19,2))) AS mean_total_cost_source_units,
 AVG(CAST(index_cost AS decimal(19,2))) AS mean_index_cost_source_units,
 AVG(CAST(preoperative_cost AS decimal(19,2))) AS mean_preoperative_cost_source_units,
 AVG(CAST(postoperative_cost AS decimal(19,2))) AS mean_postoperative_cost_source_units,
 COUNT(readmission_cost) AS observed_readmission_cost_n,
 AVG(CAST(readmission_cost AS decimal(19,2))) AS mean_observed_readmission_cost_source_units,
 AVG(CAST(readmission_los AS float)) AS mean_observed_readmission_los_days
FROM dbo.ClinicalOutcomes GROUP BY surgery_group;
-- Observed-case summary by time point; negative EQ-5D scores are preserved.
SELECT c.surgery_group,v.timepoint,COUNT(v.score) AS observed_n,COUNT(*)-COUNT(v.score) AS missing_n,
 AVG(v.score) AS mean_observed_utility
FROM dbo.ClinicalOutcomes c CROSS APPLY (VALUES
 ('Baseline',CAST(c.eq_5d_utility_index_baseline AS float)),('30 days',CAST(c.eq_5d_utility_index_30day AS float)),
 ('90 days',CAST(c.eq_5d_utility_index_90day AS float)),('180 days',CAST(c.eq_5d_utility_index_180day AS float))
) v(timepoint,score) GROUP BY c.surgery_group,v.timepoint ORDER BY c.surgery_group,v.timepoint;
