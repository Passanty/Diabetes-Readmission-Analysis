CREATE OR ALTER VIEW vw_BA_Executive_KPIs AS
SELECT 
    COUNT(*) AS Total_Encounters,
    COUNT(DISTINCT patient_nbr) AS Unique_Patients,
    SUM(time_in_hospital) AS Total_Bed_Days,
    CAST(AVG(CAST(time_in_hospital AS FLOAT)) AS DECIMAL(10,2)) AS Avg_LOS,
    SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS Total_Readmissions,
    CAST(SUM(CASE WHEN readmitted = '<30' THEN 1.0 ELSE 0 END) * 100 / COUNT(*) AS DECIMAL(10,2)) AS Readmission_Rate_Pct,
    SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) * 5000 AS Readmission_Cost_USD,
    CAST(AVG(CAST(num_medications AS FLOAT)) AS DECIMAL(10,2)) AS Avg_Meds,
    CAST(COUNT(CASE WHEN A1Cresult = 'None' OR A1Cresult IS NULL THEN 1 END) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Pct_Missing_A1C
FROM dbo.diabetic_data_clean;
GO