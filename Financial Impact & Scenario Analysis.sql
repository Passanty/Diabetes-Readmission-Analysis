--What-If Simulation 
WITH Base AS (
    SELECT 
        COUNT(*) AS Total_Encounters,
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS Current_Readmissions,
        CAST(AVG(CASE WHEN readmitted = '<30' THEN 1.0 ELSE 0 END) * 100 AS DECIMAL(10,2)) AS Current_Rate,
        SUM(CASE 
            WHEN CAST(number_inpatient AS INT) >= 2 
                 OR CAST(number_emergency AS INT) >= 1 
                 OR number_diagnoses >= 7 
            THEN 1 ELSE 0 END) AS High_Risk_Encounters,
        SUM(CASE 
            WHEN (CAST(number_inpatient AS INT) >= 2 
                 OR CAST(number_emergency AS INT) >= 1 
                 OR number_diagnoses >= 7)
                 AND readmitted = '<30'
            THEN 1 ELSE 0 END) AS High_Risk_Readmissions
    FROM dbo.diabetic_data_clean
)
SELECT 
    'Baseline (Current State)' AS Scenario,
    Current_Readmissions AS Readmissions,
    Current_Rate AS Readmission_Rate_Pct,
    0 AS Lives_Saved,
    0 AS Cost_Saved_USD
FROM Base
UNION ALL
SELECT 
    'Conservative: 20% Reduction on High-Risk',
    CAST(Current_Readmissions - (High_Risk_Readmissions * 0.20) AS INT),
    CAST((Current_Readmissions - (High_Risk_Readmissions * 0.20)) * 100.0 / Total_Encounters AS DECIMAL(10,2)),
    CAST(High_Risk_Readmissions * 0.20 AS INT),
    CAST((High_Risk_Readmissions * 0.20) * 5000 AS DECIMAL(18,2))
FROM Base
UNION ALL
SELECT 
    'Aggressive: 30% Reduction on High-Risk',
    CAST(Current_Readmissions - (High_Risk_Readmissions * 0.30) AS INT),
    CAST((Current_Readmissions - (High_Risk_Readmissions * 0.30)) * 100.0 / Total_Encounters AS DECIMAL(10,2)),
    CAST(High_Risk_Readmissions * 0.30 AS INT),
    CAST((High_Risk_Readmissions * 0.30) * 5000 AS DECIMAL(18,2))
FROM Base
UNION ALL
SELECT 
    'Ideal: 50% Reduction on High-Risk',
    CAST(Current_Readmissions - (High_Risk_Readmissions * 0.50) AS INT),
    CAST((Current_Readmissions - (High_Risk_Readmissions * 0.50)) * 100.0 / Total_Encounters AS DECIMAL(10,2)),
    CAST(High_Risk_Readmissions * 0.50 AS INT),
    CAST((High_Risk_Readmissions * 0.50) * 5000 AS DECIMAL(18,2))
FROM Base;

-- Drug Regimen Efficacy — إيه أنجح بروتوكول دوائي
WITH Drug_Regimens AS (
    SELECT 
        encounter_id,
        CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END AS Is_Early_Readmission,
        time_in_hospital,
        CASE 
            WHEN insulin = 'Up' THEN 'Insulin - Increased'
            WHEN insulin = 'Down' THEN 'Insulin - Decreased'
            WHEN insulin = 'Steady' THEN 'Insulin - Steady'
            WHEN insulin = 'No' AND metformin = 'Steady' THEN 'Metformin Only - Steady'
            WHEN insulin = 'No' AND metformin IN ('Up','Down') THEN 'Metformin Only - Adjusted'
            WHEN insulin = 'No' AND metformin = 'No' THEN 'No Diabetes Medications'
            ELSE 'Other Oral Medications'
        END AS Regimen
    FROM dbo.diabetic_data_clean
)
SELECT 
    Regimen,
    COUNT(*) AS Total_Patients,
    SUM(Is_Early_Readmission) AS Readmissions,
    CAST(SUM(Is_Early_Readmission) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Readmission_Rate_Pct,
    CAST(AVG(CAST(time_in_hospital AS FLOAT)) AS DECIMAL(10,2)) AS Avg_LOS
FROM Drug_Regimens
GROUP BY Regimen
HAVING COUNT(*) > 100
ORDER BY Readmission_Rate_Pct ASC;