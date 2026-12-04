
--Readmission Rate
SELECT 
    readmitted,
    COUNT(*) AS Patient_Count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.diabetic_readmission) AS DECIMAL(10,2)) AS Percentage
FROM dbo.diabetic_readmission
GROUP BY readmitted;

-- عايزين نثبت للادارة ان الناس الي معملتش A1Cresult = 'None' 
--هيرجعوا بنسبه اكبر 
SELECT 
    CASE WHEN A1Cresult = 'None' THEN 'No A1C Test Done' ELSE 'A1C Test Done' END AS A1C_Test_Status,
    COUNT(*) AS Total_Patients,
    SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS Readmitted_Within_30_Days,
    CAST(SUM(CASE WHEN readmitted = '<30' THEN 1.0 ELSE 0 END) * 100 / COUNT(*) AS DECIMAL(10,2)) AS Readmission_Rate_Percentage
FROM dbo.diabetic_readmission
GROUP BY CASE WHEN A1Cresult = 'None' THEN 'No A1C Test Done' ELSE 'A1C Test Done' END;

--مين أكتر فئة عمرية بتكلف المستشفى فلوس؟
SELECT 
    age,
    COUNT(*) AS Total_Encounters,
    ROUND(AVG(time_in_hospital), 2) AS Avg_Days_Stayed,
    SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS High_Risk_Readmissions
FROM dbo.diabetic_readmission
GROUP BY age
ORDER BY High_Risk_Readmissions DESC;

