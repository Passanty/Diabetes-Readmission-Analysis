-- الـ  (قاعدة 80/20 لمرضى الخطر العالي)
--السؤال البيزنسي: "مين المرضى اللي بيكلفوا المستشفى أكتر من غيرهم عشان نوجهلهم فريق متابعة (Case Managers)؟"
--هنا هنستخدم الـ CTE عشان نصنف المرضى لمستويات خطورة بناءً على عدد زياراتهم السابق

WITH Patient_Risk_Profile AS (
    -- الخطوة 1: حساب إجمالي الزيارات السابقة لكل مريض
    SELECT 
        patient_nbr,
        SUM(CAST(number_inpatient AS INT) + CAST(number_emergency AS INT) + CAST(number_outpatient AS INT)) AS Total_Prior_Visits,
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS Readmissions_Within_30_Days
    FROM dbo.diabetic_data_clean
    GROUP BY patient_nbr
),
Risk_Segmentation AS (
    -- الخطوة 2: تقسيم المرضى لشرائح (Risk Tiers) باستخدام NTILE
    SELECT 
        patient_nbr,
        Total_Prior_Visits,
        Readmissions_Within_30_Days,
        NTILE(4) OVER (ORDER BY Total_Prior_Visits DESC) AS Risk_Quartile -- 1 هو الأعلى خطورة
    FROM Patient_Risk_Profile
)
-- الخطوة 3: تجميع النتائج عشان الإدارة تشوفها
SELECT 
    Risk_Quartile,
    COUNT(patient_nbr) AS Total_Patients,
    SUM(Readmissions_Within_30_Days) AS Total_Readmissions,
    CAST(SUM(Readmissions_Within_30_Days) * 100.0 / (SELECT SUM(Readmissions_Within_30_Days) FROM Patient_Risk_Profile) AS DECIMAL(10,2)) AS Percentage_of_All_Readmissions
FROM Risk_Segmentation
GROUP BY Risk_Quartile
ORDER BY Risk_Quartile;

-- تحليل العائد على الاستثمار لتحليل السكر التراكمي (A1C ROI)
WITH A1C_Impact AS (
    SELECT 
        CASE 
            WHEN A1Cresult = 'None' OR A1Cresult IS NULL THEN 'No A1C Test Done'
            ELSE 'A1C Test Done'
        END AS Test_Status,
        COUNT(*) AS Total_Encounters,
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS Readmitted_Early
    FROM dbo.diabetic_data_clean
    GROUP BY 
        CASE 
            WHEN A1Cresult = 'None' OR A1Cresult IS NULL THEN 'No A1C Test Done'
            ELSE 'A1C Test Done'
        END
)
SELECT 
    Test_Status,
    Total_Encounters,
    Readmitted_Early,
    CAST(Readmitted_Early * 100.0 / Total_Encounters AS DECIMAL(10,2)) AS Readmission_Rate_Pct
FROM A1C_Impact;

-- تحليل التعقيد وتكلفة الإقامة (Complexity vs Length of Stay)
WITH Patient_Complexity AS (
    SELECT 
        encounter_id,
        time_in_hospital,
        CASE 
            WHEN number_diagnoses <= 3 THEN 'Low Complexity (1-3 Diagnoses)'
            WHEN number_diagnoses BETWEEN 4 AND 6 THEN 'Medium Complexity (4-6 Diagnoses)'
            ELSE 'High Complexity (7+ Diagnoses)'
        END AS Complexity_Level,
        CASE 
            WHEN num_medications <= 10 THEN 'Low Meds'
            WHEN num_medications BETWEEN 11 AND 20 THEN 'Medium Meds'
            ELSE 'High Meds'
        END AS Medication_Burden
    FROM dbo.diabetic_data_clean
)
SELECT 
    Complexity_Level,
    COUNT(encounter_id) AS Total_Cases,
    SUM(time_in_hospital) AS Total_Hospital_Days,
    CAST(AVG(CAST(time_in_hospital AS FLOAT)) AS DECIMAL(10,2)) AS Avg_Days_Per_Stay
FROM Patient_Complexity
GROUP BY Complexity_Level
ORDER BY Avg_Days_Per_Stay DESC;

-- مقارنة معدلات الرجوع قبل وبعد تغيير الأدوية (Medication Change Impact)
--هل تغيير الدواء بيقلل احتمال الرجوع ام لا ؟
WITH Medication_Analysis AS (
    SELECT 
        CASE 
            WHEN [change] = 'CH' THEN 'Changed Meds'
            WHEN [change] = 'NO' THEN 'No Change'
            ELSE 'Unknown'
        END AS Medication_Status,
        readmitted,
        CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END AS Is_Early_Readmission
    FROM dbo.diabetic_data_clean
)
SELECT 
    Medication_Status,
    COUNT(*) AS Total_Patients,
    SUM(Is_Early_Readmission) AS Readmitted_Early,
    CAST(SUM(Is_Early_Readmission) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Readmission_Rate_Pct,
    -- حساب نسبة التحسن (أو التدهور) مقارنة بالحالات اللي مغيرتش الدواء
    CAST(
        (SUM(Is_Early_Readmission) * 100.0 / COUNT(*)) - 
        (SELECT SUM(Is_Early_Readmission) * 100.0 / COUNT(*) FROM Medication_Analysis WHERE Medication_Status = 'No Change')
        AS DECIMAL(10,2)
    ) AS Diff_vs_No_Change
FROM Medication_Analysis
GROUP BY Medication_Status;