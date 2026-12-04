--Discharge Disposition Impact — أين يذهب المريض بعد الخروج
WITH Discharge_Analysis AS (
    SELECT 
        encounter_id,
        CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END AS Is_Early_Readmission,
        time_in_hospital,
        CASE 
            WHEN discharge_disposition_id = 1 THEN 'Discharged Home'
            WHEN discharge_disposition_id = 2 THEN 'Transferred to Hospital'
            WHEN discharge_disposition_id = 3 THEN 'Transferred to SNF'
            WHEN discharge_disposition_id IN (6, 8) THEN 'Home with Home Health'
            WHEN discharge_disposition_id IN (12, 13) THEN 'Hospice / Long Term Care'
            WHEN discharge_disposition_id = 11 THEN 'Expired'
            ELSE 'Other / Unknown'
        END AS Discharge_Type
    FROM dbo.diabetic_data_clean
)
SELECT 
    Discharge_Type,
    COUNT(*) AS Total_Discharges,
    SUM(Is_Early_Readmission) AS Readmissions,
    CAST(SUM(Is_Early_Readmission) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Readmission_Rate_Pct,
    CAST(AVG(CAST(time_in_hospital AS FLOAT)) AS DECIMAL(10,2)) AS Avg_LOS
FROM Discharge_Analysis
WHERE Discharge_Type != 'Expired'
GROUP BY Discharge_Type
HAVING COUNT(*) > 50
ORDER BY Readmission_Rate_Pct DESC;

-- Lab Procedures ROI — هل التحاليل الزيادة بتوفر فلوس
WITH Lab_Analysis AS (
    SELECT 
        encounter_id,
        CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END AS Is_Early_Readmission,
        time_in_hospital,
        CASE 
            WHEN num_lab_procedures <= 20 THEN '1. Minimal (<=20)'
            WHEN num_lab_procedures <= 40 THEN '2. Low (21-40)'
            WHEN num_lab_procedures <= 60 THEN '3. Medium (41-60)'
            WHEN num_lab_procedures <= 80 THEN '4. High (61-80)'
            ELSE '5. Very High (80+)'
        END AS Lab_Intensity
    FROM dbo.diabetic_data_clean
)
SELECT 
    Lab_Intensity,
    COUNT(*) AS Total_Encounters,
    SUM(Is_Early_Readmission) AS Readmissions,
    CAST(SUM(Is_Early_Readmission) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Readmission_Rate_Pct,
    CAST(AVG(CAST(time_in_hospital AS FLOAT)) AS DECIMAL(10,2)) AS Avg_LOS
FROM Lab_Analysis
GROUP BY Lab_Intensity
ORDER BY Lab_Intensity;