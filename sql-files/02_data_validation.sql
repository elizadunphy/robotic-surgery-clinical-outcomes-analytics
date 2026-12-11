USE RoboticSurgeryAnalytics;
GO

SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT patient_id) AS UniquePatients
FROM dbo.ClinicalOutcomes;

SELECT COUNT(*) AS TotalColumns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ClinicalOutcomes'
AND TABLE_SCHEMA = 'dbo';
