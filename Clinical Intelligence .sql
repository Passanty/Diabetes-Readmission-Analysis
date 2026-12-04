--Clinical Intelligence (الذكاء السريري)
--الفكرة البيزنسية: إيه أخطر تركيب من الأمراض؟ السكري لوحده مش خطير زي السكري + هبوط قلب + فشل كلوي
WITH Base_Features AS (
    SELECT 
        encounter_id,
        patient_nbr,
        CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END AS Is_Early_Readmission,
        time_in_hospital,
        CAST(number_inpatient AS INT) AS Prior_Inpatient,
        CAST(number_emergency AS INT) AS Prior_Emergency,
        number_diagnoses,
        num_medications,
        CASE WHEN A1Cresult = 'None' OR A1Cresult IS NULL THEN 1 ELSE 0 END AS Missing_A1C,
        CASE WHEN [change] = 'CH' THEN 1 ELSE 0 END AS Med_Changed
    FROM dbo.diabetic_data_clean
),
Risk_Scored AS (
    SELECT 
        *,
        -- Composite Risk Score (weighted by clinical significance)
        (
            CASE WHEN Prior_Inpatient >= 2 THEN 30 
                 WHEN Prior_Inpatient = 1 THEN 20 ELSE 0 END
            + CASE WHEN Prior_Emergency >= 2 THEN 20 
                   WHEN Prior_Emergency = 1 THEN 10 ELSE 0 END
            + CASE WHEN time_in_hospital >= 7 THEN 15 
                   WHEN time_in_hospital >= 4 THEN 10 ELSE 0 END
            + CASE WHEN number_diagnoses >= 7 THEN 15 
                   WHEN number_diagnoses >= 4 THEN 8 ELSE 0 END
            + CASE WHEN num_medications >= 20 THEN 10 
                   WHEN num_medications >= 10 THEN 5 ELSE 0 END
            + CASE WHEN Missing_A1C = 1 THEN 5 ELSE 0 END
            + CASE WHEN Med_Changed = 1 THEN 5 ELSE 0 END
        ) AS Risk_Score
    FROM Base_Features
)
SELECT 
    CASE 
        WHEN Risk_Score >= 60 THEN 'A - Critical Risk'
        WHEN Risk_Score >= 40 THEN 'B - High Risk'
        WHEN Risk_Score >= 20 THEN 'C - Moderate Risk'
        ELSE 'D - Low Risk'
    END AS Risk_Tier,
    COUNT(*) AS Total_Encounters,
    SUM(Is_Early_Readmission) AS Actual_Readmissions,
    CAST(AVG(CAST(Is_Early_Readmission AS FLOAT)) * 100 AS DECIMAL(10,2)) AS Actual_Readmission_Rate_Pct,
    CAST(AVG(CAST(time_in_hospital AS FLOAT)) AS DECIMAL(10,2)) AS Avg_LOS,
    CAST(AVG(CAST(Risk_Score AS FLOAT)) AS DECIMAL(10,2)) AS Avg_Risk_Score
FROM Risk_Scored
GROUP BY 
    CASE 
        WHEN Risk_Score >= 60 THEN 'A - Critical Risk'
        WHEN Risk_Score >= 40 THEN 'B - High Risk'
        WHEN Risk_Score >= 20 THEN 'C - Moderate Risk'
        ELSE 'D - Low Risk'
    END
ORDER BY Risk_Tier;

--Diagnosis Combination Risk Matrix (مصفوفة الأمراض المتزامنة)
WITH Combo_Analysis AS (
    SELECT 
        encounter_id,
        CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END AS Is_Early_Readmission,
        time_in_hospital,
        CASE 
            WHEN diag_1 LIKE '250%' AND diag_2 LIKE '428%' THEN 'Diabetes + Heart Failure'
            WHEN diag_1 LIKE '428%' AND diag_2 LIKE '250%' THEN 'Heart Failure + Diabetes'
            WHEN diag_1 LIKE '250%' AND diag_2 LIKE '584%' THEN 'Diabetes + Acute Kidney Failure'
            WHEN diag_1 LIKE '584%' AND diag_2 LIKE '250%' THEN 'Acute Kidney Failure + Diabetes'
            WHEN diag_1 LIKE '250%' AND diag_2 LIKE '414%' THEN 'Diabetes + CAD'
            WHEN diag_1 LIKE '250%' AND diag_2 LIKE '401%' THEN 'Diabetes + Hypertension'
            WHEN diag_1 LIKE '401%' AND diag_2 LIKE '250%' THEN 'Hypertension + Diabetes'
            WHEN diag_1 LIKE '250%' AND diag_2 LIKE '486%' THEN 'Diabetes + Pneumonia'
            WHEN diag_1 LIKE '250%' THEN 'Diabetes Alone (Primary)'
            ELSE 'Other Combination'
        END AS Diagnosis_Combination
    FROM dbo.diabetic_data_clean
)
SELECT 
    Diagnosis_Combination,
    COUNT(*) AS Total_Cases,
    SUM(Is_Early_Readmission) AS Readmissions,
    CAST(SUM(Is_Early_Readmission) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Readmission_Rate_Pct,
    CAST(AVG(CAST(time_in_hospital AS FLOAT)) AS DECIMAL(10,2)) AS Avg_LOS
FROM Combo_Analysis
WHERE Diagnosis_Combination != 'Other Combination'
GROUP BY Diagnosis_Combination
ORDER BY Readmission_Rate_Pct DESC;