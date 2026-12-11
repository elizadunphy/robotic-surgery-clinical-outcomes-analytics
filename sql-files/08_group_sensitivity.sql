USE [RoboticSurgeryAnalytics];
GO
SET NOCOUNT ON;

-- Compare descriptive summaries under both source group fields. Do not assume their trial roles.
SELECT v.group_field,v.group_code,COUNT(*) AS patients,
 AVG(CAST(c.operative_time_mins AS float)) AS mean_operating_minutes,
 AVG(CAST(c.postoperative_los AS float)) AS mean_postoperative_los_days,
 SUM(CAST(c.at_least_1_event AS int)) AS event_code_1_count,
 CAST(100.0*AVG(CAST(c.at_least_1_event AS float)) AS decimal(6,2)) AS event_code_1_pct
FROM dbo.ClinicalOutcomes c CROSS APPLY (VALUES ('surgery_group',c.surgery_group),('tre',c.tre)) v(group_field,group_code)
GROUP BY v.group_field,v.group_code ORDER BY v.group_field,v.group_code;
