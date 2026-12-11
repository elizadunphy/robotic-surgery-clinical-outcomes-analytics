USE [RoboticSurgeryAnalytics];
GO
SET NOCOUNT ON;

-- Binary code 1 frequency; confirm coding in the data dictionary before clinical interpretation.
SELECT c.surgery_group, v.indicator, COUNT(v.code) AS nonmissing_patients,
 SUM(CASE WHEN v.code=1 THEN 1 ELSE 0 END) AS code_1_count,
 CAST(100.0*SUM(CASE WHEN v.code=1 THEN 1 ELSE 0 END)/NULLIF(COUNT(v.code),0) AS decimal(6,2)) AS code_1_pct
FROM dbo.ClinicalOutcomes c CROSS APPLY (VALUES
 ('at_least_1_event',CAST(c.[at_least_1_event] AS int)),
 ('clavien_dindo_ge_iiia',CAST(c.[clavien_dindo_ge_iiia] AS int)),
 ('readmission',CAST(c.[readmission] AS int)),
 ('reoperation',CAST(c.[reoperation] AS int)),
 ('mortality_30_day',CAST(c.[mortality_30_day] AS int)),
 ('mortality_90_day',CAST(c.[mortality_90_day] AS int)),
 ('popf_b_c',CAST(c.[popf_b_c] AS int)),
 ('dge',CAST(c.[dge] AS int)),
 ('bile_leak',CAST(c.[bile_leak] AS int)),
 ('gi_leak',CAST(c.[gi_leak] AS int)),
 ('bleeding',CAST(c.[bleeding] AS int)),
 ('surgical_site_infection',CAST(c.[surgical_site_infection] AS int)),
 ('chyle_leak',CAST(c.[chyle_leak] AS int)),
 ('intestinal_obstruction',CAST(c.[intestinal_obstruction] AS int)),
 ('pneumothorax',CAST(c.[pneumothorax] AS int))
) v(indicator,code)
GROUP BY c.surgery_group,v.indicator
ORDER BY indicator,surgery_group;
