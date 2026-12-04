--تقسيم مرضى الخطر العالي (Risk Segmentation - Pareto)
CREATE OR ALTER VIEW vw_BA_Patient_Risk_Segmentation AS
WITH Patient_Risk AS (
    SELECT 
        patient_nbr,
        SUM(CAST(number_inpatient AS INT) + CAST(number_emergency AS INT) + CAST(number_outpatient AS INT)) AS Total_Prior_Visits,
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS Early_Readmissions
    FROM dbo.diabetic_data_clean
    GROUP BY patient_nbr
),
Risk_Tiers AS (
    SELECT 
        patient_nbr,
        Total_Prior_Visits,
        Early_Readmissions,
        NTILE(4) OVER (ORDER BY Total_Prior_Visits DESC) AS Risk_Quartile
    FROM Patient_Risk
)
SELECT 
    Risk_Quartile,
    CASE Risk_Quartile 
        WHEN 1 THEN '1. High Risk (Top 25%)'
        WHEN 2 THEN '2. Medium-High Risk'
        WHEN 3 THEN '3. Medium-Low Risk'
        WHEN 4 THEN '4. Low Risk (Bottom 25%)'
    END AS Risk_Category,
    COUNT(patient_nbr) AS Total_Patients,
    SUM(Early_Readmissions) AS Total_Early_Readmissions,
    CAST(SUM(Early_Readmissions) * 100.0 / SUM(SUM(Early_Readmissions)) OVER() AS DECIMAL(10,2)) AS Pct_of_All_Readmissions
FROM Risk_Tiers
GROUP BY Risk_Quartile;
GO

--View لتحليل جودة الرعاية وتأثيرها (A1C Quality Gap)
CREATE OR ALTER VIEW vw_BA_Quality_Care_A1C AS
SELECT 
    CASE 
        WHEN A1Cresult = 'None' OR A1Cresult IS NULL THEN 'No A1C Test Done'
        ELSE 'A1C Test Done'
    END AS A1C_Test_Status,
    COUNT(*) AS Total_Encounters,
    SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS Readmitted_Within_30_Days,
    CAST(SUM(CASE WHEN readmitted = '<30' THEN 1.0 ELSE 0 END) * 100 / COUNT(*) AS DECIMAL(10,2)) AS Readmission_Rate_Pct
FROM dbo.diabetic_data_clean
GROUP BY 
    CASE 
        WHEN A1Cresult = 'None' OR A1Cresult IS NULL THEN 'No A1C Test Done'
        ELSE 'A1C Test Done'
    END;
GO

--لتحليل التكلفة المبدئية (Financial Impact View)
CREATE OR ALTER VIEW vw_BA_Financial_Impact AS
WITH Base_Stats AS (
    SELECT 
        COUNT(*) AS Total_Encounters,
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS Current_Readmissions
    FROM dbo.diabetic_data_clean
)
SELECT 
    Current_Readmissions,
    -- افتراض تكلفة إعادة القبول 5000 دولار
    (Current_Readmissions * 5000) AS Current_Readmission_Cost,
    -- افتراض تقليل النسبة بنسبة 10% (Target Reduction)
    CAST(Current_Readmissions * 0.10 AS INT) AS Target_Reduction_Cases,
    -- التوفير المتوقع
    CAST((Current_Readmissions * 0.10) * 5000 AS DECIMAL(18,2)) AS Potential_Annual_Savings
FROM Base_Stats;
GO

--لتحويل أكواد الأمراض لأسماء (Diagnosis Dimension)
CREATE OR ALTER VIEW vw_Dim_Diagnosis AS
SELECT 
    diag_code,
    CASE 
        WHEN diag_code LIKE '250%' THEN 'Diabetes Mellitus'
        WHEN diag_code LIKE '428%' THEN 'Heart Failure'
        WHEN diag_code LIKE '414%' THEN 'Coronary Atherosclerosis'
        WHEN diag_code LIKE '401%' THEN 'Hypertension'
        WHEN diag_code LIKE '486%' THEN 'Pneumonia'
        WHEN diag_code LIKE '427%' THEN 'Cardiac Dysrhythmias'
        WHEN diag_code LIKE '584%' THEN 'Acute Kidney Failure'
        WHEN diag_code = 'Unknown' THEN 'Unknown Diagnosis'
        ELSE 'Other Conditions'
    END AS Diagnosis_Description
FROM (
    SELECT DISTINCT diag_1 AS diag_code FROM dbo.diabetic_data_clean
    UNION 
    SELECT DISTINCT diag_2 FROM dbo.diabetic_data_clean
    UNION 
    SELECT DISTINCT diag_3 FROM dbo.diabetic_data_clean
) AS All_Diagnoses
WHERE diag_code IS NOT NULL;
GO

SELECT * FROM [diabetic].[dbo].[vw_Dim_Diagnosis]
WHERE diag_code LIKE '250%' OR diag_code LIKE '428%';